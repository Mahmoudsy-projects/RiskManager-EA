// Research build based on Mahmoud Seyedi MT4 indicators.
input int                RSI1_Period      = 5;                 // RSI 1 period (fast, light)
input int                RSI2_Period      = 14;                // RSI 2 period (slow, dark)
input ENUM_APPLIED_PRICE RSI1_Price       = PRICE_CLOSE;       // RSI 1 applied price
input ENUM_APPLIED_PRICE RSI2_Price       = PRICE_CLOSE;       // RSI 2 applied price
const int                RSI1_Width       = 2;                 // RSI 1 line width
const int                RSI2_Width       = 3;                 // RSI 2 line width
input double             Level_Upper      = 70.0;              // Overbought level
input double             Level_Lower      = 30.0;              // Oversold level
input double             Level_Upper2     = 80.0;              // Extreme overbought level
input double             Level_Lower2     = 20.0;              // Extreme oversold level
const bool               AutoContrast     = true;              // Auto colors based on chart background
const color              RSI1_ManualColor = C'200,200,200';    // RSI 1 color (when AutoContrast = false)
const color              RSI2_ManualColor = C'70,70,70';       // RSI 2 color (when AutoContrast = false)
input bool               ShowShade        = true;              // Show shaded zone
input color              ShadeColor       = C'170,115,135';    // Shade color (dusty pink)
const int                ShadeWidth       = 4;                 // Shade bar width (increase when zoomed in)
input int   FastEMA      = 12;
input int   SlowEMA      = 26;
input int   SignalPeriod = 9;
input color MACDColor   = clrDodgerBlue; // used for both current (histogram) and reference (line) MACD
input color SignalColor = clrRed;        // used for both current and reference signal lines
input int   TenkanPeriod        = 9;
input int   KijunPeriod         = 26;
input int   SenkouSpanBPeriod   = 52;
input bool  ShowTenkan          = true;
input bool  ShowKijun           = true;
input bool  ShowCloud           = true;
input bool  ShowChikou          = false; // often not needed day-to-day - default off
input bool  ShowHtfTenkan       = true;
input bool  ShowHtfKijun        = true;
input ENUM_TIMEFRAMES HigherTimeframe = PERIOD_H1; // intended options: M30 / H1 / H4 / D1
const bool  StartVisible        = false; // Initial state when attached: on/off
const color Btn_Active_Color    = C'44,85,165';
const color Btn_Inactive_Color  = C'242,242,242';
#property strict
#property version "1.11"
#property indicator_separate_window
enum ENUM_ConnSource
{
   CONN_SRC_LAST_CLOSED = 0, // Last CLOSED candle (recommended when the reference TF is your decision criterion)
   CONN_SRC_LIVE         = 1  // Live/forming candle (previous default behavior)
};
#include <Canvas/Canvas.mqh>
ENUM_TIMEFRAMES MTFCP_PreviewTF=PERIOD_H1;
int MTFCP_CandleCount=3;
input int             MTFCP_GapPx         = 270;
input int             MTFCP_SlotWidthPx   = 52;
const double          MTFCP_BodyWidthRatio = 0.65;
input bool             MTFCP_ShowCountdown = true;
input bool             MTFCP_ShowLiveConnector = true;
input ENUM_ConnSource  MTFCP_ConnectorSource = CONN_SRC_LAST_CLOSED;
const color            MTFCP_BullColorInp     = clrNONE;
const color            MTFCP_BearColorInp     = clrNONE;
const color            MTFCP_LabelColorInp    = clrNONE;
input bool             MTFCP_DimHistorical = true;
const color            MTFCP_HistoricalColorInp = clrNONE;
input bool             MTFCP_AutoEnableChartShift = true;
const bool             MTFCP_EnsureContrast = true;
const int              MTFCP_ContrastMinDiff = 45;
const int              MTFCP_ContrastShift   = 90;
const bool             MTFCP_Debug         = false;
#define MTFCP_PFX "TH109_MTFCP_"
bool     mtfcpVisible = false;
datetime mtfcpLastSourceBarTime = 0;
int      mtfcpPrevConnHighSegCount = 0;
int      mtfcpPrevConnLowSegCount  = 0;
color Hub_ChartBg()   { return((color)ChartGetInteger(0, CHART_COLOR_BACKGROUND)); }
color Hub_ChartFg()   { return((color)ChartGetInteger(0, CHART_COLOR_FOREGROUND)); }
color Hub_ChartBull() { return((color)ChartGetInteger(0, CHART_COLOR_CANDLE_BULL)); }
color Hub_ChartBear() { return((color)ChartGetInteger(0, CHART_COLOR_CANDLE_BEAR)); }
bool LoadMTFCPVisible()
{
   string gvName = "MTFCandlePreview_Visible_" + Symbol();
   if(GlobalVariableCheck(gvName))
      return(GlobalVariableGet(gvName) != 0);
   return(false);
}

void SaveMTFCPVisible(bool visible)
{
   string gvName = "MTFCandlePreview_Visible_" + Symbol();
   GlobalVariableSet(gvName, visible ? 1.0 : 0.0);
}

color MTFCP_ContrastSafeColor(color c)
{
   if(!MTFCP_EnsureContrast) return(c);

   long bg = (long)Hub_ChartBg();   // v1.17 (FEAT-052): override-aware
   int bgR = (int)(bg & 0xFF), bgG = (int)((bg >> 8) & 0xFF), bgB = (int)((bg >> 16) & 0xFF);
   int cR  = (int)(c  & 0xFF), cG  = (int)((c  >> 8) & 0xFF), cB  = (int)((c  >> 16) & 0xFF);

   double bgLum = 0.299 * bgR + 0.587 * bgG + 0.114 * bgB;
   double cLum  = 0.299 * cR  + 0.587 * cG  + 0.114 * cB;
   if(MathAbs(bgLum - cLum) >= MTFCP_ContrastMinDiff) return(c);

   int shift = MTFCP_ContrastShift;
   int nR, nG, nB;
   if(bgLum < 128)
   {
      nR = (int)MathMin(255, cR + shift);
      nG = (int)MathMin(255, cG + shift);
      nB = (int)MathMin(255, cB + shift);
   }
   else
   {
      nR = (int)MathMax(0, cR - shift);
      nG = (int)MathMax(0, cG - shift);
      nB = (int)MathMax(0, cB - shift);
   }
   return((color)(nR | (nG << 8) | (nB << 16)));
}

color MTFCP_BullColor()
{
   color c = (MTFCP_BullColorInp != clrNONE) ? MTFCP_BullColorInp : Hub_ChartBull();   // v1.17 (FEAT-052): override-aware
   return(MTFCP_ContrastSafeColor(c));
}

color MTFCP_BearColor()
{
   color c = (MTFCP_BearColorInp != clrNONE) ? MTFCP_BearColorInp : Hub_ChartBear();   // v1.17 (FEAT-052): override-aware
   return(MTFCP_ContrastSafeColor(c));
}

color MTFCP_LabelColor()
{
   color c = (MTFCP_LabelColorInp != clrNONE) ? MTFCP_LabelColorInp : Hub_ChartFg();   // v1.17 (FEAT-052): override-aware
   return(MTFCP_ContrastSafeColor(c));
}

color MTFCP_HistoricalColor()
{
   color c = (MTFCP_HistoricalColorInp != clrNONE) ? MTFCP_HistoricalColorInp : clrDimGray;
   return(MTFCP_ContrastSafeColor(c));
}

double MTFCP_HighestVisibleHigh()
{
   double hh = iHigh(Symbol(), MTFCP_PreviewTF, 0);
   for(int s = 0; s < MTFCP_CandleCount; s++)
   {
      double h = iHigh(Symbol(), MTFCP_PreviewTF, s);
      if(h > hh) hh = h;
   }
   return(hh);
}

double MTFCP_LowestVisibleLow()
{
   double ll = iLow(Symbol(), MTFCP_PreviewTF, 0);
   for(int s = 0; s < MTFCP_CandleCount; s++)
   {
      double l = iLow(Symbol(), MTFCP_PreviewTF, s);
      if(l > 0 && (ll == 0 || l < ll)) ll = l;
   }
   return(ll);
}

string MTFCP_TFName(ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1:  return("M1");
      case PERIOD_M5:  return("M5");
      case PERIOD_M15: return("M15");
      case PERIOD_M30: return("M30");
      case PERIOD_H1:  return("H1");
      case PERIOD_H4:  return("H4");
      case PERIOD_D1:  return("D1");
      case PERIOD_W1:  return("W1");
      case PERIOD_MN1: return("MN1");
      default:         return(IntegerToString(tf));
   }
}

string MTFCP_FormatCountdown(int totalSeconds)
{
   int h = totalSeconds / 3600;
   int m = (totalSeconds % 3600) / 60;
   int s = totalSeconds % 60;
   if(h > 0) return(StringFormat("%d:%02d:%02d", h, m, s));
   return(StringFormat("%d:%02d", m, s));
}

int MTFCP_RealTimeToPixelX(datetime t)
{
   int x = 0, y = 0;
   ChartTimePriceToXY(0, 0, t, Bid, x, y);
   return(x);
}

int MTFCP_PriceToPixelY(double price)
{
   int x = 0, y = 0;
   ChartTimePriceToXY(0, 0, Time[0], price, x, y);
   return(y);
}

int MTFCP_OriginX()
{
   int chartSec = PeriodSeconds(Period());
   if(chartSec <= 0) chartSec = 60;
   datetime originTime = Time[0] + chartSec;
   return(MTFCP_RealTimeToPixelX(originTime));
}

