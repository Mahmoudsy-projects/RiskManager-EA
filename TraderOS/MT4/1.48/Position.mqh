string PosKey(string panel){return "RMCompact."+IntegerToString(ChartID())+"."+panel;}
int SavedAxis(string panel,string axis,int fallback,int limit){
   string k=PosKey(panel)+axis;
   int pos=GlobalVariableCheck(k)?(int)GlobalVariableGet(k):fallback;
   return MathMax(0,MathMin(limit,pos));
}
void SaveOrigin(string panel,int x,int y){
   GlobalVariableSet(PosKey(panel)+"X",x);
   GlobalVariableSet(PosKey(panel)+"Y",y);
}
void ResetOrigin(string panel){
   GlobalVariableDel(PosKey(panel)+"X");
   GlobalVariableDel(PosKey(panel)+"Y");
}
void MakeHandle(string name){
   ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1000003);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"Drag to move");
}

// Only the outline moves while dragging. Layout and persistence run once on release.
string dragKey="";
int dragDX,dragDY,dragW,dragH,dragX,dragY,dragMaxX,dragMaxY;
bool otherGrip=false,scrollBefore=false,wasPressed=false,dragGuard=false;
uint dragAt=0,dragEnd=0;
bool GripContains(string n,int x,int y){
   if(ObjectFind(0,n)!=0) return false;
   int dx=x-(int)ObjectGetInteger(0,n,OBJPROP_XDISTANCE);
   int dy=y-(int)ObjectGetInteger(0,n,OBJPROP_YDISTANCE);
   return dx>=0 && dy>=0 && dx<ObjectGetInteger(0,n,OBJPROP_XSIZE) && dy<ObjectGetInteger(0,n,OBJPROP_YSIZE);
}
void Outline(int x,int y){
   dragX=MathMax(0,MathMin(dragMaxX,x-dragDX));
   dragY=MathMax(0,MathMin(dragMaxY,y-dragDY));
   for(int i=0;i<4;i++){
      string n="RMDrag_"+dragKey+(string)i;
      if(ObjectFind(0,n)<0){
         ObjectCreate(0,n,OBJ_RECTANGLE_LABEL,0,0,0);
         ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
         ObjectSetInteger(0,n,OBJPROP_BORDER_TYPE,BORDER_FLAT);
         ObjectSetInteger(0,n,OBJPROP_COLOR,clrTeal);
         ObjectSetInteger(0,n,OBJPROP_BGCOLOR,clrTeal);
         ObjectSetInteger(0,n,OBJPROP_XSIZE,i<2?dragW:2);
         ObjectSetInteger(0,n,OBJPROP_YSIZE,i<2?2:dragH);
      }
      ObjectSetInteger(0,n,OBJPROP_XDISTANCE,dragX+(i==3?dragW-2:0));
      ObjectSetInteger(0,n,OBJPROP_YDISTANCE,dragY+(i==1?dragH-2:0));
   }
   ChartRedraw();
}
void EndMove(bool save){
   if(dragKey=="") return;
   if(save) SaveOrigin(dragKey,dragX,dragY);
   for(int i=0;i<4;i++) ObjectDelete(0,"RMDrag_"+dragKey+(string)i);
   ChartSetInteger(0,CHART_MOUSE_SCROLL,scrollBefore);
   dragKey=""; dragGuard=true; dragEnd=GetTickCount();
}
void DragWatch(){
   if(dragKey!="" && GetTickCount()-dragAt>4000) EndMove(false);
}
bool DragInput(int id,long lp,double dp,string flags){
   uint now=GetTickCount();
   if(id==CHARTEVENT_OBJECT_CLICK || id==CHARTEVENT_CLICK){
      if(otherGrip) return true;
      if(dragKey!="") {EndMove(true); ReflowAfterDrag(); return true;}
      return dragGuard && now-dragEnd<250;
   }
   if(id==CHARTEVENT_KEYDOWN && lp==27 && dragKey!=""){EndMove(false);return true;}
   if(id!=CHARTEVENT_MOUSE_MOVE) return false;
   int x=(int)lp,y=(int)dp;
   bool pressed=((int)StringToInteger(flags)&1)!=0;
   bool start=pressed && !wasPressed;
   wasPressed=pressed;
   if(start){
      dragGuard=false;
      otherGrip=GripContains("DrawPanel_Btn_Grip",x,y);
      if(otherGrip) return true;
      if(!SelectGrip(x,y)) return false;
      dragMaxX=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS)-dragW;
      dragMaxY=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0)-dragH;
      if(ObjectFind(0,"RM9_COMPACT")==0) dragMaxY=(int)ObjectGetInteger(0,"RM9_COMPACT",OBJPROP_YDISTANCE)-dragH;
      scrollBefore=(bool)ChartGetInteger(0,CHART_MOUSE_SCROLL);
      ChartSetInteger(0,CHART_MOUSE_SCROLL,false);
   }
   if(otherGrip){
      if(!pressed){otherGrip=false;dragEnd=now;dragGuard=true;}
      return true;
   }
   if(dragKey=="") return false;
   if(pressed && !start && now-dragAt<16) return true;
   dragAt=now;
   Outline(x,y);
   if(!pressed){ EndMove(true); ReflowAfterDrag(); }
   return true;
}

bool SelectGrip(int x,int y){
   if(g_step!=STEP_IDLE || g_fullCloseMenuOpen || g_halfCloseMenuOpen || GripContains("DrawPanel_Btn_Grip",x,y)) return false;
   if(settingsOpen){
      if(!GripContains(SetID("Grip"),x,y)||!ReadEdits())return false;
      dragKey="Settings";dragW=setW;dragH=setH;dragDX=x-setX;dragDY=y-setY;
   }else if(GripContains(P+"Report_GRIP",x,y)){
      dragKey="Report";dragW=reportW;dragH=reportH;dragDX=x-reportX;dragDY=y-reportY;
   }else if(GripContains(P+"EA_GRIP",x,y)){
      dragKey="EA";dragW=PW;dragH=TH+ComputeBodyH();dragDX=x-dashboardX;dragDY=y-dashboardY;
   }else return false;
   return true;
}
void ReflowAfterDrag(){if(settingsOpen)RenderSettings();else CompactRebuild();}
