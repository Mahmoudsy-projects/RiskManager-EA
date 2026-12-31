// Draw the gear ourselves: MT4 buttons can replace the Unicode glyph with '?'.
void DrawSettingsGear(int x,int y){
   string name=P+"SETTINGS";
   int w=MathMax(9,SC(21)),h=MathMax(9,SC(20));
   uint pixels[];
   ArrayResize(pixels,w*h);
   for(int j=0;j<h;j++)for(int i=0;i<w;i++){
      double dx=(i+0.5-w/2.0)/h,dy=(j+0.5-h/2.0)/h;
      double r=MathSqrt(dx*dx+dy*dy);
      double outer=(MathCos(8*MathArctan(dy/(dx+1e-9)))>0?0.398:0.302);
      pixels[j*w+i]=ColorToARGB(r>0.132&&r<outer?TH_WHITE:TH_TAB);
   }
   string res="::RM126Gear";
   if(ResourceCreate(res,pixels,w,h,0,0,w,COLOR_FORMAT_XRGB_NOALPHA)){
      ObjectCreate(0,name,OBJ_BITMAP_LABEL,0,0,0);
      ObjectSetInteger(0,name,OBJPROP_XDISTANCE,x);
      ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetString(0,name,OBJPROP_BMPFILE,0,res);
      ObjectSetString(0,name,OBJPROP_BMPFILE,1,res);
   }else BtnC(name,x,y,w,h,"...",TH_TAB,0,8);
   ObjectSetInteger(0,name,OBJPROP_ZORDER,1000010);
   ObjectSetString(0,name,OBJPROP_TOOLTIP,"Settings");
}
#include "Position.mqh"
const bool CompactLayout=true;
bool reportOpen=false,showManage=false;
int reportX,reportY,reportW,reportH,barY;