void MTFCP_EnsureChartShift()
{
   if(!(bool)ChartGetInteger(0, CHART_SHIFT))
      ChartSetInteger(0, CHART_SHIFT, true);

   long chartWidthPx = ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   if(chartWidthPx <= 0) return;

   double neededPx = MTFCP_GapPx + (MTFCP_SlotWidthPx * MTFCP_CandleCount) + 20;
   double neededPct = (neededPx / (double)chartWidthPx) * 100.0;
   if(neededPct < 10.0) neededPct = 10.0;
   if(neededPct > 50.0) neededPct = 50.0;

   double currentPct = ChartGetDouble(0, CHART_SHIFT_SIZE);
   if(neededPct > currentPct)
      ChartSetDouble(0, CHART_SHIFT_SIZE, neededPct);
}

int candleSlot=52;
int MTFCP_AnchorX()
{
   int width=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   int origin=MTFCP_OriginX();
   int available=MathMax(width/3,width-MathMax(0,origin)-8);
   candleSlot=MathMax(2,MathMin(MTFCP_SlotWidthPx,available/MTFCP_CandleCount));
   return MathMax(0,MathMin(origin+MTFCP_GapPx,width-candleSlot*MTFCP_CandleCount-5));
}

void MTFCP_SetRectLabel(string name, int xDist, int yDist, int xSize, int ySize, color col)
{
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_BACK, false);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, name, OBJPROP_WIDTH, 1);
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, xDist);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, yDist);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, xSize);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, ySize);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, col);
   ObjectSetInteger(0, name, OBJPROP_COLOR, col);
}

CCanvas candleDash[2];
color dashInk[2];
void MTFCP_DrawDashedHBar(string key,int left,int width,int y,color ink,int &previous){
   int i=key=="ConnHigh"?0:1;
   string name=MTFCP_PFX+key;
   if(previous!=width || ObjectFind(0,name)<0){
      candleDash[i].Destroy();previous=0;
      if(!candleDash[i].CreateBitmapLabel(0,0,name,left,y,width,1,COLOR_FORMAT_ARGB_NORMALIZE))return;
      ObjectSetInteger(0,name,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,name,OBJPROP_HIDDEN,true);
      ObjectSetString(0,name,OBJPROP_TOOLTIP,"\n");
   }
   if(previous!=width || dashInk[i]!=ink){
      candleDash[i].Erase(0);
      for(int x=0;x<width;x+=7)candleDash[i].LineHorizontal(x,MathMin(width-1,x+3),0,ColorToARGB(ink,255));
      candleDash[i].Update(false);previous=width;dashInk[i]=ink;
   }
   ObjectSetInteger(0,name,OBJPROP_XDISTANCE,left);
   ObjectSetInteger(0,name,OBJPROP_YDISTANCE,y);
}

void MTFCP_DrawSlot(int i, int shift, int candleX)
{
   double o = iOpen(Symbol(), MTFCP_PreviewTF, shift);
   double h = iHigh(Symbol(), MTFCP_PreviewTF, shift);
   double l = iLow(Symbol(), MTFCP_PreviewTF, shift);
   double c = iClose(Symbol(), MTFCP_PreviewTF, shift);
   if(o == 0 || h == 0 || l == 0) return;

   bool bull = (c >= o);
   bool isLive = (i == MTFCP_CandleCount - 1);
   color col;
   if(!isLive && MTFCP_DimHistorical)
      col = MTFCP_HistoricalColor();
   else
      col = bull ? MTFCP_BullColor() : MTFCP_BearColor();

   int slotStartX = candleX + i * candleSlot;
   int centerX    = slotStartX + candleSlot / 2;

   int halfBodyPx = (int)(candleSlot * MTFCP_BodyWidthRatio / 2.0);
   if(halfBodyPx < 1) halfBodyPx = 1;
   int bodyLeftX  = centerX - halfBodyPx;
   int bodyWidthPx = halfBodyPx * 2;

   int halfWickPx = 1;
   int wickLeftX  = centerX - halfWickPx;
   int wickWidthPx = halfWickPx * 2;

   double bodyTop    = MathMax(o, c);
   double bodyBottom = MathMin(o, c);
   if(bodyTop == bodyBottom)
   {
      double tick = MarketInfo(Symbol(), MODE_POINT);
      bodyTop += tick;
   }

   int yBodyA = MTFCP_PriceToPixelY(bodyTop);
   int yBodyB = MTFCP_PriceToPixelY(bodyBottom);
   int yBodyTop    = MathMin(yBodyA, yBodyB);
   int bodyHeightPx = MathMax(yBodyA, yBodyB) - yBodyTop;
   if(bodyHeightPx < 1) bodyHeightPx = 1;

   int yWickA = MTFCP_PriceToPixelY(h);
   int yWickB = MTFCP_PriceToPixelY(l);
   int yWickTop    = MathMin(yWickA, yWickB);
   int wickHeightPx = MathMax(yWickA, yWickB) - yWickTop;
   if(wickHeightPx < 1) wickHeightPx = 1;

   string bodyName = MTFCP_PFX + "Body_" + IntegerToString(i);
   MTFCP_SetRectLabel(bodyName, bodyLeftX, yBodyTop, bodyWidthPx, bodyHeightPx, col);

   string wickName = MTFCP_PFX + "Wick_" + IntegerToString(i);
   MTFCP_SetRectLabel(wickName, wickLeftX, yWickTop, wickWidthPx, wickHeightPx, col);

   if(i == MTFCP_CandleCount - 1)
      MTFCP_DrawTFNameLabel(candleX);
}

void MTFCP_DrawLiveConnector(int candleX)
{
   int shift, i;
   if(MTFCP_ConnectorSource == CONN_SRC_LIVE)
   {
      shift = 0;
      i = MTFCP_CandleCount - 1;
   }
   else
   {
      shift = 1;
      i = MTFCP_CandleCount - 2;
   }

   double h = iHigh(Symbol(), MTFCP_PreviewTF, shift);
   double l = iLow(Symbol(), MTFCP_PreviewTF, shift);
   if(h == 0 || l == 0) return;

   int originX = MathMax(0,MathMin(candleX,MTFCP_OriginX()));
   int targetX = candleX + i * candleSlot + candleSlot / 2;

   int leftX  = MathMin(originX, targetX);
   int widthPx = MathAbs(targetX - originX);
   if(widthPx < 1) widthPx = 1;

   color col = MTFCP_LabelColor();

   int yH = MTFCP_PriceToPixelY(h);
   MTFCP_DrawDashedHBar("ConnHigh", leftX, widthPx, yH, col, mtfcpPrevConnHighSegCount);

   int yL = MTFCP_PriceToPixelY(l);
   MTFCP_DrawDashedHBar("ConnLow", leftX, widthPx, yL, col, mtfcpPrevConnLowSegCount);
}

void MTFCP_DrawTFNameLabel(int candleX)
{
   string name = MTFCP_PFX + "TFName";
   int midX = candleX + (candleSlot * MTFCP_CandleCount) / 2;
   double topPrice = MTFCP_HighestVisibleHigh() + (MarketInfo(Symbol(), MODE_POINT) * 200);
   int y = MTFCP_PriceToPixelY(topPrice);

   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 9);
      ObjectSetString(0, name, OBJPROP_FONT, "Arial Bold");
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, midX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_COLOR, MTFCP_LabelColor());
   ObjectSetString(0, name, OBJPROP_TEXT, MTFCP_TFName(MTFCP_PreviewTF));
}

struct IBox { int x,y,w,h; };
void MTFCP_UpdateCountdownLabel()
{
   int periodSecPreview = PeriodSeconds(MTFCP_PreviewTF);
   if(periodSecPreview <= 0) periodSecPreview = 60;
   datetime closeTime = iTime(Symbol(), MTFCP_PreviewTF, 0) + periodSecPreview;
   int remaining = (int)(closeTime - TimeCurrent());
   if(remaining < 0) remaining = 0;

   string txt = (TimeCurrent()<=0 || remaining>periodSecPreview)?"--:--":MTFCP_FormatCountdown(remaining);

   int candleX = MTFCP_AnchorX();
   int midX = candleX + (candleSlot * MTFCP_CandleCount) / 2;
   double bottomPrice = MTFCP_LowestVisibleLow() - (MarketInfo(Symbol(), MODE_POINT) * 200);
   int width=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   int height=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<72 || dpi>480)dpi=96;
   int unit=MathMax(2,MathMin(width/10,(int)MathRound(20*dpi/96.0)));
   bool clockVisible=MTFCP_ShowCountdown || mtfcpLastSourceBarTime<=0;
   IBox bar;
   int right=width,limit=height;
   if(ReadBox("RM9_COMPACT",bar)){
      right=MathMin(right,bar.x+bar.w);
      limit=MathMin(limit,bar.y);
   }
   int gap=MathMax(2,unit/5);
   unit=MathMin(unit,MathMin((right-gap)/10,(limit-gap-1)/(candleMore?2:1)));
   if(unit<2){ObjectsDeleteAll(0,MTFCP_PFX+"Ctl");stripState=-1;return;}
   int stripTop=limit-gap-unit;
   CandleStrip(right-gap-10*unit,stripTop,unit);
   int ceiling=stripTop-(candleMore?unit+1:0);
   int y=mtfcpLastSourceBarTime>0?MTFCP_PriceToPixelY(bottomPrice):ceiling-unit-gap;
   y=MathMax(0,MathMin(ceiling-unit-gap,y));
   if(!clockVisible)return;
   if(mtfcpLastSourceBarTime<=0)txt="Loading "+MTFCP_TFName(MTFCP_PreviewTF);
   midX=MathMax(0,MathMin(width-5*unit,midX-2*unit));

   string name = MTFCP_PFX + "Countdown";
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, 8);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   }
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, midX);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_COLOR, MTFCP_LabelColor());
   ObjectSetString(0, name, OBJPROP_TEXT, txt);
}

