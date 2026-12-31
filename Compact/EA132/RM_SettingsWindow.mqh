#include "RM_SettingsValidation.mqh"
int setVisible[SET_COUNT],setCount,setRows;
int setFocus=-1;
string RowHelp(int i){
   if(i<0 || i>=SET_COUNT)return "Point to a rule for details and scope.";
   return (SharedRule(i)?"Shared  |  ":"Chart  |  ")+(draft.enabled[i]?ruleHelp[i]:"Off. The previous value is retained.");
}
void FocusRule(int i){
   if(i==setFocus || setNotice!="")return;
   setFocus=i;
   string msg=RowHelp(i),n=SetID("footInfo");
   ObjectSetString(0,n,OBJPROP_TEXT,msg);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,FitPoints(msg,"Arial Bold",SCF(7),setW-SC(12),SC(20)));
   ObjectSetString(0,n,OBJPROP_TOOLTIP,msg);
   ChartRedraw();
}
bool setConfirm=false,setDiscard=false;
string SetID(string key){return SET_UI+key;}
void SetButton(string key,int x,int y,int w,int h,string t,color bg){
   string n=SetID(key);
   BtnC(n,x,y,w,h,t,bg,0,8);
   ObjectSetInteger(0,n,OBJPROP_ZORDER,2000010);
   ObjectSetInteger(0,n,OBJPROP_STATE,false);
}
void SetLabel(string key,int x,int y,int w,int h,string t,color ink,int size=8){
   string n=SetID(key);
   LblC(n,x,y+h/2,t,ink,size,true);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,ANCHOR_LEFT);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,FitPoints(t,"Arial Bold",SCF(size),w,h));
   ObjectSetString(0,n,OBJPROP_TOOLTIP,t);
}
void SetEdit(int i,int x,int y,int w,int h){
   string n=SetID("E"+(string)i);
   ObjectCreate(0,n,OBJ_EDIT,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_ALIGN,ALIGN_CENTER);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,clrWhite);
   ObjectSetInteger(0,n,OBJPROP_COLOR,clrBlack);
   ObjectSetInteger(0,n,OBJPROP_ZORDER,2000011);
   ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,FitPoints(RuleText(draft.value[i]),"Arial Bold",SCF(8),w-SC(4),h-SC(2)));
   ObjectSetString(0,n,OBJPROP_TEXT,RuleText(draft.value[i]));
   ObjectSetString(0,n,OBJPROP_TOOLTIP,ruleTitle[i]+" | Enter a value");
}
void SetRow(int i,int y,int h){
   string id=(string)i;
   int x=setX+SC(6),w=setW-2*SC(6),a=SC(20),t=SC(34),u=SC(21);
   int field=MathMin(SC(48),w/5),right=x+w-t-SC(4),left=right-2*a-u-field;
   bool toggle=setFlags[i]!="",on=draft.enabled[i];
   RectC(SetID("row"+id),x,y,w,h-SC(2),TH_BOX_BG,0);
   int top=y+SC(2);
   if(toggle)SetButton("T"+id,x+w-t,top,t,a,on?"ON":"OFF",on?TH_TAB_ACTIVE:TH_TAB);
   int textW=(on?left:right)-x-SC(7);
   SetLabel("name"+id,x+SC(5),top,textW,a,i==8?"Behavioral Errors":ruleTitle[i],TH_WHITE);
   ObjectSetString(0,SetID("name"+id),OBJPROP_TOOLTIP,i==8?ruleTitle[i]+" | "+RowHelp(i):RowHelp(i));
   if(!on)return;
   if(i==13)SetButton("M",left,top,2*a+field+u,a,draft.value[i]==0?"Candle":"EMA",TH_BTN);
   else{
      SetButton("D"+id,left,top,a,a,"-",TH_BTN);
      SetEdit(i,left+a,top,field,a);
      SetButton("U"+id,left+a+field,top,a,a,"+",TH_BTN);
      if(RuleUnit(i)!="")SetLabel("unit"+id,right-u+SC(3),top,u-SC(3),a,RuleUnit(i),TH_WHITE,7);
   }

}
void SetFooter(){
   ObjectsDeleteAll(0,SET_UI+"foot");
   int x=setX+SC(6),w=setW-SC(12),y=setY+setH-SC(33);
   string msg=setNotice;
   if(msg=="")msg=RowHelp(setFocus);
   SetLabel("footInfo",x,y-SC(21),w,SC(20),msg,setNotice==""?TH_NEUTRAL:TH_BEH_TXT,7);
   int b=w/4;
   if(setPages>1){
      SetButton("footPrev",x,y,b/2,SC(27),"<",TH_TAB);
      SetButton("footNext",x+b/2,y,b/2,SC(27),">",TH_TAB);
      SetLabel("footPage",x+b+SC(5),y,w/6,SC(27),(string)(setPage+1)+" / "+(string)setPages,TH_WHITE);
   }
   SetButton("footCancel",x+w-b-w/3,y,b,SC(27),setDiscard?"Discard":"Cancel",TH_TAB);
   SetButton("footSave",x+w-w/3,y,w/3,SC(27),setConfirm?"Confirm Apply":"Save & Apply",TH_TAB_ACTIVE);
   ChartRedraw();
}
void RenderSettings(){
   if(!settingsOpen)return;
   if(setTab==2)JCapture();
   ObjectsDeleteAll(0,SET_UI);
   setCount=0;
   for(int i=setTab==0?0:10;setTab!=2 && i<(setTab==0?10:SET_COUNT);i++){
      if(i==11&&!draft.enabled[10])continue;
      if(i==14&&(draft.value[13]!=TRAIL_EMA))continue;
      if(i==16&&!draft.enabled[15])continue;
      setVisible[setCount++]=i;
   }
   int row=SC(26),head=SC(56),foot=SC(53);
   setRows=MathMax(1,(barY-head-foot)/row);
   setPages=(setCount+setRows-1)/setRows;
   if(setTab!=2)setPage=MathMax(0,MathMin(setPage,setPages-1));
   setW=MathMin(dashboardW,SC(300));
   setH=head+foot+MathMin(setRows,setCount)*row;
   if(setTab==2)JDimensions(head,foot,row);
   setX=SavedAxis("Settings","X",dashboardX>=setW+GP?dashboardX-setW-GP:dashboardX+PW+GP,dashboardW-setW);
   setY=SavedAxis("Settings","Y",dashboardY,barY-setH);
   int x=setX,y=setY,w=setW;
   RectC(SetID("BG"),x,y,w,setH,TH_PANEL_BG,0);
   ObjectSetInteger(0,SetID("BG"),OBJPROP_ZORDER,2000000);
   RectC(SetID("Grip"),x,y,w-SC(50),SC(25),TH_TITLEBAR,0);
   MakeHandle(SetID("Grip"));
   SetLabel("Title",x+SC(9),y,w-SC(62),SC(25),"::  Risk Manager   /   Settings",TH_WHITE,9);
   SetButton("Reset",x+w-SC(50),y,SC(25),SC(25),"R",TH_TAB);
   SetButton("X",x+w-SC(25),y,SC(25),SC(25),"X",TH_TAB);
   int half=(w-SC(12))/3;
   SetButton("Rules",x+SC(6),y+SC(27),half,SC(25),"Trading Rules",setTab==0?TH_TAB_ACTIVE:TH_TAB);
   SetButton("Manage",x+SC(6)+half,y+SC(27),half,SC(25),"Manage Trades",setTab==1?TH_TAB_ACTIVE:TH_TAB);
   SetButton("System",x+SC(6)+2*half,y+SC(27),half,SC(25),"Trading System",setTab==2?TH_TAB_ACTIVE:TH_TAB);
   if(setTab==2){JSystem(x+SC(6),y+head,w-SC(12),row);return;}
   int start=setPage*setRows;
   for(int j=0;j<setRows && start+j<setCount;j++)SetRow(setVisible[start+j],y+head+j*row,row);
   SetFooter();
}
void CloseSettings(){
   settingsOpen=false;ObjectsDeleteAll(0,SET_UI);ChartRedraw();
}
void OpenSettings(){
   if(g_step!=STEP_IDLE || g_fullCloseMenuOpen || g_halfCloseMenuOpen || g_halfSelWindowOpen ||
      g_scaleInPickerOpen || g_tagWindowOpen || beOpen){
      SetStatus("Finish the current action first",clrOrange);return;
   }
   if(dashboardW<SC(270)||barY<SC(135)){SetStatus("Enlarge chart for Settings",clrOrange);return;}
   if(!SettingsAcquire()){SetStatus("Settings busy - retry",clrOrange);return;}
   bool stale=GlobalVariableCheck(RM_CfgVerKey()) && GlobalVariableGet(RM_CfgVerKey())!=g_cfgVerSeen;
   if(stale)RM_CfgApply();
   setVersion=g_cfgVerSeen;
   CaptureRules(original);CaptureRules(draft);
   SettingsRelease();
   if(stale)ApplyRiskCeilings();
   if(reportOpen){reportOpen=false;CompactRebuild();}
   setFocus=-1;setTab=0;setPage=0;setNotice="";setConfirm=false;setDiscard=false;
   settingsOpen=true;RenderSettings();
}
bool ReadEdits(){
   if(setTab==2){JCapture();return true;}
   for(int i=0;i<SET_COUNT;i++){
      string n=SetID("E"+(string)i);
      if(ObjectFind(0,n)<0)continue;
      string t=ObjectGetString(0,n,OBJPROP_TEXT);
      if(t==RuleText(draft.value[i])){
         ObjectSetInteger(0,n,OBJPROP_BGCOLOR,clrWhite);continue;
      }
      double v;
      if(!ReadNumber(i,t,v)){
         ObjectSetInteger(0,n,OBJPROP_BGCOLOR,clrMistyRose);
         setNotice=RuleError(i);setConfirm=false;SetFooter();return false;
      }
      ObjectSetInteger(0,n,OBJPROP_BGCOLOR,clrWhite);
      if(v!=draft.value[i]){draft.value[i]=v;setConfirm=false;setDiscard=false;setNotice="";}
   }
   return true;
}
void SaveSettings(){
   if(!DraftChanged()){CloseSettings();return;}
   for(int i=0;i<SET_COUNT;i++){
      if(!ChangedRule(i)||!draft.enabled[i])continue;
      if(!ValidRule(i,draft.value[i])){setNotice=ruleTitle[i]+": "+RuleError(i);SetFooter();return;}
   }
   if(g_step!=STEP_IDLE){setNotice="Finish order placement first.";SetFooter();return;}
   string warning=RuleWarning();
   if(warning!="" && (!setConfirm || setNotice!=warning)){
      setConfirm=true;setDiscard=false;setNotice=warning;SetFooter();return;
   }
   setConfirm=false;
   if(!CommitRules()){SetFooter();return;}
   CloseSettings();CompactRebuild();UpdateAutoTriggerPreviewLines();
}
bool SettingsEvent(int id,long lp,double dp,string sp){
   bool click=id==CHARTEVENT_OBJECT_CLICK;
   if(!settingsOpen){
      if(click && sp==P+"SETTINGS"){
         ObjectSetInteger(0,sp,OBJPROP_STATE,false);OpenSettings();return true;
      }
      return click && StringFind(sp,SET_UI)==0;
   }
   if(id==CHARTEVENT_MOUSE_MOVE){
      if(setTab==2)return true;
      int offset=(int)dp-setY-SC(56);
      if(lp>=setX && lp<setX+setW && offset>=0 && dp<setY+setH-SC(53)){
         int index=setRows*setPage+offset/SC(26);
         if(index>=0 && index<setCount)FocusRule(setVisible[index]);
      }
      return true;
   }
   if(id==CHARTEVENT_OBJECT_ENDEDIT && StringFind(sp,SET_UI)==0){
      bool confirmed=setConfirm;
      if(ReadEdits() && confirmed!=setConfirm)SetFooter();
      return true;
   }
   if(id==CHARTEVENT_KEYDOWN && lp==27)sp=SetID("X");
   else if(!click)return id==CHARTEVENT_CLICK || id==CHARTEVENT_KEYDOWN;
   if(StringFind(sp,SET_UI)!=0){
      if(StringFind(sp,P)==0)ObjectSetInteger(0,sp,OBJPROP_STATE,false);
      return true;
   }
   string k=StringSubstr(sp,StringLen(SET_UI));
   if(ObjectGetInteger(0,sp,OBJPROP_TYPE)==OBJ_BUTTON)ObjectSetInteger(0,sp,OBJPROP_STATE,false);
   else if(k!="X")return true;
   if(setTab==2){JSettingsClick(k);return true;}
   if(k=="footCancel" || k=="X"){
      if(k=="X" && !setDiscard && (!ReadEdits()||DraftChanged())){
         setDiscard=true;setConfirm=false;setNotice="Discard unsaved changes? Click Discard or X again.";SetFooter();return true;
      }
      CloseSettings();return true;
   }
   if(!ReadEdits())return true;
   if(k=="System"){setConfirm=false;setDiscard=false;JOpenSettings();return true;}
   if(k=="footSave"){SaveSettings();return true;}
   setConfirm=false;setDiscard=false;setNotice="";
   if(k=="Rules"||k=="Manage"){setTab=k=="Rules"?0:1;setFocus=-1;setPage=0;}
   else if(k=="Reset")ResetOrigin("Settings");
   else if(k=="footPrev")setPage=(setPage+setPages-1)%setPages;
   else if(k=="footNext")setPage=(setPage+1)%setPages;
   else if(k=="M")draft.value[13]=draft.value[13]==TRAIL_EMA?TRAIL_CANDLE:TRAIL_EMA;
   else{
      int i=(int)StringToInteger(StringSubstr(k,1));
      if(i<0||i>=SET_COUNT)return true;
      setFocus=i;
      string op=StringSubstr(k,0,1);
      if(op=="T" && setFlags[i]!="")draft.enabled[i]=!draft.enabled[i];
      else if(op=="D"||op=="U"){
         double v=NormalizeDouble(draft.value[i]+(op=="U"?1:-1)*setSteps[i],8);
         if(!ValidRule(i,v)){setNotice=RuleError(i);SetFooter();return true;}
         draft.value[i]=v;
         ObjectSetString(0,SetID("E"+(string)i),OBJPROP_TEXT,RuleText(v));
         ObjectSetInteger(0,SetID("E"+(string)i),OBJPROP_FONTSIZE,FitPoints(RuleText(v),"Arial Bold",SCF(8),SC(44),SC(18)));
         SetFooter();return true;
      }else return true;
   }
   RenderSettings();return true;
}