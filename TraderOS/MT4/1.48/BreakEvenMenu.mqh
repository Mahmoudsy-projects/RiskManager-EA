// Snapshot the eligible tickets. Never expand the scope after opening the menu.
#define BE_UI "RM120BE_"
struct BEPosition {
   int ticket;
   string symbol;
   int side;
   double lots;
   double entry;
};
BEPosition beList[];
int beAccount,bePage,beRows,beX,beY,beW,beH;
bool beOpen=false,bePicking=false;

bool BEEligible(){
   return OrderCloseTime()==0 && OrderMagicNumber()==MagicNumber &&
          (OrderType()==OP_BUY || OrderType()==OP_SELL);
}
bool BERead(int k){
   return AccountNumber()==beAccount && OrderSelect(beList[k].ticket,SELECT_BY_TICKET) &&
          BEEligible() && OrderSymbol()==beList[k].symbol && OrderType()==beList[k].side &&
          OrderLots()==beList[k].lots && OrderOpenPrice()==beList[k].entry;
}
void BEHide(){
   ObjectsDeleteAll(0,BE_UI);
   beOpen=false;
   ChartRedraw();
}
void BERun(int ticket,bool chartOnly){
   bool basket=(ticket==0 && BreakEvenMode==BE_BASKET_AVERAGE);
   int done=0,failed=0,total=0;
   for(int k=0;k<ArraySize(beList);k++){
      string sym=beList[k].symbol;
      if(ticket>0 && ticket!=beList[k].ticket) continue;
      if(chartOnly && sym!=Symbol()) continue;
      total++;
      double base=beList[k].entry;
      if(basket){
         double value=0,volume=0;
         for(int j=0;j<ArraySize(beList);j++){
            if(beList[j].symbol!=sym || beList[j].side!=beList[k].side) continue;
            if(!BERead(j)){ volume=0; break; }
            value+=OrderLots()*OrderOpenPrice();
            volume+=OrderLots();
         }
         if(volume<=0) continue;
         base=value/volume;
      }
      if(!BERead(k)) continue;
      MqlTick quote;
      if(!SymbolInfoTick(sym,quote) || quote.bid<=0 || quote.ask<quote.bid) continue;
      int digits=(int)MarketInfo(sym,MODE_DIGITS);
      bool buy=OrderType()==OP_BUY;
      double spread=quote.ask-quote.bid;
      double target=NormalizeDouble(buy ? base+spread : base-spread,digits);
      double oldSL=OrderStopLoss();
      if(target<=0 || (buy ? quote.bid<=target : quote.ask>=target)) continue;
      // Do not undo a tighter trailing or manually protected stop.
      if(oldSL>0 && (buy ? oldSL>=target : oldSL<=target)) continue;
      if(OrderModify(OrderTicket(),OrderOpenPrice(),target,OrderTakeProfit(),0,clrNONE)){
         done++;
         CheckPrematureAction(beList[k].ticket,basket?"BE Basket":"BE");
      }else{
         int err=GetLastError();
         Print("BE #",beList[k].ticket," failed ",err);
         failed++;
      }
   }
   string msg="BE "+(string)done+"/"+(string)total;
   if(failed>0) msg+=" failed "+(string)failed;
   SetStatus(msg,failed>0?TH_RED:clrAqua);
   StartButtonFlash(P+"BTN_BE",CLR_FLASH_BE,g_beFlashEnd);
}