void MTFCP_DrawAll()
{
   int candleX = MTFCP_AnchorX();
   for(int i = 0; i < MTFCP_CandleCount; i++)
   {
      int shift = MTFCP_CandleCount - 1 - i;
      MTFCP_DrawSlot(i, shift, candleX);
   }
   if(MTFCP_ShowLiveConnector)
      MTFCP_DrawLiveConnector(candleX);
}

void MTFCP_UpdateLiveCandle()
{
   int candleX = MTFCP_AnchorX();
   int i = MTFCP_CandleCount - 1;
   MTFCP_DrawSlot(i, 0, candleX);
   if(MTFCP_ShowLiveConnector)
      MTFCP_DrawLiveConnector(candleX);
}

void MTFCP_PrintDebugInfo()
{
   int candleX = MTFCP_AnchorX();
   string txt = "";
   txt += "=== MTF Candle Preview DEBUG ===\n";
   txt += "OriginX = " + IntegerToString(MTFCP_OriginX()) + "   GapPx = " + IntegerToString(MTFCP_GapPx) + "   AnchorX = " + IntegerToString(candleX) + "\n";
   for(int i = 0; i < MTFCP_CandleCount; i++)
   {
      int shift = MTFCP_CandleCount - 1 - i;
      double o = iOpen(Symbol(), MTFCP_PreviewTF, shift);
      double h = iHigh(Symbol(), MTFCP_PreviewTF, shift);
      double l = iLow(Symbol(), MTFCP_PreviewTF, shift);
      double c = iClose(Symbol(), MTFCP_PreviewTF, shift);
      txt += "i=" + IntegerToString(i) + " shift=" + IntegerToString(shift)
           + " O=" + DoubleToString(o, Digits) + " H=" + DoubleToString(h, Digits)
           + " L=" + DoubleToString(l, Digits) + " C=" + DoubleToString(c, Digits) + "\n";
   }
   Comment(txt);
}
bool candleDirty=true,candleMore=false;
uint candleAt=0,clockAt=0;
int stripX=-1,stripY=-1,stripUnit=0,stripState=-1;
ENUM_TIMEFRAMES choices[9]={PERIOD_M15,PERIOD_M30,PERIOD_H1,PERIOD_H4,PERIOD_M1,PERIOD_M5,PERIOD_D1,PERIOD_W1,PERIOD_MN1};
string CandleKey(){return "TH109_"+Symbol()+"_candles";}
void LoadCandles(){
   string key=CandleKey();
   if(!GlobalVariableCheck(key))return;
   int saved=(int)GlobalVariableGet(key);
   int ix=saved/100;
   if(ix>=0 && ix<9 && saved%100>=2 && saved%100<=12){
      MTFCP_PreviewTF=choices[ix];MTFCP_CandleCount=saved%100;
   }
}
void DropCandles(){
   for(int i=0;i<2;i++)candleDash[i].Destroy();
   mtfcpPrevConnHighSegCount=0;mtfcpPrevConnLowSegCount=0;
   ObjectsDeleteAll(0,MTFCP_PFX);
   stripState=-1;
}
void StripButton(string id,string text,int x,int y,int w,int h,bool selected){
   string n=MTFCP_PFX+"Ctl"+id;
   if(ObjectFind(0,n)<0){
      ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
      ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
      ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,n,OBJPROP_ZORDER,1000002);
      ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   }
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,w-1);
   ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,selected?Btn_Active_Color:Btn_Inactive_Color);
   ObjectSetInteger(0,n,OBJPROP_COLOR,selected?clrWhite:clrBlack);
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,clrSilver);
   ObjectSetString(0,n,OBJPROP_TEXT,text);
   for(int pt=8;pt>=1;pt--){
      uint tw=0,th=0;
      if(!TextSetFont("Arial Bold",-10*pt)||!TextGetSize(text,tw,th)||((int)tw<=w-3&&(int)th<=h-2)){
         ObjectSetInteger(0,n,OBJPROP_FONTSIZE,pt);break;
      }
   }
}
void CandleStrip(int x,int y,int u){
   int state=(int)MTFCP_PreviewTF*100+MTFCP_CandleCount+(candleMore?10000000:0);
   if(stripX==x && stripY==y && stripUnit==u && stripState==state && ObjectFind(0,MTFCP_PFX+"CtlPlus")>=0)return;
   stripX=x;stripY=y;stripUnit=u;stripState=state;
   for(int i=0;i<4;i++)StripButton((string)i,MTFCP_TFName(choices[i]),x+i*3*u/2,y,(i+1)*3*u/2-i*3*u/2,u,MTFCP_PreviewTF==choices[i]);
   StripButton("More","...",x+6*u,y,u,u,candleMore || MTFCP_PreviewTF<15 || MTFCP_PreviewTF>240);
   StripButton("Minus","-",x+7*u,y,u,u,false);
   StripButton("Count",(string)MTFCP_CandleCount,x+8*u,y,u,u,false);
   StripButton("Plus","+",x+9*u,y,u,u,false);
   for(int j=4;j<9;j++){
      if(candleMore)StripButton((string)j,MTFCP_TFName(choices[j]),x+(j-4)*2*u,y-u-1,2*u,u,choices[j]==MTFCP_PreviewTF);
      else ObjectDelete(0,MTFCP_PFX+"Ctl"+(string)j);
   }
}
void RefreshCandles(){
   if(!mtfcpVisible || Bars<1)return;
   candleAt=GetTickCount();candleDirty=false;
   mtfcpLastSourceBarTime=iTime(Symbol(),MTFCP_PreviewTF,0);
   if(mtfcpLastSourceBarTime>0)MTFCP_DrawAll();
   MTFCP_UpdateCountdownLabel();clockAt=candleAt;
}
void CandleClick(string n){
   ObjectSetInteger(0,n,OBJPROP_STATE,false);
   string id=StringSubstr(n,StringLen(MTFCP_PFX+"Ctl"));
   if(id=="More"){candleMore=!candleMore;MTFCP_UpdateCountdownLabel();ChartRedraw();return;}
   if(id=="Count")return;
   if(id=="Plus" || id=="Minus"){
      int next=MathMax(2,MathMin(12,MTFCP_CandleCount+(id=="Plus"?1:-1)));
      if(next==MTFCP_CandleCount)return;
      MTFCP_CandleCount=next;
   }else{
      int k=(int)StringToInteger(id);
      if(k<0 || k>8)return;
      MTFCP_PreviewTF=choices[k];
   }
   for(int i=0;i<9;i++)if(choices[i]==MTFCP_PreviewTF)GlobalVariableSet(CandleKey(),i*100+MTFCP_CandleCount);
   candleMore=false;
   DropCandles();
   if(MTFCP_AutoEnableChartShift)MTFCP_EnsureChartShift();
   RefreshCandles();ChartRedraw();
}

#property indicator_buffers 8

enum View { Closed=0, DualRSI=1, MTF_MACD=2, Both=3 };
const bool ShowMACD_MTF=true;
const View StartView=Closed;
const int OpenHeight=130;
#define PREFIX "DrawPanel_Btn_Tech10_"
#define LAYER "Tech10_Ichimoku"
View techView;
int savedHeight,filled=0;
bool ichiVisible,dirty=true;
bool techExpanded=false;
uint techTouch=0;
CCanvas layer;
int cw=0,ch=0;
double ShadeHi[],ShadeLo[],BufRSI2[],BufRSI1[];
color g_lastBg=clrNONE,gGrayBase,gCloudColor;
ENUM_TIMEFRAMES gRefTF;

