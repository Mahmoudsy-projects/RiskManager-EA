// Layout only. Keep each original button name and its existing click handler.
bool toolsOpen=false;
string VMaster(int i){
   if(i==0) return BTN_MASTER_INDICATOR;
   if(i==1) return VName("Tools");
   if(i==2) return BTN_MASTER_LABELS;
   if(i==3) return BTN_MASTER_DRAW;
   return BTN_MASTER_THEME;
}
int VActive(){
   if(!gIndicatorsMinimized) return 0;
   if(toolsOpen) return 1;
   if(!gLabelsMinimized) return 2;
   if(!gDrawMinimized) return 3;
   if(!gThemeMinimized) return 4;
   return -1;
}
void VCategory(int active){
   gIndicatorsMinimized=active!=0;toolsOpen=active==1;gLabelsMinimized=active!=2;
   gDrawMinimized=active!=3;gThemeMinimized=active!=4;
}
// Navigation only. Tool state and floating coordinates are independent.
void VHome(){
   VCategory(-1);
   pageStart=0;
}
uint hubTouch=0;
void VInit(){
   hubTouch=GetTickCount();
   // Import a legacy manual position once. Never write 1.29's position keys.
   if(!GlobalVariableCheck(PosKey("Hub130Imported"))){
      if(GlobalVariableCheck(PosKey("Hub")+"X") && GlobalVariableCheck(PosKey("Hub")+"Y"))
         SaveOrigin("Hub130",SavedAxis("Hub","X",0,2147483647),SavedAxis("Hub","Y",0,2147483647));
      GlobalVariableSet(PosKey("Hub130Imported"),1);
   }
   VHome();
   string key=PosKey("Hub130Fold");
   folded=!GlobalVariableCheck(key) || GlobalVariableGet(key)>0;
}
string groupTitles[4]={"STATIC LEVELS","KEY TIMES","DYNAMIC LEVELS","MULTI-TIMEFRAME"};
string GroupId(int i){return VName("Section"+(string)i);}
bool IsSection(string n){return StringFind(n,VName("Section"))==0;}
void GroupLabels(){
   for(int i=0;i<4;i++){
      string n=GroupId(i);
      if(ObjectFind(0,n)<0){
         ObjectCreate(0,n,OBJ_LABEL,0,0,0);
         ObjectSetInteger(0,n,OBJPROP_ANCHOR,ANCHOR_CENTER);
         ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
         ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
         ObjectSetString(0,n,OBJPROP_TEXT,groupTitles[i]);
         ObjectSetString(0,n,OBJPROP_TOOLTIP,"\n");
      }
      ObjectSetInteger(0,n,OBJPROP_COLOR,HubMono()?clrDimGray:clrSilver);
      VHide(n);
   }
}
string vExtras[6]={"Grip","Reset","Fold","Open","Prev","Next"};
void VRemove(){
   ObjectDelete(0,VMaster(1));
   for(int j=0;j<4;j++) ObjectDelete(0,GroupId(j));
   for(int i=0;i<6;i++) ObjectDelete(0,VName(vExtras[i]));
}
void VHide(string n){
   if(ObjectFind(0,n)<0) return;
   ObjectSetInteger(0,n,OBJPROP_TIMEFRAMES,OBJ_NO_PERIODS);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,-3000);
}
void VBox(string n,int x,int y,int w,int h){
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
}
void VFit(string n){
   VFitSize(n,(int)ObjectGetInteger(0,n,OBJPROP_XSIZE),(int)ObjectGetInteger(0,n,OBJPROP_YSIZE),8);
}
void VFitSize(string n,int width,int height,int pt){
   string text=ObjectGetString(0,n,OBJPROP_TEXT);
   int w=width-HubPx(4),h=height-HubPx(2);
   for(;pt>1;pt--){
      uint tw=0,th=0;
      if(TextSetFont("Arial Bold",-10*pt) && TextGetSize(text,tw,th) && tw>0){
         if((int)tw<=w && (int)th<=h) break;
      }else if(StringLen(text)*pt*hubDpi/96.0<=w && HubPx(pt*2)<=h) break;
   }
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,pt);
}
void HubFitButtons(){
   for(int i=5;i<7;i++) if(ObjectFind(0,migratedNames[i])==0 &&
      ObjectGetInteger(0,migratedNames[i],OBJPROP_TIMEFRAMES)!=OBJ_NO_PERIODS) VFit(migratedNames[i]);
}
void UpdateHubBackground(){
   if(ObjectFind(0,HUB_BG_NAME)<0){
      ObjectCreate(0,HUB_BG_NAME,OBJ_RECTANGLE_LABEL,0,0,0);
      ObjectSetInteger(0,HUB_BG_NAME,OBJPROP_BORDER_TYPE,BORDER_FLAT);
      ObjectSetInteger(0,HUB_BG_NAME,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,HUB_BG_NAME,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,HUB_BG_NAME,OBJPROP_ZORDER,PANEL_ZORDER_BG);
      ObjectSetInteger(0,HUB_BG_NAME,OBJPROP_BGCOLOR,HubBgNow());
      ObjectSetInteger(0,HUB_BG_NAME,OBJPROP_COLOR,HubBorderNow());
   }
   VHide(HUB_BG_NAME);
}
string visibleV[80];
int prevStart=0,nextStart=0;
int visibleCount=0,perPage=0,totalRows=0;
void VShow(string n,int x,int y,int w,int h){
   if(w<1 || h<1 || ObjectFind(0,n)<0) return;
   visibleV[visibleCount++]=n;
   VBox(n,x,y,w,h);
   ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   VFit(n);
}
void VExtra(string id,string caption,int x,int y,int w,int h){
   string n=VName(id);
   CreateOneButton(n,caption,HubClrInactive());
   ObjectSetString(0,n,OBJPROP_TEXT,caption);
   VShow(n,x,y,w,h);
}
int VRows(string &all[],string &rows[]){
   int count=0,active=VActive();
   int themes=TOOL_COUNT_ITEMS+5,labels=themes+THEME_COUNT+3,ind=labels+LABEL_COUNT;
   for(int c=0;c<5;c++){
      rows[count++]=VMaster(c);
      if(active!=c) continue;
      if(c==0){
         // HubAllButtons offsets: base indicators, then the seven migrated controls.
         int order[14]={0,1,2,3,9,10,11,14,15,5,6,7,8,4};
         for(int k=0;k<14;k++){
            if(k==0) rows[count++]=GroupId(0);
            if(k==7) rows[count++]=GroupId(1);
            if(k==9) rows[count++]=GroupId(2);
            if(k==13) rows[count++]=GroupId(3);
            rows[count++]=all[ind+order[k]];
         }
         continue;
      }
      if(c==1){
         rows[count++]=all[ind+12];
         rows[count++]=all[ind+13];
         continue;
      }
      int start=c==2?labels:c==3?0:themes;
      int end=c==2?ind:c==3?TOOL_COUNT_ITEMS+1:labels;
      for(int j=start;j<end;j++){
         if(c==2 && LabelList[j-labels]=="") continue;
         rows[count++]=all[j];
      }
   }
   return count;
}
void PositionButtons(bool moving=false){
   RecomputeEffectiveSizes();
   string all[],rows[80];
   int count=HubAllButtons(all);
   totalRows=VRows(all,rows);
   int oldX=hubLeft,oldY=hubTop,oldH=boxH,oldW=boxW,oldStep=stepY,oldHead=headH;
   int sx=-1,sy=-1;
   if(!attached && GlobalVariableCheck(PosKey("Hub130")+"X") && GlobalVariableCheck(PosKey("Hub130")+"Y")){
      sx=SavedAxis("Hub130","X",0,hubWidth); sy=SavedAxis("Hub130","Y",0,hubChartH);
   }
   VGeometry(totalRows,sx,sy);
   static bool lastDocked=false;
   if(lastDocked!=attached) moving=false;
   lastDocked=attached;
   if(moving && visibleCount>0 && oldH==boxH && oldW==boxW && oldStep==stepY && oldHead==headH){
      if(oldX==hubLeft && oldY==hubTop) return;
      for(int m=0;m<visibleCount;m++){
         string item=visibleV[m];
         ObjectSetInteger(0,item,OBJPROP_XDISTANCE,ObjectGetInteger(0,item,OBJPROP_XDISTANCE)+hubLeft-oldX);
         ObjectSetInteger(0,item,OBJPROP_YDISTANCE,ObjectGetInteger(0,item,OBJPROP_YDISTANCE)+hubTop-oldY);
      }
      return;
   }
   visibleCount=0;
   for(int i=0;i<count;i++) VHide(all[i]);
   for(int i=0;i<6;i++) VHide(VName(vExtras[i]));
   CreateOneButton(VMaster(1),"Tools",HubClrInactive());
   VHide(VMaster(1));
   GroupLabels();
   VHide(HUB_BG_NAME);
   if(boxW<3 || boxH<3) return;
   if(folded){
      VExtra("Open","HUB +",hubLeft,hubTop,boxW,boxH);
      return;
   }
   VBox(HUB_BG_NAME,hubLeft,hubTop,boxW,boxH);
   visibleV[visibleCount++]=HUB_BG_NAME;
   int side=MathMin(headH,boxW/4);
   VExtra("Grip",attached?"HUB":":::  HUB",hubLeft,hubTop,boxW-2*side,headH);
   MakeHandle(VName("Grip"));
   ObjectSetString(0,VName("Grip"),OBJPROP_TOOLTIP,attached?"Drag the Risk Manager header to move both panels":"Drag to move");
   VExtra("Reset","R",hubLeft+boxW-2*side,hubTop,side,headH);
   ObjectSetString(0,VName("Reset"),OBJPROP_TOOLTIP,attached?"First page":"Reset floating position");
   VExtra("Fold","-",hubLeft+boxW-side,hubTop,side,headH);
   string titles[5]={"Indicators","Tools","Labels","Drawing","Theme"};
   for(int k=0;k<5;k++){
      bool active=VActive()==k;
      ObjectSetString(0,VMaster(k),OBJPROP_TEXT,titles[k]+(active?"  -":"  +"));
      HubSetBg(VMaster(k),active?HubClrMaster():HubClrInactive());
   }
   bool pages=totalRows>slotCount;
   perPage=pages?MathMax(1,slotCount-1):totalRows;
   // Page boundaries are deterministic in both directions. At single-slot
   // capacity omit decorative labels so every action remains reachable.
   if(perPage==1){
      int kept=0;
      for(int j=0;j<totalRows;j++) if(!IsSection(rows[j])) rows[kept++]=rows[j];
      totalRows=kept;
   }
   int starts[81],num=0,current=0;
   for(int a=0;a<totalRows;){
      starts[num]=a;
      if(a<=pageStart) current=num;
      num++;
      a=MathMin(totalRows,a+perPage);
      if(IsSection(rows[a-1])) a--;
   }
   starts[num]=totalRows;
   pageStart=starts[current];
   prevStart=starts[(current+num-1)%num];
   nextStart=starts[(current+1)%num];
   int x=hubLeft+hubPad,w=boxW-2*hubPad,y=hubTop+headH+(stepY-hubHeight)/2;
   for(int r=pageStart;r<starts[current+1];r++){
      if(IsSection(rows[r])){
         string n=rows[r];
         visibleV[visibleCount++]=n;
         ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x+w/2);
         ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y+hubHeight/2);
         ObjectSetInteger(0,n,OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
         VFitSize(n,w,hubHeight,7);
      }else VShow(rows[r],x,y,w,hubHeight);
      y+=stepY;
   }
   if(pages){
      y+=(perPage-(starts[current+1]-pageStart))*stepY;
      int half=w/2;
      VExtra("Prev","<",x,y,half,hubHeight);
      VExtra("Next",">",x+half,y,w-half,hubHeight);
   }
}
void CheckHubIntegrity(){
   if(boxW<3 || boxH<3) return;
   if(ObjectFind(0,HUB_BG_NAME)<0 || ObjectFind(0,folded?VName("Open"):VName("Grip"))<0){
      VRemove();CreateButtons();CreateLabelButtons();PositionButtons();ChartRedraw();
   }
}
void VWatch(){
   static uint prev=0;
   uint now=GetTickCount();
   if(now-prev<150) return;
   prev=now;
   int dpi=hubDpi;
   if(ReadViewport()){PositionButtons(dpi==hubDpi);ChartRedraw();}
}
void VToggle(){
   folded=!folded;
   if(!folded) VHome();
   hubTouch=GetTickCount();
   GlobalVariableSet(PosKey("Hub130Fold"),folded?1:0);
   PositionButtons();ChartRedraw();
}
int lastUiX=-1,lastUiY=-1;
uint lastUiAt=0;
bool VEvent(int id,int x,int y,string sp){
   if(id==CHARTEVENT_CLICK && (HubInside(x,y) || (x==lastUiX && y==lastUiY && GetTickCount()-lastUiAt<250))){
      skipNextClick=false; pocSkipNextClick=false; return true;
   }
   if(id!=CHARTEVENT_OBJECT_CLICK) return false;
   int category=-1;
   for(int i=0;i<5;i++) if(sp==VMaster(i)) category=i;
   bool owned=false;
   for(int i=0;i<6;i++) if(sp==VName(vExtras[i])) owned=true;
   if(!owned && category<0) return sp==HUB_BG_NAME || IsSection(sp);
   if(ObjectFind(0,sp)<0 || ObjectGetInteger(0,sp,OBJPROP_TIMEFRAMES)==OBJ_NO_PERIODS) return true;
   lastUiX=x;lastUiY=y;lastUiAt=GetTickCount();
   ObjectSetInteger(0,sp,OBJPROP_STATE,false);
   if(sp==VName("Open") || sp==VName("Fold")){ VToggle(); return true; }
   if(category>=0){
      VCategory(VActive()==category?-1:category);
      pageStart=VActive()<0?0:category+1;
   }else if(sp==VName("Reset")){if(!attached) ResetOrigin("Hub130");pageStart=0;}
   else if(sp==VName("Next")) pageStart=nextStart;
   else if(sp==VName("Prev")) pageStart=prevStart;
   else return true;
   PositionButtons();ChartRedraw();return true;
}

void CheckHubIdle(){
   if(!folded && GetTickCount()-hubTouch>=60000) VToggle();
}