void BEDraw(){
   ObjectsDeleteAll(0,BE_UI);
   int gap=SC(4),row=SC(26),step=row+gap,count=ArraySize(beList);
   beRows=MathMax(1,MathMin(10,(barY-gap)/step-2));
   int start=bePage*beRows,shown=MathMin(beRows,count-start);
   bool pages=bePicking && count>beRows;
   beW=MathMin(dashboardW,SC(228));
   beH=gap+step*(bePicking ? 1+shown+(pages?1:0) : 3);
   if(beW<SC(146) || beH>barY){ BEHide(); SetStatus("Enlarge chart",TH_RED); return; }
   beX=MathMax(0,MathMin(dashboardW-beW,dashboardX>=beW+gap?dashboardX-gap-beW:dashboardX+PW+gap));
   beY=MathMax(0,MathMin(barY-beH,g_closeMenuAnchorY));
   int x=beX+gap,y=beY+gap,w=beW-2*gap,half=(w-gap)/2;
   RectWin(BE_UI+"BG",beX,beY,beW,beH,0);
   BtnC(BE_UI+"TITLE",x,y,w-step,row,bePicking?"Break Even - Select Trade":"Break Even",TH_HDR,0,8);
   BtnC(BE_UI+"X",x+w-row,y,row,row,"X",TH_XBTN,0,8);
   y+=step;
   if(!bePicking){
      BtnC(BE_UI+"ALL",x,y,w,row,"ALL",TH_CL_ALL,0,8);
      BtnC(BE_UI+"TRADE",x,y+step,half,row,"BY TRADE",TH_CL_SEL,0,8);
      BtnC(BE_UI+"CHART",x+half+gap,y+step,half,row,"BY CHART",TH_CL_CHART,0,8);
   }else{
      for(int k=start;k<start+shown;k++){
         string id=(string)beList[k].ticket;
         string label=beList[k].symbol+(beList[k].side==OP_BUY?" BUY ":" SELL ")+DoubleToString(beList[k].lots,2)+" #"+id;
         BtnC(BE_UI+"T"+id,x,y,w,row,label,TH_ROW,0,8);
         FitBtnFontHalf(BE_UI+"T"+id,label,w,8);
         y+=step;
      }
      if(pages && start>0) BtnC(BE_UI+"PREV",x,y,half,row,"< Prev",TH_ROW,0,8);
      if(pages && start+shown<count) BtnC(BE_UI+"NEXT",x+half+gap,y,half,row,"Next >",TH_ROW,0,8);
   }
   ChartRedraw();
}
void ManualBE(){
   if(g_step!=STEP_IDLE || g_tagWindowOpen || g_halfSelWindowOpen || g_scaleInPickerOpen) return;
   beAccount=AccountNumber();
   ArrayResize(beList,0);
   for(int i=0;i<OrdersTotal();i++){
      if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES) || !BEEligible()) continue;
      int k=ArraySize(beList);
      if(ArrayResize(beList,k+1)!=k+1) return;
      beList[k].ticket=OrderTicket();
      beList[k].symbol=OrderSymbol();
      beList[k].side=OrderType();
      beList[k].lots=OrderLots();
      beList[k].entry=OrderOpenPrice();
   }
   if(ArraySize(beList)==0){ SetStatus("BE: no trades",clrAqua); return; }
   if(ArraySize(beList)==1 && beList[0].symbol==Symbol()){ BERun(beList[0].ticket,true); return; }
   beOpen=true; bePicking=false; bePage=0;
   BEDraw();
}
bool BEEvent(int id,long lp,double dp,string sp){
   bool own=(id==CHARTEVENT_OBJECT_CLICK && StringFind(sp,BE_UI)==0);
   if(!beOpen) return own;
   if(id==CHARTEVENT_CHART_CHANGE || (id==CHARTEVENT_KEYDOWN && lp==27)){
      BEHide(); return id==CHARTEVENT_KEYDOWN;
   }
   if(id==CHARTEVENT_CLICK){
      if(!InsideBox((int)lp,(int)dp,beX,beY,beW,beH) && !IsOnPanel((int)lp,(int)dp)) BEHide();
      return true;
   }
   if(id!=CHARTEVENT_OBJECT_CLICK) return false;
   if(!own){ BEHide(); ObjectSetInteger(0,sp,OBJPROP_STATE,false); return true; }
   if(ObjectFind(0,sp)<0) return true;
   ObjectSetInteger(0,sp,OBJPROP_STATE,false);
   if(sp==BE_UI+"X"){ BEHide(); return true; }
   if(!bePicking){
      if(sp==BE_UI+"TRADE"){ bePicking=true; BEDraw(); }
      else if(sp==BE_UI+"ALL" || sp==BE_UI+"CHART"){ BEHide(); BERun(0,sp==BE_UI+"CHART"); }
   }else if(sp==BE_UI+"NEXT" || sp==BE_UI+"PREV"){
      bePage+=(sp==BE_UI+"NEXT"?1:-1); BEDraw();
   }else{
      for(int k=0;k<ArraySize(beList);k++){
         if(sp!=BE_UI+"T"+(string)beList[k].ticket) continue;
         BEHide(); BERun(beList[k].ticket,false); break;
      }
   }
   return true;
}