string Key(string suffix){return "TechLab10_"+(string)ChartID()+"_"+suffix;}
int cacheX=-1,cacheY=-1,cacheW=0,cacheMode=-1;
bool independent=false,tracking=false,moved=false,down=false,scrollWas=false,blockClick=false;
int freeX=-1,freeY=-1,anchorX,anchorY,pressX,pressY,headSize,screenW,screenH,panelH,threshold;
uint lastMotion,paintAt,endedAt;
// Panel controls live inside the oscillator pane, outside the EA and Hub.
string OSC="DrawPanel_Btn_Osc104_";
string PLOT="TH104_Plot";
CCanvas splitCanvas;
int plotW=0,plotH=0;
bool redrawSplit=true,mtf=true,resizing=false,sizeDown=false,oldScroll=false;
int startY,startHeight,handleX,handleW,handleH;
uint sizeAt=0,resizePaint=0,lastTap=0;
color fastInk,slowInk;
double mac[],sig[];
bool HasRSI(){return techView==DualRSI || techView==Both;}
bool HasMAC(){return techView==MTF_MACD || techView==Both;}
// A second instance in ReferenceWindowOnly mode owns only its own subwindow.
input bool ReferenceWindowOnly=false;
input ENUM_TIMEFRAMES MACDReference=PERIOD_CURRENT; // Current = automatic higher timeframe
input int ReferenceBars=100;
input int ReferenceHeightPercent=50;
const bool ShowDivergence=true;
input int PivotBars=2; // closed neighbours on either side of a histogram swing
bool showDiv;
int bearMarks=0,bullMarks=0;
uint lastDataTry=0;
bool refWaiting=false;
double htMain[],htSignal[];
int refOffset=0;
int histX(int x0,double dx,int first,int i){return (int)MathRound(x0+dx*(first-i));}
bool Swing(double &v[],int j,int side){
   if(j<=PivotBars || j+PivotBars>=ArraySize(v))return false;
   for(int k=1;k<=PivotBars;k++)
      if(side*v[j]<=side*v[j-k] || side*v[j]<side*v[j+k])return false;
   return true;
}
bool Diverges(int side,double oldPrice,double price,double oldPeak,double peak){
   return side*(price-oldPrice)>0 && side*(peak-oldPeak)<0;
}
void PlotMACD(double &v[],double &s[],int tf,int first,int last,int x0,double dx,
              int y,int endY,bool reference,uint ink){
   int base=reference?refOffset:0;
   // A dedicated lane keeps confirmed markers clear of both curves.
   int radius=MathMax(2,MathMin(5,handleH/6));
   int dotY=endY-radius-2;
   int zero=(y+endY-(endY-y>24?2*radius+5:0))/2;
   double peak=0;
   for(int i=first;i>=last;i--)peak=MathMax(peak,MathMax(MathAbs(v[i]),MathAbs(s[i])));
   double scale=MathMax(1,zero-y-5)/MathMax(1e-12,peak);
   splitCanvas.LineHorizontal(0,plotW-1,zero,ColorToARGB(gGrayBase,125));
   int px=0,py=0,high=-1,low=-1;
   int half=MathMin(3,(int)(dx/4));
   for(int i=first;i>=last;i--){
      int x=histX(x0,dx,first,i),bar=zero-(int)MathRound(v[i]*scale),line=zero-(int)MathRound(s[i]*scale);
      for(int b=-half;b<=half;b++)splitCanvas.Line(x+b,zero,x+b,bar,ColorToARGB(MACDColor));
      if(i<first)splitCanvas.Line(px,py,x,line,ColorToARGB(SignalColor));
      px=x;py=line;
      // Never confirm with bar 0 or with bars beyond a historical viewport.
      if(!showDiv || i+PivotBars>first || i-PivotBars<=last)continue;
      int side=Swing(v,i,1)?1:(Swing(v,i,-1)?-1:0);
      if(side==0)continue;
      int older=side==1?high:low;
      if(side==1)high=i;else low=i;
      if(older<0)continue;
      double p0=side==1?iHigh(NULL,tf,base+older):iLow(NULL,tf,base+older);
      double p1=side==1?iHigh(NULL,tf,base+i):iLow(NULL,tf,base+i);
      if(p0==0||p1==0||!Diverges(side,p0,p1,v[older],v[i]))continue;
      uint paint=ColorToARGB(side==1?clrOrangeRed:clrMediumSeaGreen);
      splitCanvas.FillCircle(x,dotY,radius,paint);
      if(side==1)bearMarks++;else bullMarks++;
   }
   string title=TimeframeLabel((ENUM_TIMEFRAMES)tf)+"   MACD";
   if(reference)title+="   |   "+(string)(first-last+1)+" bars   |   "+TimeToString(iTime(NULL,tf,base+first),TIME_DATE|TIME_MINUTES)+"  -  "+TimeToString(iTime(NULL,tf,base+last),TIME_DATE|TIME_MINUTES);
   splitCanvas.TextOut(5,y-16,title,ink);
}
bool ReferenceSeries(int offset,int count){
   int n=count;refOffset=offset;
   if(ArrayResize(htMain,n)!=n || ArrayResize(htSignal,n)!=n)return false;
   ResetLastError();
   for(int i=0;i<n;i++){
      htMain[i]=iMACD(NULL,gRefTF,FastEMA,SlowEMA,SignalPeriod,PRICE_CLOSE,MODE_MAIN,offset+i);
      htSignal[i]=iMACD(NULL,gRefTF,FastEMA,SlowEMA,SignalPeriod,PRICE_CLOSE,MODE_SIGNAL,offset+i);
   }
   return GetLastError()==0;
}
void DrawReference(int y,int endY,uint ink,int right,int rightX){
   int tf=(int)gRefTF;
   int available=iBars(NULL,gRefTF);
   int offset=right==0?0:iBarShift(NULL,gRefTF,Time[right],false)+1;
   int n=MathMin(ReferenceBars,MathMin(MathMax(0,rightX-6)/3+1,available-offset-SlowEMA-SignalPeriod));
   refWaiting=true;
   if(tf<=Period()){
      splitCanvas.TextOut(5,y,"Choose a higher MACD timeframe",ink);refWaiting=false;return;
   }
   if(n<3 || (right>0 && offset<=0) || !ReferenceSeries(offset,n)){
      splitCanvas.TextOut(5,y,TimeframeLabel(gRefTF)+"  |  Waiting for history",ink);return;
   }
   refWaiting=false;
   PlotMACD(htMain,htSignal,tf,n-1,0,6,(rightX-6.0)/(n-1),y+17,endY,true,ink);
}

