// Only EA-owned buttons. Native entry, SL and TP objects are never changed.
#define DIRECT_PREFIX "RMTag115_"
string DirectName(int ticket){
   return DIRECT_PREFIX+(string)AccountNumber()+"_"+(string)ticket;
}
bool DirectEligible(){
   return OrderCloseTime()==0 && OrderMagicNumber()==MagicNumber && OrderSymbol()==Symbol() &&
          (OrderType()==OP_BUY || OrderType()==OP_SELL);
}
bool DirectLive(int account,int ticket){
   return account==AccountNumber() && ticket>0 && OrderSelect(ticket,SELECT_BY_TICKET) &&
          OrderTicket()==ticket && DirectEligible();
}
bool DirectSaveAllowed(){
   if(directTicket<0) return true; // original Utility workflow includes history
   if(g_tagSelectedTicket==directTicket && DirectLive(directAccount,directTicket)) return true;
   CloseTagWindow();
   SetStatus("Trade no longer available",TH_RED);
   return false;
}
void DirectTagClick(string name){
   if(ObjectFind(0,name)<0) return;
   ObjectSetInteger(0,name,OBJPROP_STATE,false);
   if(g_step!=STEP_IDLE || g_fullCloseMenuOpen || g_halfCloseMenuOpen || g_scaleInPickerOpen) return;
   int account=AccountNumber();
   int ticket=(int)StringToInteger(StringSubstr(name,StringLen(DIRECT_PREFIX+(string)account+"_")));
   if(name!=DirectName(ticket) || !DirectLive(account,ticket) || FindTagIndex(ticket)>=0) return;
   if(reportOpen){ reportOpen=false; CompactRebuild(); }
   g_tagLastObjClickMs=GetTickCount();
   OpenTagWindow();
   directTicket=ticket; directAccount=account;
   g_tagSelectedTicket=ticket;
   // v70 (Change 3): این تیکت اگه قبلاً تگ خورده باشه، Mental State خامش رو از قبل ست
   // می‌کنیم - همون متغیری که BuildTagWindow() برای هایلایت دکمه‌های Mental State
   // (استپ ۳) استفاده می‌کنه، پس نیازی به منطق هایلایت جدا نیست. GetTagMentalStateRaw()
   // "" برمی‌گردونه (نه "N/A" - اون فقط fallback نمایشی CSV Export‌ه) اگه تگ نخورده یا
   // Mental State ست نشده بود - دقیقاً همون رفتار "همه خاموش" فعلی حفظ می‌شه.
   // هایلایت Strategy/Setup توی BuildTagWindow() مستقیماً از GetTagStrategy/GetTagSetup
   // خونده می‌شه (نیازی به متغیر جدا نیست).
   g_tagSelectedMentalState = GetTagMentalStateRaw(g_tagSelectedTicket);
   // FEAT-037 (v81): همون الگو - چک‌لیست کانتکست persisted این تیکت (اگه از قبل انجام
   // شده) از قبل توی سشن ست می‌شه، تا BuildTagWindow() (استپ ۱) درست هایلایتش کنه.
   g_ctxSelLevel  = GetCtxLevelBool(g_tagSelectedTicket);
   g_ctxSelCycle  = GetCtxCycleBool(g_tagSelectedTicket);
   g_ctxSelTime   = GetCtxTimeBool(g_tagSelectedTicket);
   g_ctxSelCandle = GetCtxCandleBool(g_tagSelectedTicket);
   g_ctxSelNone   = GetCtxNoneBool(g_tagSelectedTicket);
   g_tagStep = 1;  // FEAT-037: استپ بعدی حالا چک‌لیست کانتکسته (نه Strategy)
   BuildTagWindow();

}
bool TagOverlapsLine(int y,int height,double &levels[]){
   for(int i=0;i<ArraySize(levels);i++){
      int x=0,py=0;
      if(levels[i]>0 && ChartTimePriceToXY(0,0,Time[0],levels[i],x,py) && py>=y-3 && py<=y+height+3) return true;
   }
   return false;
}
void RefreshDirectTags(){
   if(directTicket>0 && !DirectLive(directAccount,directTicket)) CloseTagWindow();
   int tickets[]; double levels[];
   int n=0;
   if(g_step==STEP_IDLE && !g_tagWindowOpen && !g_halfCloseMenuOpen && !g_fullCloseMenuOpen && !g_scaleInPickerOpen){
      for(int i=OrdersTotal()-1;i>=0;i--){
         if(!OrderSelect(i,SELECT_BY_POS,MODE_TRADES) || OrderSymbol()!=Symbol()) continue;
         int p=ArraySize(levels); ArrayResize(levels,p+3);
         levels[p]=OrderOpenPrice(); levels[p+1]=OrderStopLoss(); levels[p+2]=OrderTakeProfit();
         if(DirectEligible() && FindTagIndex(OrderTicket())<0){ArrayResize(tickets,n+1);tickets[n++]=OrderTicket();}
      }
   }
   int h=SC(18),w=SC(94),used[];
   string visible="|";
   for(int k=0;k<n;k++){
      if(!DirectLive(AccountNumber(),tickets[k])) continue;
      int px=0,py=0;
      if(!ChartTimePriceToXY(0,0,Time[0],OrderOpenPrice(),px,py) || py<0 || py>=barY) continue;
      int x=SC(12),y=-1;
      for(int lane=0;lane<16;lane++){
         int top=py+((lane%2==0)?-h-5:5)+((lane%2==0)?-1:1)*(lane/2)*(h+3);
         if(top<0 || top+h>=barY || x+w>=dashboardW || TagOverlapsLine(top,h,levels)) continue;
         bool busy=false;
         for(int j=0;j<ArraySize(used);j++) if(MathAbs(used[j]-top)<h+2) busy=true;
         for(int xx=x;xx<=x+w;xx+=MathMax(1,w/4))
            if(IsOnPanel(xx,top) || IsOnPanel(xx,top+h)) busy=true;
         if(!busy){y=top;break;}
      }
      if(y<0) continue;
      int count=ArraySize(used);ArrayResize(used,count+1);used[count]=y;
      string name=DirectName(tickets[k]);
      visible+=name+"|";
      if(ObjectFind(0,name)<0) ObjectCreate(0,name,OBJ_BUTTON,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(0,name,OBJPROP_XSIZE,w);
      ObjectSetInteger(0,name,OBJPROP_YSIZE,h);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_BGCOLOR,TH_TAB);
      ObjectSetInteger(0,name,OBJPROP_COLOR,TH_WHITE);
      ObjectSetString(0,name,OBJPROP_FONT,"Arial Bold");
      string caption="Tag #"+(string)tickets[k];
      ObjectSetString(0,name,OBJPROP_TEXT,caption);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,Symbol()+" #"+(string)tickets[k]+" @ "+DoubleToString(OrderOpenPrice(),Digits));
      FitBtnFontHalf(name,caption,w,7);
   }
   for(int j=ObjectsTotal(0,0,OBJ_BUTTON)-1;j>=0;j--){
      string obj=ObjectName(0,j,0,OBJ_BUTTON);
      if(StringFind(obj,DIRECT_PREFIX)==0 && StringFind(visible,"|"+obj+"|")<0) ObjectDelete(0,obj);
   }
}
