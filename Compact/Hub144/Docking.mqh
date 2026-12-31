// Chart-local, read-only anchor. Convert rectangle distances to upper-left pixels.
enum HubPlacement { AUTO_DOCK, FREE_FLOAT };
input HubPlacement HubPositionMode=AUTO_DOCK;
int eaLeft,eaTop,eaW,eaH,hubBottomLimit;
int boxW,boxH,slotCount,stepY,headH;
bool folded=true,attached=false;
int pageStart=0,missingFrames=0;
string VName(string id){return PFX+"Btn_"+id;}
bool HubInside(int x,int y){
   return x>=hubLeft && x<hubLeft+boxW && y>=hubTop && y<hubTop+boxH;
}
bool ReadRect(string name,int &x,int &y,int &w,int &h){
   if(ObjectFind(0,name)!=0 || ObjectGetInteger(0,name,OBJPROP_TYPE)!=OBJ_RECTANGLE_LABEL) return false;
   int c=(int)ObjectGetInteger(0,name,OBJPROP_CORNER);
   x=(int)ObjectGetInteger(0,name,OBJPROP_XDISTANCE);
   y=(int)ObjectGetInteger(0,name,OBJPROP_YDISTANCE);
   w=(int)ObjectGetInteger(0,name,OBJPROP_XSIZE);
   h=(int)ObjectGetInteger(0,name,OBJPROP_YSIZE);
   if(c==CORNER_RIGHT_UPPER || c==CORNER_RIGHT_LOWER) x=hubWidth-x-w;
   if(c==CORNER_LEFT_LOWER || c==CORNER_RIGHT_LOWER) y=hubChartH-y-h;
   return w>0 && h>0 && x>=0 && y>=0 && x<hubWidth && y<hubChartH;
}
bool ReadEaBounds(){
   int x=0,y=0,w=0,h=0,bx,by,bw,bh,limit=hubChartH;
   bool found=ReadRect("RM9_TITLEBAR",x,y,w,h);
   if(ReadRect("RM9_COMPACT",bx,by,bw,bh)) limit=by;
   if(found && ReadRect("RM9_BG",bx,by,bw,bh)){
      h=MathMax(h,by+bh-y);
      w=MathMax(w,bx+bw-x);
   }
   if(!found){
      if(eaW>0 && ++missingFrames<3 && eaLeft+eaW<=hubWidth && eaTop<hubChartH) return false;
      x=0;y=0;w=0;h=0;
   }else missingFrames=0;
   bool changed=x!=eaLeft || y!=eaTop || w!=eaW || h!=eaH || limit!=hubBottomLimit;
   eaLeft=x;eaTop=y;eaW=w;eaH=h;hubBottomLimit=limit;
   attached=found && HubPositionMode==AUTO_DOCK;
   return changed;
}
bool ReadViewport(){
   int dpi=HubDpi(),cw=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS),
       ch=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   bool changed=cw!=hubWidth || ch!=hubChartH || dpi!=hubDpi;
   hubWidth=cw;hubChartH=ch;hubDpi=dpi;
   return ReadEaBounds() || changed;
}
void RecomputeEffectiveSizes(){
   ReadViewport();
   g_effBtnGap=MathMax(1,HubPx(MathMin(6,BtnGap)));
   g_effBtnWidth=HubPx(102); g_effMasterBtnWidth=g_effBtnWidth; g_effLabelBtnWidth=g_effBtnWidth;
   hubHeight=HubPx(24);
}
int Bound(int v,int hi){return MathMax(0,MathMin(v,hi));}
// Geometry only. Recompute from the original saved point, never from a previous clamp.
void VGeometry(int rows,int savedX,int savedY){
   int gap=HubPx(4),aboveGap=HubPx(1);
   int bottom=MathMax(0,hubBottomLimit);
   boxW=MathMin(hubWidth,attached?eaW:HubPx(110));
   headH=MathMax(1,(int)MathRound(21*boxW/110.0)); // Same header ratio as Technical Hub
   int desired=HubPx(MathMax(20,MathMin(32,BtnHeight+2)))+g_effBtnGap;
   int top=0,available=bottom;
   int x=savedX<0?hubWidth-boxW-HubPx(8):savedX;
   int y=savedY<0?HubPx(MathMax(4,PanelTopY)):savedY;
   if(attached){
      int left=eaLeft-gap-boxW,right=eaLeft+eaW+gap;
      int above=MathMax(0,eaTop-aboveGap),below=eaTop+eaH+gap;
      x=eaLeft; y=eaTop;
      if(folded && above>=headH) y=above-headH;
      else if(left>=0) x=left;
      else if(right+boxW<=hubWidth) x=right;
      else if(MathMax(above,bottom-below)>=(folded?headH:HubPx(90))){
         if(above>=bottom-below){available=above;y=0;}
         else {top=below; available=bottom-top;y=top;}
      }else{
         int l=MathMax(0,eaLeft-gap),r=MathMax(0,hubWidth-right);
         if(MathMax(l,r)>=HubPx(45) || MathMax(above,bottom-below)<HubPx(36)){
            boxW=MathMax(l,r);x=l>=r?0:right;
         }else if(above>=bottom-below){available=above;y=0;}
         else {top=below;available=bottom-top;y=top;}
      }
   }
   // Free mode retains its independent point; only displace it on a collision.
   if(!attached && eaW>0){
      x=Bound(x,hubWidth-boxW); y=Bound(y,bottom-headH);
      int lower=eaTop+eaH+gap;
      if(x<eaLeft+eaW && x+boxW>eaLeft &&
         y<eaTop+eaH && y+(folded?headH:headH+rows*desired)>eaTop){
         if(y>=lower) {top=lower;available=bottom-top;}
         else if(eaTop-gap-y>=(folded?headH:HubPx(90))) {available=eaTop-gap-y;top=y;}
         else if(eaLeft-gap>=boxW) x=eaLeft-gap-boxW;
         else if(eaLeft+eaW+gap+boxW<=hubWidth) x=eaLeft+eaW+gap;
         else if(bottom-lower>=eaTop && bottom-lower>=headH){top=lower;available=bottom-top;y=top;}
         else if(eaTop>gap+headH){available=eaTop-gap;y=0;}
         else {int freeL=MathMax(0,eaLeft-gap),freeR=MathMax(0,hubWidth-eaLeft-eaW-gap);
            boxW=MathMax(freeL,freeR);x=freeL>=freeR?0:hubWidth-boxW;}
      }
   }
   hubPad=MathMin(HubPx(4),boxW/10);
   if(!folded && attached && top==0 && available==bottom && bottom-y>=headH+6*desired)
      available=bottom-y;
   if(!folded && !attached && top==0 && available==bottom && bottom-y>=headH+6*desired)
      available=bottom-y;
   if(!folded) headH=MathMin(headH,available/3);
   headH=MathMin(headH,available);
   stepY=MathMin(desired,MathMax(1,(available-headH)/2));
   slotCount=MathMax(1,(available-headH)/MathMax(1,stepY));
   boxH=folded?headH:headH+MathMin(rows,slotCount)*stepY;
   if(!folded && available<3) boxH=0;
   if(attached && available<bottom && top==0 && y==0) y=available-boxH;
   hubLeft=Bound(x,hubWidth-boxW);
   hubTop=MathMax(top,Bound(y,bottom-boxH));
   hubHeight=MathMax(1,stepY-MathMin(g_effBtnGap,stepY/4));
}