string HeightKey(){return Key(ReferenceWindowOnly?"Ref106":"height"+(string)(int)techView+(HasMAC()&&mtf?"dual106":""));}
int DefaultH(){return OpenHeight*((techView==Both?2:1)+(HasMAC()&&mtf&&!ReferenceWindowOnly?1:0));}
int ClampH(int desired){
 int pane=ChartWindowFind();
 int total=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
 if(pane>0)total+=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,pane);
 int minH=HasMAC()?((techView==Both?2:1)+(mtf&&!ReferenceWindowOnly?1:0))*75:55;
 int maxH=total>0?MathMax(30,total-90):2000;
 return MathMin(maxH,MathMax(minH,desired));
}
void ResizeTo(int h,bool save){
 if(techView==Closed)return;
 savedHeight=ClampH(h);
 IndicatorSetInteger(INDICATOR_HEIGHT,savedHeight);
 if(save)GlobalVariableSet(HeightKey(),savedHeight);
 dirty=true;redrawSplit=true;ChartRedraw();
}
void StopSize(bool save){
 if(!resizing)return;
 resizing=false;ChartSetInteger(0,CHART_MOUSE_SCROLL,oldScroll);
 if(save)GlobalVariableSet(HeightKey(),savedHeight);
 else ResizeTo(startHeight,false);
}
bool SizeEvent(int id,long lp,double dp,string sp){
 if(id==CHARTEVENT_KEYDOWN && lp==27 && resizing){StopSize(false);return true;}
 if(id!=CHARTEVENT_MOUSE_MOVE || techView==Closed)return false;
 bool held=((int)StringToInteger(sp)&1)!=0;
 bool begin=held&&!sizeDown;sizeDown=held;
 int y=(int)dp;
 if(begin && !tracking && lp>=handleX && lp<handleX+handleW){
    int pane=ChartWindowFind();
    if(pane<1)return false;
    int top=(int)ChartGetInteger(0,CHART_WINDOW_YDISTANCE,pane);
    if(y<top+2 || y>top+2+handleH)return false;
    startHeight=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,pane);
    startY=y;resizing=true;oldScroll=(bool)ChartGetInteger(0,CHART_MOUSE_SCROLL);
    ChartSetInteger(0,CHART_MOUSE_SCROLL,false);
 }
 if(!resizing)return false;
 sizeAt=GetTickCount();techTouch=sizeAt;
 if((!held || sizeAt-resizePaint>=24) && (y!=startY || savedHeight!=startHeight)){
    resizePaint=sizeAt;ResizeTo(startHeight+startY-y,false);
 }
 if(!held){
    StopSize(true);
    if(MathAbs(y-startY)<3){
       if(lastTap!=0 && sizeAt-lastTap<400){GlobalVariableDel(HeightKey());ResizeTo(DefaultH(),false);lastTap=0;}
       else lastTap=sizeAt;
    }else lastTap=0;
 }
 return true;
}
void PaneButton(int pane,string id,string title,int x,int w,bool active=false){
 string n=OSC+id;
 if(ObjectFind(0,n)<0)ObjectCreate(0,n,OBJ_BUTTON,pane,0,0);
 ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);ObjectSetInteger(0,n,OBJPROP_YDISTANCE,2);
 ObjectSetInteger(0,n,OBJPROP_XSIZE,w);ObjectSetInteger(0,n,OBJPROP_YSIZE,handleH);
 ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
 ObjectSetInteger(0,n,OBJPROP_ZORDER,1000100);
 ObjectSetInteger(0,n,OBJPROP_BGCOLOR,active?Btn_Active_Color:Btn_Inactive_Color);
 ObjectSetInteger(0,n,OBJPROP_COLOR,active?clrWhite:clrBlack);
 ObjectSetInteger(0,n,OBJPROP_FONTSIZE,7);ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
 ObjectSetString(0,n,OBJPROP_TEXT,title);
}
void PaneControls(){
 static int oldW=-1,oldState=-1,oldPane=-1,oldDpi=-1;
 int pane=ChartWindowFind();
 if(pane<1)return;
 int w=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
 int state=(int)techView+(mtf?4:0)+(showDiv?8:0);
 int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);if(dpi<72 || dpi>768)dpi=96;
 if(w==oldW && pane==oldPane && state==oldState && dpi==oldDpi &&
    (techView==Closed || ObjectFind(0,OSC+"Grip")==pane))return;
 oldW=w;oldState=state;oldPane=pane;oldDpi=dpi;
 ObjectsDeleteAll(0,OSC);
 if(techView==Closed){handleW=0;return;}
 handleH=MathMax(14,(int)MathRound(18*dpi/96.0));
 int side=MathMin(handleH+2,w/8);
 int mw=HasMAC()&&!ReferenceWindowOnly?MathMin(5*handleH,w/3):0;
 int dw=HasMAC()?MathMin(3*handleH,w/6):0;
 handleW=MathMin(3*handleH,w/4);
 handleX=MathMax(0,w-handleW-2*side-mw-dw-6);
 PaneButton(pane,"Grip","= =",handleX,handleW);
 ObjectSetString(0,OSC+"Grip",OBJPROP_TOOLTIP,"Drag to resize | Double-click to reset");
 int x=handleX+handleW;
 PaneButton(pane,"Minus","-",x,side);
 PaneButton(pane,"Plus","+",x+side,side);
 if(dw>0){PaneButton(pane,"DIV","DIV",x+2*side,dw,showDiv);ObjectSetString(0,OSC+"DIV",OBJPROP_TOOLTIP,"Regular divergence | green: bullish | orange: bearish | closed bars");}
 if(mw>0)PaneButton(pane,"MTF",mtf?"MTF "+TimeframeLabel(gRefTF):"MTF OFF",x+2*side+dw,mw,mtf);
}
void SplitLine(int x0,int y0,int x1,int y1,color ink,int thick){
 for(int j=0;j<MathMin(5,thick);j++)splitCanvas.Line(x0,y0+j,x1,y1+j,ColorToARGB(ink));
}
void DrawSplit(){
 int pane=ChartWindowFind();if(pane<1 || filled<3)return;
 int w=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
 int h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,pane);
 int first=MathMin(filled-1,WindowFirstVisibleBar());
 int last=MathMax(0,first-WindowBarsPerChart()-2);
 if(first<=last || h<45 || w<20)return;
 int x0,x1,tmp;
 if(!ChartTimePriceToXY(0,0,Time[first],Close[first],x0,tmp) ||
    !ChartTimePriceToXY(0,0,Time[last],Close[last],x1,tmp)||x1<=x0)return;
 if(w!=plotW || h!=plotH || ObjectFind(0,PLOT)!=pane){
    splitCanvas.Destroy();
    if(!splitCanvas.CreateBitmapLabel(0,pane,PLOT,0,0,w,h,COLOR_FORMAT_ARGB_NORMALIZE))return;
    ObjectSetInteger(0,PLOT,OBJPROP_SELECTABLE,false);
    ObjectSetInteger(0,PLOT,OBJPROP_BACK,true);
    ObjectSetInteger(0,PLOT,OBJPROP_HIDDEN,true);
    ObjectSetString(0,PLOT,OBJPROP_TOOLTIP,"\n");
    plotW=w;plotH=h;
 }
 redrawSplit=false;
 splitCanvas.Erase(0);
 ComputeGrayShades();
 bearMarks=0;bullMarks=0;
 uint ink=ColorToARGB(gGrayBase);
 splitCanvas.FontSet("Arial",-75);
 int top=handleH+5;
 int right=MathMax(0,first-(int)MathFloor((w-1-x0)/((double)(x1-x0)/(first-last))));
 // Keep the reference lookback independent, but share the last visible bar's X.
 int rightX=histX(x0,(double)(x1-x0)/(first-last),first,right);
 if(ReferenceWindowOnly){
    DrawReference(top,h-2,ink,right,rightX);splitCanvas.Update();return;
 }
 double step=(double)(x1-x0)/(first-last);
 if(HasRSI()){
    int mid=top+(h-top)/(mtf?3:2);
    splitCanvas.LineHorizontal(0,w-1,mid,ink);
    double levels[4];levels[0]=Level_Lower2;levels[1]=Level_Lower;levels[2]=Level_Upper;levels[3]=Level_Upper2;
    for(int j=0;j<4;j++){
       int yy=mid-4-(int)MathRound(levels[j]*(mid-4-top)/100.0);
       for(int xx=0;xx<w;xx+=5)splitCanvas.PixelSet(xx,yy,ColorToARGB(fastInk,100));
    }
    int px=0,p1=0,p2=0;
    for(int i=first;i>=last;i--){
       int x=histX(x0,step,first,i);
       int y1=mid-4-(int)MathRound(BufRSI1[i]*(mid-4-top)/100.0);
       int y2=mid-4-(int)MathRound(BufRSI2[i]*(mid-4-top)/100.0);
       if(ShowShade && ShadeHi[i]!=EMPTY_VALUE)for(int s=0;s<MathMin(5,ShadeWidth);s++)splitCanvas.Line(x+s,y1,x+s,y2,ColorToARGB(ShadeColor));
       if(i<first){SplitLine(px,p1,x,y1,fastInk,RSI1_Width);SplitLine(px,p2,x,y2,slowInk,RSI2_Width);}
       px=x;p1=y1;p2=y2;
    }
    top=mid+2;
 }
 int cut=mtf?h-(h-top)*ReferenceHeightPercent/100:h;
 PlotMACD(mac,sig,Period(),first,right,x0,step,top+17,cut-2,false,ink);
 if(mtf){
    splitCanvas.LineHorizontal(0,w-1,cut,ink);
    DrawReference(cut+2,h-2,ink,right,rightX);
 }
 splitCanvas.Update();
}
void ClearBuffers(){
 ArrayInitialize(ShadeHi,EMPTY_VALUE); ArrayInitialize(ShadeLo,EMPTY_VALUE);
 ArrayInitialize(BufRSI2,EMPTY_VALUE); ArrayInitialize(BufRSI1,EMPTY_VALUE);
 ArrayInitialize(mac,EMPTY_VALUE);ArrayInitialize(sig,EMPTY_VALUE);
 filled=0;
}
void Configure(){
 if(!HasMAC() && plotW>0){splitCanvas.Destroy();plotW=0;plotH=0;}
 savedHeight=GlobalVariableCheck(HeightKey())?(int)GlobalVariableGet(HeightKey()):DefaultH();
 ClearBuffers();
 IndicatorSetInteger(INDICATOR_HEIGHT,techView==Closed?8:ClampH(savedHeight));
 IndicatorSetInteger(INDICATOR_LEVELS,techView==DualRSI?4:0);
 string names[4]={"MACD","Signal","Reference","Ref signal"};
 for(int k=0;k<8;k++){
    SetIndexEmptyValue(k,EMPTY_VALUE); SetIndexDrawBegin(k,0);
    SetIndexLabel(k,NULL); SetIndexStyle(k,DRAW_NONE);
    if(k>=4 && k<6 && HasMAC() && !ReferenceWindowOnly)SetIndexLabel(k,names[k-4]);
 }
 if(HasRSI()){
    SetIndexLabel(2,"RSI "+(string)RSI2_Period); SetIndexLabel(3,"RSI "+(string)RSI1_Period);
    SetIndexDrawBegin(2,RSI2_Period);SetIndexDrawBegin(3,RSI1_Period);
    if(techView==DualRSI){SetLevelValue(0,Level_Lower2);SetLevelValue(1,Level_Lower);
    SetLevelValue(2,Level_Upper);SetLevelValue(3,Level_Upper2);}
    IndicatorDigits(techView==Both?Digits+1:2);ApplyStyle();
 }else if(techView==MTF_MACD){
    IndicatorDigits(Digits+1);

 }
 IndicatorShortName(ReferenceWindowOnly?"HTF "+TimeframeLabel(gRefTF):techView==Closed?" ":techView==DualRSI?"Dual RSI":techView==Both?"RSI / MACD":"MACD");
}
void Refill(int count,int previous){
 if(count<1 || techView==Closed)return;
 if(previous>count || previous<=0){ClearBuffers();previous=0;}
 if(HasRSI() && CalcRSI(count,previous)==0)return;
 if(HasMAC()&&!ReferenceWindowOnly)CalcMACD(count,previous);
 filled=count;redrawSplit=true;
}
void FloatInit(){
   if(GlobalVariableCheck(Key("freeX")) && GlobalVariableCheck(Key("freeY"))){
      freeX=(int)GlobalVariableGet(Key("freeX"));
      freeY=(int)GlobalVariableGet(Key("freeY"));
   }
   ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,true);
}
void EndFloat(bool save){
   if(!tracking)return;
   tracking=false;
   ChartSetInteger(0,CHART_MOUSE_SCROLL,scrollWas);
   if(save && moved){
      GlobalVariableSet(Key("freeX"),freeX);
      GlobalVariableSet(Key("freeY"),freeY);
   }else{freeX=anchorX;freeY=anchorY;}
   blockClick=moved || !save;endedAt=GetTickCount();techTouch=endedAt;
}
bool FloatEvent(int id,long lp,double dp,string flags){
   uint now=GetTickCount();
   if(id==CHARTEVENT_KEYDOWN && lp==27 && tracking){EndFloat(false);Layout();return true;}
   bool click=id==CHARTEVENT_OBJECT_CLICK || id==CHARTEVENT_CLICK;
   if(click && !tracking)return blockClick && now-endedAt<250;
   if(id!=CHARTEVENT_MOUSE_MOVE && !(click && tracking))return false;
   int x=(int)lp,y=(int)dp;
   bool pressed=!click && (((int)StringToInteger(flags)&1)!=0);
   bool start=pressed && !down;down=pressed;
   if(start && !tracking){
      blockClick=false;
      if(!independent || x<cacheX || x>=cacheX+cacheW || y<cacheY || y>=cacheY+headSize ||
         ObjectFind(0,PREFIX+"3")!=0)return false;
      anchorX=freeX;anchorY=freeY;pressX=x-cacheX;pressY=y-cacheY;
      scrollWas=(bool)ChartGetInteger(0,CHART_MOUSE_SCROLL);
      ChartSetInteger(0,CHART_MOUSE_SCROLL,false);
      tracking=true;moved=false;
   }
   if(!tracking)return false;
   techTouch=now;lastMotion=now;
   int nx=MathMax(0,MathMin(screenW-cacheW,x-pressX));
   int ny=MathMax(0,MathMin(screenH-panelH,y-pressY));
   if(!moved && MathAbs(nx-cacheX)+MathAbs(ny-cacheY)>=threshold)moved=true;
   if(moved){
      freeX=nx;freeY=ny;
      if(!pressed || now-paintAt>=16){
         paintAt=now;
         for(int k=techExpanded?0:3;k<(techExpanded?5:4);k++){
            string n=PREFIX+(string)k;
            ObjectSetInteger(0,n,OBJPROP_XDISTANCE,nx+(k==2?cacheW/2:0));
            ObjectSetInteger(0,n,OBJPROP_YDISTANCE,ny+(k==3?0:headSize+1+(k==0?0:k==4?1:2)*(headSize+1)));
         }
         cacheX=nx;cacheY=ny;ChartRedraw();
      }
   }
   if(!pressed){
      EndFloat(true);Layout();
      if(!moved){
         blockClick=true;techExpanded=!techExpanded;
         ObjectSetInteger(0,PREFIX+"3",OBJPROP_STATE,false);
         Layout();ChartRedraw();
      }
   }
   return true;
}
int OnInit(){
 if(PivotBars<1||PivotBars>20||ReferenceBars<10||ReferenceBars>1500||ReferenceHeightPercent<30||ReferenceHeightPercent>70||OpenHeight<30 || TenkanPeriod<1 || KijunPeriod<1 || SenkouSpanBPeriod<1 ||
    RSI1_Period<2 || RSI2_Period<2 || FastEMA<1 || SlowEMA<=FastEMA || SignalPeriod<1)return INIT_PARAMETERS_INCORRECT;
 SetIndexBuffer(0,ShadeHi);SetIndexBuffer(1,ShadeLo);SetIndexBuffer(2,BufRSI2);SetIndexBuffer(3,BufRSI1);
 ArraySetAsSeries(ShadeHi,true);ArraySetAsSeries(ShadeLo,true);ArraySetAsSeries(BufRSI2,true);ArraySetAsSeries(BufRSI1,true);
 SetIndexBuffer(4,mac);ArraySetAsSeries(mac,true);
 SetIndexBuffer(5,sig);ArraySetAsSeries(sig,true);
 showDiv=ShowDivergence;
 mtf=ShowMACD_MTF;techView=StartView;ichiVisible=StartVisible;
 if(GlobalVariableCheck(Key("techView")))techView=(View)(int)GlobalVariableGet(Key("techView"));
 if(GlobalVariableCheck(Key("ichi")))ichiVisible=GlobalVariableGet(Key("ichi"))>0;
 if(ReferenceWindowOnly){OSC="DrawPanel_Btn_Ref106_";PLOT="TH106_Ref";techView=MTF_MACD;mtf=true;ichiVisible=false;}
 savedHeight=OpenHeight;
 FloatInit();SetupMACD();Configure();Layout();
 if(!ReferenceWindowOnly){LoadCandles();mtfcpVisible=LoadMTFCPVisible();if(mtfcpVisible && MTFCP_AutoEnableChartShift)MTFCP_EnsureChartShift();RefreshCandles();}
 if(!EventSetMillisecondTimer(32))EventSetTimer(1);
 return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){
 StopSize(false);splitCanvas.Destroy();ObjectsDeleteAll(0,OSC);EndFloat(false);EventKillTimer();layer.Destroy();
 if(ReferenceWindowOnly)return;
 DropCandles();
 for(int j=0;j<5;j++)ObjectDelete(0,PREFIX+(string)j);
 if(reason==REASON_REMOVE){GlobalVariableDel(Key("techView"));GlobalVariableDel(Key("ichi"));}
}
int OnCalculate(const int rates_total,const int prev_calculated,const datetime &time[],
 const double &open[],const double &high[],const double &low[],const double &close[],
 const long &tick_volume[],const long &volume[],const int &spread[]){
 if(prev_calculated==0)for(int z=0;z<4096;z++)samples[z].stamp=0;
 Refill(rates_total,prev_calculated==0?0:filled);
 if(ichiVisible)dirty=true;
   if(mtfcpVisible && rates_total>0)
   {
      datetime mtfcpLiveBarTime = iTime(Symbol(), MTFCP_PreviewTF, 0);
      if(prev_calculated!=rates_total || mtfcpLiveBarTime != mtfcpLastSourceBarTime)
      {
         mtfcpLastSourceBarTime = mtfcpLiveBarTime;
         MTFCP_DrawAll();
      }
      else
      {
         MTFCP_UpdateLiveCandle();
      }
      if(GetTickCount()-clockAt>=1000){MTFCP_UpdateCountdownLabel();clockAt=GetTickCount();}
      if(MTFCP_Debug) MTFCP_PrintDebugInfo();
   }
 return rates_total;
}
// Cache values by candle time, so scrolling only reprojects known bars.
struct CloudBar { datetime stamp; double a,b,t,k,c; };
CloudBar samples[4096];
int CloudSlot(int i){
   int n=i%4096;
   datetime stamp=Time[i];
   if(samples[n].stamp==stamp && i>0)return n;
   samples[n].stamp=stamp;
   samples[n].a=ShowCloud?iIchimoku(NULL,0,TenkanPeriod,KijunPeriod,SenkouSpanBPeriod,MODE_SENKOUSPANA,i):0;
   samples[n].b=ShowCloud?iIchimoku(NULL,0,TenkanPeriod,KijunPeriod,SenkouSpanBPeriod,MODE_SENKOUSPANB,i):0;
   samples[n].t=ShowTenkan?iIchimoku(NULL,0,TenkanPeriod,KijunPeriod,SenkouSpanBPeriod,MODE_TENKANSEN,i):0;
   samples[n].k=ShowKijun?iIchimoku(NULL,0,TenkanPeriod,KijunPeriod,SenkouSpanBPeriod,MODE_KIJUNSEN,i):0;
   samples[n].c=ShowChikou?iIchimoku(NULL,0,TenkanPeriod,KijunPeriod,SenkouSpanBPeriod,MODE_CHIKOUSPAN,i):0;
   return n;
}
uint paintTime=0;
int firstDrawn=-1;
void FollowChart(bool force){
   uint now=GetTickCount();
   if(!force && now-paintTime<16)return;
   int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR);
   if(!force && first==firstDrawn)return;
   paintTime=now;firstDrawn=first;
   if(ichiVisible){dirty=false;PaintCloud();}
   if(HasMAC()){redrawSplit=true;DrawSplit();}
}