int UtilityBodyHeight(){return GP+8*(ACT_H+GP);}
int ComputeBodyH(){
   if(g_minimized) return 0;
   if(g_dashboardMode==DASH_UTILITY) return UtilityBodyHeight();
   return GP+2*(ACT_H+GP)+2*(MP_H+GP)+(showManage?SC(18)+5*(ACT_H+GP):0);
}
bool InsideBox(int x,int y,int left,int top,int w,int h){
   return x>=left && y>=top && x<left+w && y<top+h;
}
bool CompactHit(int x,int y){
   if(settingsOpen)return true;
   if(y>=barY || (reportOpen && InsideBox(x,y,reportX,reportY,reportW,reportH))) return true;
   if((g_fullCloseMenuOpen || g_halfCloseMenuOpen) &&
      InsideBox(x,y,g_closeMenuAnchorX,g_closeMenuAnchorY,g_closeMenuAnchorW,2*(CLOSE_GRID_ROW_H+CLOSE_GRID_GAP))) return true;
   string bg="DrawPanel_HubBg";
   if(ObjectFind(0,bg)<0) return false;
   int top=(int)ObjectGetInteger(0,bg,OBJPROP_YDISTANCE);
   return InsideBox(x,y,(int)ObjectGetInteger(0,bg,OBJPROP_XDISTANCE),top-SC(20),
      (int)ObjectGetInteger(0,bg,OBJPROP_XSIZE),(int)ObjectGetInteger(0,bg,OBJPROP_YSIZE)+SC(20));
}
// Display only. Overrides use the unit shown in the tooltip.
input double SpreadWhiteMax=0;  // 0 = preset
input double SpreadOrangeMax=0; // 0 = preset
color SpreadTint(double value,double normal,double high){
   if(normal<=0 || high<=normal) return clrSilver;
   if(value<=normal) return clrWhite;
   return value<=high?clrOrange:clrRed;
}
void PaintSpread(){
   string label=P+"L_SPREAD";
   if(ObjectFind(0,label)<0) return;
   string sym=Symbol();
   StringToUpper(sym);
   bool gold=StringFind(sym,"XAUUSD")>=0 || StringFind(sym,"GOLD")>=0;
   string currencies="|USD|EUR|JPY|GBP|AUD|CAD|CHF|NZD|";
   string baseCcy=SymbolInfoString(Symbol(),SYMBOL_CURRENCY_BASE);
   string quoteCcy=SymbolInfoString(Symbol(),SYMBOL_CURRENCY_PROFIT);
   bool fx=StringLen(baseCcy)==3 && StringLen(quoteCcy)==3 &&
      StringFind(currencies,"|"+baseCcy+"|")>=0 && StringFind(currencies,"|"+quoteCcy+"|")>=0;
   double unit=gold?1.0:fx?(quoteCcy=="JPY"?0.01:0.0001):Point;
   double normal=gold?0.50:fx?1.2:0;
   double high=gold?0.70:fx?2.0:0;
   if(SpreadWhiteMax>0) normal=SpreadWhiteMax;
   if(SpreadOrangeMax>0) high=SpreadOrangeMax;
   MqlTick tick;
   bool valid=unit>0 && SymbolInfoTick(Symbol(),tick) && tick.bid>0 && tick.ask>=tick.bid;
   int decimals=gold?Digits:fx?MathMax(0,Digits-(quoteCcy=="JPY"?2:4)):0;
   double value=valid?NormalizeDouble((tick.ask-tick.bid)/unit,decimals):0;
   string text=valid?"S "+DoubleToString(value,decimals):"S --";
   color tint=valid?SpreadTint(value,normal,high):clrSilver;
   if(ObjectGetString(0,label,OBJPROP_TEXT)==text && ObjectGetInteger(0,label,OBJPROP_COLOR)==tint) return;
   ObjectSetString(0,label,OBJPROP_TEXT,text);
   FitCell(label,text);
   ObjectSetInteger(0,label,OBJPROP_COLOR,tint);
   string units=gold?"USD":fx?"pips":"points";
   string limits=normal>0 && high>normal?StringFormat(" | white <= %g | orange <= %g | red above",normal,high):" | set both spread limits";
   ObjectSetString(0,label,OBJPROP_TOOLTIP,"Spread ("+units+")"+limits);
}
void CompactHeader(string key,int x,int y,int w){
   string n=P+key+"_GRIP";
   RectC(n,x,y,w-SC(42),SC(21),TH_TITLEBAR,CORNER_LEFT_UPPER);
   MakeHandle(n);
   if(key=="EA"){
      RectC(P+"SPREAD_BG",x+SC(19),y+SC(1),w-SC(62),SC(19),C'32,35,39',0);
      LblCC(P+"L_SPREAD",x+SC(19),y,w-SC(62),SC(21),"--",clrSilver,8,true);
      PaintSpread();
      // Six decorative dots below the existing grip's hit-test priority.
      int dot=SC(2),pitch=SC(5);
      int cx=x+SC(10),cy=y+(SC(21)-dot-pitch)/2;
      for(int i=0;i<6;i++){
         string mark=n+"_DOT"+(string)i;
         RectC(mark,cx+(i%3-1)*pitch,cy+(i/3)*pitch,dot,dot,TH_NEUTRAL);
         ObjectSetInteger(0,mark,OBJPROP_COLOR,TH_NEUTRAL);
         ObjectSetString(0,mark,OBJPROP_TOOLTIP,"Drag to move");
      }
   }
   BtnC(P+key+"_RESET",x+w-SC(42),y,SC(21),SC(21),"R",TH_TAB,0,7);
   ObjectSetString(0,P+key+"_RESET",OBJPROP_TOOLTIP,"Reset position");
}
#include "ReportWindow.mqh"

