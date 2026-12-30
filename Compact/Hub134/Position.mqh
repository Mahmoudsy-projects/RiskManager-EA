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
// Capture every sample, paint only the latest. Release always saves the
// exact mouse position, even if it arrives between two timer frames.
bool dragDirty=false,outlineReady=false;
string edges[4];
void CaptureDrag(int x,int y){
   int oldX=dragX,oldY=dragY;
   dragX=MathMax(0,MathMin(dragMaxX,x-dragDX));
   dragY=MathMax(0,MathMin(dragMaxY,y-dragDY));
   if(!outlineReady || dragX!=oldX || dragY!=oldY) dragDirty=true;
}

void PaintDragFrame(){
   if(!dragDirty || dragKey=="") return;
   dragDirty=false;
   for(int i=0;i<4;i++){
      if(!outlineReady) edges[i]="RMDrag_"+dragKey+(string)i;
      string n=edges[i];
      if(!outlineReady){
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
   outlineReady=true;
   ChartRedraw();
}
void EndMove(bool save){
   if(dragKey=="") return;
   bool toggle=save && folded && MathAbs(dragX-hubLeft)+MathAbs(dragY-hubTop)<HubPx(4);
   if(save && !toggle && (dragX!=hubLeft || dragY!=hubTop)) SaveOrigin("Hub130",dragX,dragY);
   if(outlineReady) for(int i=0;i<4;i++) ObjectDelete(0,edges[i]);
   outlineReady=false; dragDirty=false;
   ChartSetInteger(0,CHART_MOUSE_SCROLL,scrollBefore);
   dragKey=""; dragGuard=true; dragEnd=GetTickCount();
   if(toggle) VToggle();
}
void DragWatch(){
   if(dragKey!="" && GetTickCount()-dragAt>4000) EndMove(false);
}
bool DragInput(int id,long lp,double dp,string flags){
   uint now=GetTickCount();
   if(id==CHARTEVENT_OBJECT_CLICK || id==CHARTEVENT_CLICK){
      if(otherGrip) return true;
      if(dragKey!="") {CaptureDrag((int)lp,(int)dp); EndMove(true); ReflowAfterDrag(); return true;}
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
      otherGrip=GripContains("RM9_EA_GRIP",x,y) || GripContains("RM9_Report_GRIP",x,y);
      if(otherGrip) return true;
      if(!SelectGrip(x,y)) return false;
      dragMaxX=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS)-dragW;
      dragMaxY=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0)-dragH;
      if(ObjectFind(0,"RM9_COMPACT")==0) dragMaxY=(int)ObjectGetInteger(0,"RM9_COMPACT",OBJPROP_YDISTANCE)-dragH;
      scrollBefore=(bool)ChartGetInteger(0,CHART_MOUSE_SCROLL);
      ChartSetInteger(0,CHART_MOUSE_SCROLL,false);
      UseFastClock();
   }
   if(otherGrip){
      if(!pressed){otherGrip=false;dragEnd=now;dragGuard=true;}
      return true;
   }
   if(dragKey=="") return false;
   dragAt=now;
   CaptureDrag(x,y);
   if(pressed && (start || !previewFast)) PaintDragFrame();
   if(!pressed){ EndMove(true); ReflowAfterDrag(); }
   return true;
}

bool SelectGrip(int x,int y){
   if(attached || !HubInside(x,y)) return false;
   if(!folded && !GripContains(VName("Grip"),x,y)) return false;
   dragKey="Hub";dragW=boxW;dragH=boxH;
   dragDX=x-hubLeft; dragDY=y-hubTop;
   return true;
}
void ReflowAfterDrag(){PositionButtons(true);ChartRedraw();}