void OnChartEvent(const int id,const long &lp,const double &dp,const string &sp){
 if(SizeEvent(id,lp,dp,sp))return;
 if(id==CHARTEVENT_OBJECT_CLICK && StringFind(sp,OSC)==0){
    ObjectSetInteger(0,sp,OBJPROP_STATE,false);techTouch=GetTickCount();
    if(sp==OSC+"DIV"){showDiv=!showDiv;redrawSplit=true;PaneControls();return;}
    if(sp==OSC+"MTF" && HasMAC()&&!ReferenceWindowOnly){
       mtf=!mtf;Configure();Refill(MathMin(Bars,ArraySize(ShadeHi)),0);PaneControls();ChartRedraw();
    }else if(sp==OSC+"Plus" || sp==OSC+"Minus"){
       int pane=ChartWindowFind();
       if(pane>0)ResizeTo((int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,pane)+(sp==OSC+"Plus"?20:-20),true);
    }
    return;
 }
 if(!ReferenceWindowOnly&&FloatEvent(id,lp,dp,sp))return;
 if(id==CHARTEVENT_MOUSE_MOVE && (StringToInteger(sp)&1)!=0){FollowChart(false);return;}
 if(mtfcpVisible && id==CHARTEVENT_OBJECT_CLICK && StringFind(sp,MTFCP_PFX+"Ctl")==0){CandleClick(sp);return;}
 if(id==CHARTEVENT_CHART_CHANGE){
    candleDirty=true;
    if(mtfcpVisible && GetTickCount()-candleAt>=16)RefreshCandles();
    redrawSplit=true;dirty=true;FollowChart(false);return;
 }
 if(ReferenceWindowOnly)return;
 if(id!=CHARTEVENT_OBJECT_CLICK)return;
 if(sp==PREFIX+"3"){
    ObjectSetInteger(0,sp,OBJPROP_STATE,false);
    techTouch=GetTickCount();
    techExpanded=!techExpanded;
    Layout();
    return;
 }
 if(!techExpanded)return;
 if(sp==PREFIX+"4"){
    techTouch=GetTickCount();
    ObjectSetInteger(0,sp,OBJPROP_STATE,false);
    mtfcpVisible=!mtfcpVisible;
    SaveMTFCPVisible(mtfcpVisible);
    if(mtfcpVisible){if(MTFCP_AutoEnableChartShift)MTFCP_EnsureChartShift();RefreshCandles();}
    else {DropCandles();candleMore=false;if(MTFCP_Debug)Comment("");}
    Layout();ChartRedraw();return;
 }
 for(int j=0;j<3;j++)if(sp==PREFIX+(string)j){
   techTouch=GetTickCount();
   ObjectSetInteger(0,sp,OBJPROP_STATE,false);
   if(j==0){
      ichiVisible=!ichiVisible;GlobalVariableSet(Key("ichi"),ichiVisible?1:0);
      if(!ichiVisible){layer.Destroy();cw=0;ch=0;}
   }else{
      techView=(View)((int)techView ^ j);
      GlobalVariableSet(Key("techView"),(double)techView);
      Configure();Refill(MathMin(Bars,ArraySize(ShadeHi)),0);
   }
   dirty=true;Layout();ChartRedraw();return;
 }
}
void OnTimer(){
 if(tracking && GetTickCount()-lastMotion>4000)EndFloat(false);
 if(tracking)return;
 if(resizing && GetTickCount()-sizeAt>4000)StopSize(false);
 PaneControls();
 if(mtfcpVisible && Bars>0){
    uint now=GetTickCount();
    if(candleDirty && now-candleAt>=16)RefreshCandles();
    else if(now-clockAt>=1000){
       if(!mtfcpLastSourceBarTime || ObjectFind(0,MTFCP_PFX+"Body_0")<0)RefreshCandles();
       else {MTFCP_UpdateCountdownLabel();clockAt=now;}
    }
 }

 FollowChart(false);
 if(HasMAC() && (redrawSplit || (refWaiting && GetTickCount()-lastDataTry>1000))){lastDataTry=GetTickCount();DrawSplit();}
 if(!ChartGetInteger(0,CHART_EVENT_MOUSE_MOVE))ChartSetInteger(0,CHART_EVENT_MOUSE_MOVE,true);
 if(techExpanded && GetTickCount()-techTouch>=60000) techExpanded=false;
 static uint layoutAt=0;
 if(GetTickCount()-layoutAt>=80){Layout();layoutAt=GetTickCount();}
 if(ichiVisible && dirty){dirty=false;PaintCloud();}
}
double Luminance(const color c)
{
   int r = (int)(c & 0xFF);
   int g = (int)((c >> 8) & 0xFF);
   int b = (int)((c >> 16) & 0xFF);
   return(0.299 * r + 0.587 * g + 0.114 * b);
}