void CompactBar(){
   g_statusBoxTop=barY;
   RectC(P+"COMPACT",0,barY,dashboardW,SC(30),TH_PANEL_BG,0);
   string ids[6]={"L_STATUS","L_RISKINFO","L_TRISK","L_FDD","L_MKTCD","L_BEHCD"};
   int ends[6]={21,39,56,74,87,100};
   int room=dashboardW*17/100-SC(6),pt=SCF(8);
   barMetrics=METRIC_FULL;
   if(FitPoints("Open Risk: 0.00%/5.00%","Arial Bold",pt,room,SC(30))<pt ||
      FitPoints("Floating: -0.00% / 2.00%","Arial Bold",pt,room,SC(30))<pt)
      barMetrics=FitPoints("Float -0.00%/2.00%","Arial Bold",pt,room,SC(30))==pt ? METRIC_SHORT : METRIC_STACK;
   int x=0;
   for(int j=0;j<6;j++){
      int end=dashboardW*ends[j]/100;
      if(j>0) RectC(P+"SEP"+(string)j,x,barY+SC(5),1,SC(20),TH_NEUTRAL,0);
      if((j==2 || j==3) && barMetrics==METRIC_STACK){
         string title=j==2?"Open Risk":"Floating";
         if(FitPoints(title,"Arial Bold",pt,end-x-SC(6),SC(15))<pt)
            title=j==2?"Open":"Float";
         LblCC(P+ids[j]+"_HEAD",x,barY,end-x,SC(15),title,RM_Txt(TH_NEUTRAL),8,true,0);
         LblCC(P+ids[j],x,barY+SC(15),end-x,SC(30)-SC(15),"",TH_NEUTRAL,8,true,0);
      }else LblCC(P+ids[j],x,barY+(j==0?SC(8):0),end-x,j==0?SC(14):SC(30),"",TH_NEUTRAL,8,true,0);
      if(j==0) LblCC(P+"L_STATUS2",x,barY+SC(15),end-x,SC(14),"",TH_NEUTRAL,7,false,0);
      x=end;
   }
}
void CompactOrder(bool market,int x,int y,int w){
   string b=P+(market?"BTN_MARKET":"BTN_PENDING");
   string n=P+(market?"L_MKT":"L_PND");
   BtnC(b,x,y,w,MP_H,"",market?clrWhite:clrGainsboro,0,9);
   ObjectSetInteger(0,b,OBJPROP_ZORDER,PANEL_ZORDER_FG_TOP);
   int lh=SC(17);
   LblCC(n+"1",x,y+MP_H/2-lh,w,lh,market?"MARKET":"PENDING",TH_WHITE,9,true);
   LblCC(n+"2",x,y+MP_H/2,w,lh,"ORDER",TH_WHITE,9,true);
}
void BuildPanel(){
   dashboardW=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   dashboardH=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   if(g_dashboardMode==DASH_REPORTS) g_dashboardMode=DASH_UTILITY;
   showManage=HasChartPosition();
   cellCount=0;
   // Reserve expansion space even while flat so the order buttons stay fixed.
   ApplyLayoutScale(MathMax(0.5,MathMin(dashboardH/470.0,dashboardW/130.0)));
   PW=SC(110); TH=SC(g_minimized?42:68); MX=SC(5); GP=SC(4);
   ACT_H=SC(28); MP_H=SC(42);
   barY=MathMax(0,dashboardH-SC(30));
   int full=SC(68)+GP+7*(ACT_H+GP)+2*(MP_H+GP)+SC(18);
   int x=SavedAxis("EA","X",PanelRight?dashboardW-PW-PanelX:PanelX,dashboardW-PW);
   // Reserve the chart title and a 24px toggle at display DPI, independent of panel scaling.
   int initialY=(int)MathRound(PanelY*dashboardDpi/96.0)+(int)MathRound(24*dashboardDpi/96.0);
   int y=SavedAxis("EA","Y",initialY,barY-full);
   dashboardX=x; dashboardY=y;
   int bx=x+MX,cy=y+TH+GP,w=CW;
   RectC(P+"TITLEBAR",x,y,PW,TH,TH_TITLEBAR,0);
   CompactHeader("EA",x,y,PW);
   DrawSettingsGear(x,y+SC(21));
   LblCC(P+"TITLE",x+SC(21),y+SC(21),PW-SC(21),SC(20),"RISK MANAGER",TH_WHITE,7,true);
   BtnC(P+"BTN_MIN",x+PW-SC(21),y,SC(21),SC(21),g_minimized?"+":"-",TH_TAB,0,8);
   CompactBar();
   ObjectSetString(0,P+"TITLE",OBJPROP_TOOLTIP,"Risk Manager v132");
   if(!g_minimized){
      RectC(P+"BG",x,y+TH,PW,ComputeBodyH(),TH_PANEL_BG,0);
      bool trading=g_dashboardMode==DASH_TRADING;
      BtnC(P+"BTN_DASH_TRADING",bx,y+SC(42),w/2,SC(25),"Trading",trading?TH_TAB_ACTIVE:TH_TAB,0,7);
      BtnC(P+"BTN_DASH_UTILITY",bx+w/2,y+SC(42),w-w/2,SC(25),"Utility",trading?TH_TAB:TH_TAB_ACTIVE,0,7);
      if(trading){
         BtnC(P+"BTN_RISKTOGGLE",bx,cy,w,ACT_H,"Risk",TH_BTN,0,8); cy+=ACT_H+GP;
         BtnC(P+"BTN_RR",bx,cy,w,ACT_H,RRLabelText(),TH_BTN,0,8); cy+=ACT_H+GP;
         CompactOrder(true,bx,cy,w); cy+=MP_H+GP;
         CompactOrder(false,bx,cy,w); cy+=MP_H+GP;
         if(showManage){
            LblCC(P+"MANAGE",bx,cy,w,SC(18),"MANAGE",TH_NEUTRAL,7,true);cy+=SC(18);
            string keys[5]={"BE","HALF","FULL","TRAIL","SCALEIN"};
            string texts[5]={"Break Even","Half Close","Bulk Close","Auto Trail","Scale-in"};
            for(int i=0;i<5;i++){
               BtnC(P+"BTN_"+keys[i],bx,cy,w,ACT_H,texts[i],TH_BTN,0,8);
               cy+=ACT_H+GP;
            }
            int menuW=MathMin(SC(220),MathMax(1,MathMax(x,dashboardW-x-PW)-GP));
            g_halfCloseMenuAnchorW=g_closeMenuAnchorW=menuW;
            g_halfCloseMenuAnchorX=g_closeMenuAnchorX=(x>=menuW+GP?x-menuW-GP:x+PW+GP);
            g_halfCloseMenuAnchorY=g_closeMenuAnchorY=cy-3*(ACT_H+GP);
            UpdateTrailButton();
         }
         UpdateHalfRiskButton(); UpdateRRButton(); UpdateModeButtons();
      } else {
         string ids[8]={"BEREF","HISTORY","MARKERS","HIDEOBJ","EXPORTCSV","HTML","TAGTRADES","OPENREPORT"};
         string captions[8]={"BE Ref Line","History","Markers","Hide Objects","Export CSV","HTML Dashboard","Tag Trades","Reports"};
         for(int k=0;k<8;k++){
            BtnC(P+"BTN_"+ids[k],bx,cy,w,ACT_H,captions[k],TH_BTN,0,8);
            cy+=ACT_H+GP;
         }
         UpdateBERefButton(); UpdateHistoryButton(); UpdateMarkersButton(); UpdateHideObjButton(); UpdateTagTradesButton();
      }
   }
   if(reportOpen){
      reportW=MathMin(SC(300),dashboardW);
      reportH=SC(68)+UtilityBodyHeight();
      reportX=SavedAxis("Report","X",x>reportW?x-reportW-GP:x+PW+GP,dashboardW-reportW);
      if(reportX<x+PW && reportX+reportW>x){
         if(x>=reportW+GP) reportX=x-reportW-GP;
         else if(x+PW+GP+reportW<=dashboardW) reportX=x+PW+GP;
      }
      reportY=SavedAxis("Report","Y",y,barY-reportH);
      CompactReport();
   }
   UpdateRiskDisplay(); UpdateFloatingDisplay(); UpdateCooldownDisplay();
   UpdatePLDisplay(); UpdateReportsDisplay(); UpdateSystemStatus(); UpdateUntaggedReminder(); RenderSettings(); ChartRedraw();
}
void CompactRebuild(){
   g_fullCloseMenuOpen=false; g_halfCloseMenuOpen=false;
   ObjectsDeleteAll(0,P); BuildPanel();
}
// Same symbol, magic and open market orders as the chart's tag buttons.
bool HasChartPosition(){
   for(int i=OrdersTotal()-1;i>=0;i--){
      if(OrderSelect(i,SELECT_BY_POS,MODE_TRADES) && DirectEligible()) return true;
   }
   return false;
}
void CompactPoll(){
   if(showManage!=(HasChartPosition())) CompactRebuild();
}
bool CompactEvent(int id,long lp,double dp,string sp){
   if(id==CHARTEVENT_CUSTOM+124 && sp=="RMH124_NEWS" && !IsTesting()){
      CompactNewsRefresh();
      return true;
   }


   if(id!=CHARTEVENT_OBJECT_CLICK) return false;
   if(reportOpen && (sp==P+"BTN_BE" || sp==P+"BTN_HALF" || sp==P+"BTN_FULL" || sp==P+"BTN_TAGTRADES" || sp==P+"BTN_SCALEIN")){
      reportOpen=false; CompactRebuild();
   }
   if(sp==P+"EA_RESET" || sp==P+"Report_RESET") ResetOrigin(sp==P+"EA_RESET"?"EA":"Report");
   else if(sp==P+"BTN_OPENREPORT" || sp==P+"REP_X") reportOpen=(sp!=P+"REP_X");
   else return false;
   CompactRebuild(); return true;
}