//+------------------------------------------------------------------+
color ShiftColor(const color c, const int delta)
{
   int r = (int)(c & 0xFF)         + delta;
   int g = (int)((c >> 8) & 0xFF)  + delta;
   int b = (int)((c >> 16) & 0xFF) + delta;
   r = MathMax(0, MathMin(255, r));
   g = MathMax(0, MathMin(255, g));
   b = MathMax(0, MathMin(255, b));
   return((color)(r | (g << 8) | (b << 16)));
}

//+------------------------------------------------------------------+
void ApplyStyle()
{
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   g_lastBg = bg;

   color c1, c2, lv;
   if(AutoContrast)
   {
      double L = Luminance(bg);
      if(L < 100.0)            // dark background
      {
         c1 = C'245,245,245';  // fast: near white
         c2 = C'150,150,150';  // slow: medium gray
      }
      else if(L < 160.0)       // mid-gray background
      {
         c1 = C'255,255,255';  // fast: white
         c2 = C'25,25,25';     // slow: near black
      }
      else                     // light background
      {
         c1 = C'120,120,120';  // fast: gray (still clearly visible)
         c2 = C'25,25,25';     // slow: near black
      }
      lv = ShiftColor(bg, (L < 128.0) ? 45 : -45);
   }
   else
   {
      c1 = RSI1_ManualColor;
      c2 = RSI2_ManualColor;
      lv = clrSilver;
   }

   fastInk=c1;slowInk=c2;if(techView==Both){redrawSplit=true;return;}
   int shadeType = ShowShade ? DRAW_HISTOGRAM : DRAW_NONE;
   SetIndexStyle(0, shadeType, STYLE_SOLID, ShadeWidth, ShadeColor);
   SetIndexStyle(1, shadeType, STYLE_SOLID, ShadeWidth, bg);
   SetIndexStyle(2, DRAW_LINE, STYLE_SOLID, RSI2_Width, c2);
   SetIndexStyle(3, DRAW_LINE, STYLE_SOLID, RSI1_Width, c1);
   SetLevelStyle(STYLE_DOT, 1, lv);
}

//+------------------------------------------------------------------+
void ComputeGrayShades()
{
   long bg = ChartGetInteger(0, CHART_COLOR_BACKGROUND, 0);
   int r = (int)(bg & 0xFF);
   int g = (int)((bg >> 8) & 0xFF);
   int b = (int)((bg >> 16) & 0xFF);
   double luminance = 0.299 * r + 0.587 * g + 0.114 * b;

   if(luminance < 128)
   {
      // dark background -> use light grays
      gGrayBase    = clrSilver;
   }
   else
   {
      // light background -> use dark grays
      gGrayBase    = clrDimGray;
   }
   gCloudColor = clrGray;
}

//+------------------------------------------------------------------+
//| Persistence + toggle button (same pattern as every other tool)    |
//+------------------------------------------------------------------+
void SetupMACD(){gRefTF=MACDReference==PERIOD_CURRENT?GetReferenceTimeframe((ENUM_TIMEFRAMES)Period()):MACDReference;}
ENUM_TIMEFRAMES GetReferenceTimeframe(ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1:  return(PERIOD_M15);
      case PERIOD_M5:  return(PERIOD_H1);
      case PERIOD_M15: return(PERIOD_H4);
      case PERIOD_M30: return(PERIOD_D1);
      case PERIOD_H1:  return(PERIOD_D1);
      case PERIOD_H4:  return(PERIOD_W1);
      case PERIOD_D1:  return(PERIOD_MN1);
      case PERIOD_W1:  return(PERIOD_MN1);
      case PERIOD_MN1: return(PERIOD_MN1);
      default:         return(PERIOD_H4);
   }
}

//+------------------------------------------------------------------+

string TimeframeLabel(ENUM_TIMEFRAMES tf)
{
   switch(tf)
   {
      case PERIOD_M1:  return("M1");
      case PERIOD_M5:  return("M5");
      case PERIOD_M15: return("M15");
      case PERIOD_M30: return("M30");
      case PERIOD_H1:  return("H1");
      case PERIOD_H4:  return("H4");
      case PERIOD_D1:  return("D1");
      case PERIOD_W1:  return("W1");
      case PERIOD_MN1: return("MN1");
      default:         return("TF");
   }
}

//+------------------------------------------------------------------+
int CalcRSI(int rates_total,int prev_calculated)
{
   int minBars = MathMax(RSI1_Period, RSI2_Period);
   if(rates_total <= minBars) return(0);

   // re-apply colors if the chart background changed
   if((color)ChartGetInteger(0, CHART_COLOR_BACKGROUND) != g_lastBg)
      ApplyStyle();

   int limit = (prev_calculated == 0) ? rates_total - 1 : rates_total - prev_calculated;
   if(limit > rates_total - 1) limit = rates_total - 1;

   for(int i = limit; i >= 0; i--)
   {
      double r1 = iRSI(NULL, 0, RSI1_Period, RSI1_Price, i);
      double r2 = iRSI(NULL, 0, RSI2_Period, RSI2_Price, i);
      BufRSI1[i] = r1;
      BufRSI2[i] = r2;

      bool bothLow  = (r1 < Level_Lower && r2 < Level_Lower);
      bool bothHigh = (r1 > Level_Upper && r2 > Level_Upper);

      if(ShowShade && (bothLow || bothHigh))
      {
         ShadeHi[i] = MathMax(r1, r2);
         ShadeLo[i] = MathMin(r1, r2);
      }
      else
      {
         ShadeHi[i] = EMPTY_VALUE;
         ShadeLo[i] = EMPTY_VALUE;
      }
   }
   return(rates_total);
}
//+------------------------------------------------------------------+

int CalcMACD(int rates_total,int prev_calculated)
{
   int limit = rates_total - prev_calculated;
   if(limit > rates_total) limit = rates_total;
   if(prev_calculated > 0) limit++;

   for(int i = limit - 1; i >= 0; i--)
   {
      mac[i]   = iMACD(NULL, 0, FastEMA, SlowEMA, SignalPeriod, PRICE_CLOSE, MODE_MAIN, i);
      sig[i] = iMACD(NULL, 0, FastEMA, SlowEMA, SignalPeriod, PRICE_CLOSE, MODE_SIGNAL, i);

   }
   return(rates_total);
}
//+------------------------------------------------------------------+


bool ReadBox(string n,IBox &b){
   b.w=0;
   if(ObjectFind(0,n)!=0 || ObjectGetInteger(0,n,OBJPROP_TIMEFRAMES)==OBJ_NO_PERIODS) return false;
   b.x=(int)ObjectGetInteger(0,n,OBJPROP_XDISTANCE);
   b.y=(int)ObjectGetInteger(0,n,OBJPROP_YDISTANCE);
   b.w=(int)ObjectGetInteger(0,n,OBJPROP_XSIZE);
   b.h=(int)ObjectGetInteger(0,n,OBJPROP_YSIZE);
   return b.w>0 && b.h>0 && b.x>=0 && b.y>=0;
}
bool Overlaps(int x,int y,int w,int h,IBox &b){
   return b.w>0 && x<b.x+b.w && x+w>b.x && y<b.y+b.h && y+h>b.y;
}
void Layout(){
   if(ReferenceWindowOnly)return;
   int width=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS);
   int limit=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
   if(width<1 || limit<1) return;
   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<72 || dpi>768) dpi=96;
   IBox ea,body,bar,hub,toggle,report;
   bool dock=ReadBox("RM9_TITLEBAR",ea);
   if(ReadBox("RM9_COMPACT",bar)) limit=MathMin(limit,bar.y);
   if(dock && ReadBox("RM9_BG",body)) ea.h=MathMax(ea.h,body.y+body.h-ea.y);
   ReadBox("DrawPanel_HubBg",hub);
   ReadBox("DrawPanel_Btn_Open",toggle);
   ReadBox("RM9_REPORT_FRAME",report);
   int w=MathMin(width,dock?ea.w:(int)MathRound(110*dpi/96.0));
   int head=MathMax(1,(int)MathRound(21*w/110.0));
   int controls=3*head+2;
   int h=head+(techExpanded?1+controls:0);
   int x=dock?ea.x:MathMin(width-w,(int)MathRound(10*dpi/96.0));
   int y=dock?ea.y+ea.h+1:MathMax(0,MathMin(limit-h,(int)MathRound(170*dpi/96.0)));
   independent=!dock;headSize=head;screenW=width;screenH=limit;panelH=h;
   threshold=MathMax(3,(int)MathRound(4*dpi/96.0));
   if(!dock && freeX>=0 && freeY>=0){
      x=MathMax(0,MathMin(width-w,freeX));y=MathMax(0,MathMin(limit-h,freeY));
   }
   // Keep the exact bottom attachment whenever possible, then try the sides and top.
   int left=x,top=dock?ea.y:y,bottom=y;
   bool placed=false;
   for(int i=0;i<8;i++){
      if(i==1){x=left-w-1;y=MathMax(0,bottom-h-1);}
      if(i==2) x=left+w+1;
      if(i==3){x=left;y=top-h-1;}
      if(i==4) y=top-2*h-2-(int)MathRound(6*dpi/96.0);
      if(i==5){x=0;y=limit-h;}
      if(i==6){x=width-w;y=limit-h;}
      if(i==7){x=0;y=0;}
      if(x<0 || y<0 || x+w>width || y+h>limit) continue;
      if(Overlaps(x,y,w,h,ea) || Overlaps(x,y,w,h,hub) ||
         Overlaps(x,y,w,h,toggle) || Overlaps(x,y,w,h,report)) continue;
      placed=true;break;
   }

   if(!placed){
      if(techExpanded){techExpanded=false;Layout();return;}
      for(int n=0;n<5;n++)ObjectDelete(0,PREFIX+(string)n);
      return;
   }
   int state=(int)techView+(ichiVisible?4:0)+(techExpanded?8:0)+(dock?16:0)+(mtfcpVisible?32:0);
   bool intact=ObjectFind(0,PREFIX+"3")==0;
   if(techExpanded)for(int k=0;k<5;k++)if(ObjectFind(0,PREFIX+(string)k)<0)intact=false;
   if(cacheX==x&&cacheY==y&&cacheW==w&&cacheMode==state&&intact)return;
   cacheX=x;cacheY=y;cacheW=w;cacheMode=state;
   string caption=(dock?"":":::  ")+(techExpanded?"TECH HUB  -":"TECH HUB  +");
   DrawButton(3,caption,x,y,w,head,techExpanded);
   ObjectSetString(0,PREFIX+"3",OBJPROP_TOOLTIP,dock?"Move with Risk Manager":"Drag to move | Click to toggle");
   if(techExpanded){
      ObjectSetInteger(0,PREFIX+"3",OBJPROP_BGCOLOR,C'14,124,134');
      int cy=y+head+1;
      DrawButton(0,"ICHIMOKU",x,cy,w,head,ichiVisible);
      cy+=head+1;
      DrawButton(4,"MTF CANDLE",x,cy,w,head,mtfcpVisible);
      cy+=head+1;
      DrawButton(1,"RSI",x,cy,w/2,head,HasRSI());
      DrawButton(2,"MACD",x+w/2,cy,w-w/2,head,HasMAC());
   }else{
      for(int j=0;j<3;j++)ObjectDelete(0,PREFIX+(string)j);
      ObjectDelete(0,PREFIX+"4");
   }
   ChartRedraw();
}
void DrawButton(int id,string title,int x,int y,int w,int h,bool active){
 string n=PREFIX+(string)id;
 if(ObjectFind(0,n)<0){
   ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_HIDDEN,true);
   ObjectSetInteger(0,n,OBJPROP_ZORDER,1000001);
   ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,clrWhite);
 }
 ObjectSetString(0,n,OBJPROP_TEXT,title);
 ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x);ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
 ObjectSetInteger(0,n,OBJPROP_XSIZE,w);ObjectSetInteger(0,n,OBJPROP_YSIZE,h);
 ObjectSetInteger(0,n,OBJPROP_BGCOLOR,active?Btn_Active_Color:Btn_Inactive_Color);
 ObjectSetInteger(0,n,OBJPROP_COLOR,active?clrWhite:clrBlack);
 for(int pt=8;pt>=1;pt--){
   uint tw=0,th=0;
   if(!TextSetFont("Arial Bold",-10*pt)||!TextGetSize(title,tw,th)||((int)tw<=w-4&&(int)th<=h-2)){
     ObjectSetInteger(0,n,OBJPROP_FONTSIZE,pt);break;
   }
 }
}

// Fill between the two interpolated spans, even where they cross.
// Use the same time shift as the line overlay, without adding chart objects.
void SoftKumo(int oldest,int last,int a,int ax,double step,int w,int h,double top,double bottom){
   uint fill=ColorToARGB(gCloudColor,46);
   uint edge=ColorToARGB(gGrayBase,198);
   int px=0,pa=0,pb=0;
   bool linked=false;
   for(int i=oldest;i>=last;i--){
      int slot=CloudSlot(i);double sa=samples[slot].a,sb=samples[slot].b;
      if(sa==0 || sb==0 || sa==EMPTY_VALUE || sb==EMPTY_VALUE){linked=false;continue;}
      int x=(int)MathRound(ax+(a-i+KijunPeriod)*step);
      int ya=(int)MathRound(MathMax(-h,MathMin(2*h,(top-sa)*h/(top-bottom))));
      int yb=(int)MathRound(MathMax(-h,MathMin(2*h,(top-sb)*h/(top-bottom))));
      if(linked && x>px && x>=0 && px<w){
         for(int col=MathMax(0,px+1);col<=MathMin(w-1,x);col++){
            double t=(double)(col-px)/(x-px);
            int u=(int)MathRound(pa+t*(ya-pa)),v=(int)MathRound(pb+t*(yb-pb));
            int hi=MathMax(0,MathMin(u,v)+1),lo=MathMin(h-1,MathMax(u,v)-1);
            if(hi<=lo)layer.LineVertical(col,hi,lo,fill);
         }
         layer.Line(px,pa,x,ya,edge);
         layer.Line(px,pb,x,yb,edge);
      }
      px=x;pa=ya;pb=yb;linked=true;
      if(x>=w)break;
   }
}

void PaintCloud(){
 int w=(int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS),h=(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0);
 int first=(int)ChartGetInteger(0,CHART_FIRST_VISIBLE_BAR),visible=(int)ChartGetInteger(0,CHART_WIDTH_IN_BARS);
 double top=WindowPriceMax(0),bottom=WindowPriceMin(0);
 if(w<2||h<2||top<=bottom||Bars<3||first<1||visible<1){dirty=true;return;}
 if(w!=cw||h!=ch||ObjectFind(0,LAYER)<0){
    layer.Destroy();
    if(!layer.CreateBitmapLabel(0,0,LAYER,0,0,w,h,COLOR_FORMAT_ARGB_NORMALIZE)){dirty=true;return;}
    ObjectSetInteger(0,LAYER,OBJPROP_BACK,true);
    ObjectSetInteger(0,LAYER,OBJPROP_SELECTABLE,false);
    ObjectSetInteger(0,LAYER,OBJPROP_HIDDEN,true);
    ObjectSetInteger(0,LAYER,OBJPROP_ZORDER,0);
    ObjectSetString(0,LAYER,OBJPROP_TOOLTIP,"\n");
    cw=w;ch=h;
 }
 layer.Erase(0);ComputeGrayShades();
 int a=MathMin(Bars-1,first),b=MathMax(0,a-visible+2);
 int ax,bx,yy;
 if(a<=b||!ChartTimePriceToXY(0,0,Time[a],top,ax,yy)||!ChartTimePriceToXY(0,0,Time[b],top,bx,yy)){dirty=true;return;}
 double step=(double)(bx-ax)/(a-b);
 int last=MathMax(0,first-visible-KijunPeriod-3);
 if(ShowCloud)SoftKumo(MathMin(first+KijunPeriod+2,Bars-1),last,a,ax,step,w,h,top,bottom);
 int prevX[7],prevY[7];ArrayInitialize(prevY,0);ArrayInitialize(prevX,-100000);
 double v[7];bool enabled[7];
 enabled[0]=ShowTenkan;enabled[1]=ShowKijun;enabled[2]=false;enabled[3]=false;
 enabled[4]=ShowChikou;enabled[5]=ShowHtfTenkan;enabled[6]=ShowHtfKijun;
 int cachedShift=-1;double htfTenkanNow=0,htfTenkanPrev=0,htfKijunNow=0,htfKijunPrev=0;
 for(int i=MathMin(first+KijunPeriod+2,Bars-1);i>=last;i--){
   int slot=CloudSlot(i);v[0]=samples[slot].t;v[1]=samples[slot].k;v[4]=samples[slot].c;
      v[5]=v[6]=0;
   if(ShowHtfTenkan||ShowHtfKijun){
   int htfShift = iBarShift(Symbol(), HigherTimeframe, Time[i], false);
      if(htfShift>=0 && iBars(NULL,HigherTimeframe)>htfShift+1){
   if(htfShift!=cachedShift){cachedShift=htfShift;
   int htfShiftPrev = htfShift + 1;

      htfTenkanNow  = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_TENKANSEN, htfShift);
      htfTenkanPrev = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_TENKANSEN, htfShiftPrev);
      htfKijunNow   = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_KIJUNSEN, htfShift);
      htfKijunPrev  = iIchimoku(NULL, HigherTimeframe, TenkanPeriod, KijunPeriod, SenkouSpanBPeriod, MODE_KIJUNSEN, htfShiftPrev);

      }
      datetime htfBarStart = iTime(Symbol(), HigherTimeframe, htfShift);
      double htfBarSeconds = (double)PeriodSeconds(HigherTimeframe);
      double progress = (htfBarSeconds > 0) ? (double)(Time[i] - htfBarStart) / htfBarSeconds : 0;
      progress = MathMax(0.0, MathMin(1.0, progress));

      v[5] = htfTenkanPrev + (htfTenkanNow - htfTenkanPrev) * progress;
      v[6]  = htfKijunPrev  + (htfKijunNow  - htfKijunPrev)  * progress;
   }else {static uint retry=0;if(GetTickCount()-retry>1500){retry=GetTickCount();dirty=true;}} }
   for(int k=0;k<7;k++){
     if(!enabled[k]||v[k]==EMPTY_VALUE||v[k]==0){prevX[k]=-100000;continue;}
     int offset=k==4?-KijunPeriod:0;
     int x=(int)MathRound(ax+(a-i+offset)*step);
     int y=(int)MathRound(MathMax(-h,MathMin(2*h,(top-v[k])*h/(top-bottom))));
     if(prevX[k]!=-100000){
       int thick=k==6?3:(k==1||k==5)?2:1;
       for(int j=0;j<thick;j++)layer.Line(prevX[k],prevY[k]+j,x,y+j,ColorToARGB(k>=5?clrTurquoise:gGrayBase));
     }
     prevX[k]=x;prevY[k]=y;
   }
 }
 layer.Update();
}





