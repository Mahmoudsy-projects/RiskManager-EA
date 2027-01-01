#define KEYTIME_INTENSITY_MIN 5
#define KEYTIME_INTENSITY_MAX 80
input int InpKeyTimeIntensity=30;
#define LN_FIBOCURSOR "RMH124_CURSOR"
#define CLR_BTN_DEFAULT CLR_INACTIVE_GRAY
#define CLR_TOOLS_ACTIVE CLR_SUBTOGGLE_ACTIVE
string P="DrawPanel_";
void SetStatus(string msg,color c){ ObjectSetString(0,BTN_MASTER_INDICATOR,OBJPROP_TOOLTIP,msg); }
void HLine(string n,double price,color clr,int w,int style)
{
   if(ObjectFind(0,n)<0) ObjectCreate(0,n,OBJ_HLINE,0,0,price);
   else if(ObjectGetDouble(0,n,OBJPROP_PRICE)==price && ObjectGetInteger(0,n,OBJPROP_COLOR)==clr) return;
   ObjectSetDouble(0,n,OBJPROP_PRICE,price);
   ObjectSetInteger(0,n,OBJPROP_COLOR,clr);
   ObjectSetInteger(0,n,OBJPROP_WIDTH,w);
   ObjectSetInteger(0,n,OBJPROP_STYLE,style);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(0,n,OBJPROP_BACK,true);
}

// v34.1 (Mahmoud feedback - line identification): small OBJ_TEXT label sitting just to the right
// of a horizontal reference line.
// v34.2 (Mahmoud feedback - label was sitting in the middle, not the right edge): the original
// "current bar + 2 bars" placement (same idea UpdateCandleTimerChart() uses) assumed the chart's
// blank right margin was small, but MT4's default right margin is usually much wider than 2 bars,
// so the label landed well short of the actual right edge.
// v34.3 (compile fix - "ChartXYToTime not defined"): v34.2 called the wrong function name -
// ChartXYToTime() doesn't exist in MQL4, the real function is ChartXYToTimePrice(), which this
// file already uses successfully elsewhere (see the CHARTEVENT_MOUSE_MOVE handler in
// OnChartEvent()) for exactly this kind of pixel-to-time/price conversion. Now uses that same
// proven function to ask the chart directly for the time coordinate a few pixels in from its
// current right edge - tracks the true visible right edge live as the trader scrolls/zooms.
// v42 (Punch List, Part 4): new optional aboveLine parameter (default false, so all 6 existing
// Daily/Weekly/Monthly H/L callers are byte-for-byte unaffected) - when true, switches the anchor
// from ANCHOR_RIGHT (vertically centered on the line - fine for a thin H/L line, but the Auto Half
// Close/Auto Trail preview labels were sitting directly on top of their own dashed line and hard to
// read) to ANCHOR_RIGHT_LOWER, which anchors the text's bottom-right corner at the point instead,
// so the text renders just above the line.
// v48 (Item 1 - چهارمین/نهایی تلاش، طبق پیشنهاد خود Mahmoud): تلاش سوم (هل‌دادن لنگر از
// عرض کل پنل رد بشه) کار می‌کرد ولی وسط چارت شلوغ می‌کرد - چیزی که Mahmoud نمی‌خواست. راه‌حل
// پیشنهادی خودش بهتره: کلاً این لیبل‌ها رو ببریم سمت مقابل پنل (چپ مانیتور، وقتی پنل
// PanelRight=true باشه) به‌جای اینکه دور پنل بپیچن و وسط صفحه بیفتن. anchorLeft پارامتر
// اختیاری جدیده (پیش‌فرض false - دقیقاً همون رفتار قبلی برای هر دو مصرف‌کننده‌ی دیگه‌ی این
// تابع که این پارامتر رو نمی‌دن). وقتی true باشه، لنگر از لبه‌ی راست چارت (chartW-marginPx)
// به لبه‌ی چپ (marginPx از صفر) منتقل می‌شه و جهت رشد متن هم برعکس می‌شه (ANCHOR_LEFT/
// ANCHOR_LEFT_LOWER به‌جای ANCHOR_RIGHT/ANCHOR_RIGHT_LOWER) - متن از لنگر به‌سمت راست رشد
// می‌کنه، نه چپ، پس داخل چارت می‌مونه نه بیرون از لبه‌ی چپ.
void HLineLabel(string n, double price, color clr, string txt, bool aboveLine=false, bool anchorLeft=false, int marginPx=8)
{
   int chartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
   int anchorX = anchorLeft ? marginPx : chartW-marginPx;
   int subWin = 0; datetime t = 0; double dummyPrice = 0;
   if(!ChartXYToTimePrice(0, anchorX, 0, subWin, t, dummyPrice))
      // v48 (Item 1، چهارمین تلاش): fallback هم جهت‌دار شد - قبلاً همیشه به سمت آینده/راست
      // بود که برای anchorLeft معنی نداشت؛ حالا برای سمت چپ به یه بار قدیمی‌تر می‌ره.
      t = anchorLeft ? iTime(Symbol(), PERIOD_CURRENT, 200) : iTime(Symbol(), PERIOD_CURRENT, 0) + Period()*60*10;
   if(ObjectFind(0,n)<0) ObjectCreate(0,n,OBJ_TEXT,0,0,0);
   else if(ObjectGetDouble(0,n,OBJPROP_PRICE)==price && ObjectGetInteger(0,n,OBJPROP_COLOR)==clr &&
           ObjectGetInteger(0,n,OBJPROP_ANCHOR)==(anchorLeft?ANCHOR_LEFT_LOWER:ANCHOR_RIGHT_LOWER)){
      if(ObjectGetInteger(0,n,OBJPROP_TIME)!=t) ObjectSetInteger(0,n,OBJPROP_TIME,t);
      return;
   }
   ObjectSetInteger(0,n,OBJPROP_TIME,  t);
   ObjectSetDouble (0,n,OBJPROP_PRICE, price);
   ObjectSetString (0,n,OBJPROP_TEXT,  txt);
   ObjectSetInteger(0,n,OBJPROP_COLOR, clr);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE, 8);
   ObjectSetString (0,n,OBJPROP_FONT,  "Arial Bold");
   // v48 (Item 1، چهارمین تلاش): سمت چپ برعکس سمت راسته - متن باید از لنگر به‌سمت راست رشد
   // کنه (ANCHOR_LEFT/ANCHOR_LEFT_LOWER)، نه چپ، وگرنه از لبه‌ی چپ چارت بیرون می‌زد.
   int anchorConst = anchorLeft ? (aboveLine ? ANCHOR_LEFT_LOWER  : ANCHOR_LEFT)
                                 : (aboveLine ? ANCHOR_RIGHT_LOWER : ANCHOR_RIGHT);
   ObjectSetInteger(0,n,OBJPROP_ANCHOR, anchorConst);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0,n,OBJPROP_BACK, false);
}
color GetFiboToolGrayColor()
{
   color chartBg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   double bgLum = 0.299*(chartBg & 0xFF) + 0.587*((chartBg >> 8) & 0xFF) + 0.114*((chartBg >> 16) & 0xFF);
   int gv;
   if(bgLum >= 128) gv = (int)MathMax(30.0,  MathMin(130.0, bgLum - 100.0));
   else             gv = (int)MathMin(225.0, MathMax(150.0, bgLum + 100.0));
   return (color)(gv | (gv<<8) | (gv<<16));
}
color GetFiboRRColor()      { return GetFiboToolGrayColor(); }
color GetFiboMeasureColor() { return GetFiboToolGrayColor(); }
bool     g_fiboArmedRR      = false;  // true while R/R is armed and waiting for chart clicks
bool     g_fiboArmedMeasure = false;  // true while Measure Move is armed and waiting for chart clicks
bool     g_fiboWaitingP2    = false;  // false = waiting for the 1st (base) click, true = waiting for the 2nd (target) click
datetime g_fiboP1Time       = 0;
double   g_fiboP1Price      = 0;
uint     g_fiboArmDeadline  = 0;      // GetTickCount()-based, same pattern as the flash deadlines below - 0 = not armed
int      g_fiboInstanceSeq  = 0;      // ever-increasing - appended to the object name so every placement is a fresh instance
#define FIBO_ARM_MS     10000         // v42 (Punch List, Item 1.3): originally 5s auto-timeout back to grey if the
                                       // trader doesn't click in time; v54 (independent small fix, Mahmoud feedback):
                                       // 5s proved too short in practice on some setups - bumped to 10s. Pure constant
                                       // change only, arm/disarm logic itself (ArmFiboTool()/CancelFiboArm()/the
                                       // CheckButtonFlashExpiry() deadline check) is untouched.
// v42 (Punch List follow-up, Mahmoud feedback): fixed names for the live "rubber-band" preview
// object shown while waiting for the 2nd click - moved up here (next to the other Fibo arm-state
// declarations) instead of down by FIBO_RMULT_OBJ/FIBO_MEASURE_OBJ, since #define is a textual
// preprocessor substitution in MQL4 (not a function) and CancelFiboArm() below uses these names -
// they must appear earlier in the file than that first use, or the compiler reports them as
// undeclared identifiers.
#define FIBO_RMULT_PREVIEW   "RMH124LN_FIBO_RMULT_PREVIEW"
#define FIBO_MEASURE_PREVIEW "RMH124LN_FIBO_MEASURE_PREVIEW"

datetime g_ctLastServerSync = 0;
datetime g_ctLastLocalSync  = 0;
datetime g_ctLastEstimate   = 0;  // v26.9 (FEAT-018 fix): تضمین monotonic - تخمین هیچ‌وقت نباید به عقب برگرده
uint     g_ctLastRedrawMs   = 0;  // v26.7 (FEAT-018 fix): throttle برای ChartRedraw() صریح از مسیر OnTick - نوعش uint چون GetTickCount() همینو برمی‌گردونه (v26.8: فیکس هشدار type conversion)

// R8 (Architecture Refactor، فاز نهایی): EstimateServerTime() از فایل اصلی به اینجا منتقل شد -
// طبق grep تک‌مصرف‌کننده‌ست (فقط همین ماژول، تابع UpdateCandleTimerChart() پایین‌تر همین فایل)،
// پس مشترک بین چند ماژول نیست و نیازی به RM_Common.mqh نداره. globalهای بالا
// (g_ctLastServerSync/g_ctLastLocalSync/g_ctLastEstimate) از قبل همین‌جا مقیم بودن؛ صرفاً
// جابه‌جایی کد، بدون تغییر مقدار/رفتار (Golden Rule).
// v26.4 (FEAT-018 fix): TimeCurrent() برمی‌گردونه آخرین زمان سرور که از یه تیک واقعی رسیده -
// بین دو تیک واقعی اصلاً جلو نمی‌ره (کوانتیزه‌ست). همین باعث می‌شه شمارش معکوس، حتی با
// EventSetTimer(1)، روی نمادهایی که تیکشون فاصله داره بین دو تیک واقعی ثابت بمونه و بعد یهو
// چند ثانیه جلو بپره - دقیقاً همون لگ ریزی که گزارش شد. این تابع با TimeLocal() (ساعت واقعی
// خود سیستم، هر ثانیه‌ی واقعی جلو می‌ره) بین دو تیک درون‌یابی می‌کنه، و با هر تیک واقعی جدید
// دوباره دقیقاً روی TimeCurrent() کالیبره می‌شه - پس نه drift بلندمدت داره، نه بین دو تیک ثابت می‌مونه.
// v26.9 (FEAT-018 fix): مشکل جدید - همین کالیبره‌شدن دوره‌ای گاهی تخمین رو به عقب می‌بره: اگه
// درون‌یابی محلی بین دو تیک کمی جلوتر از واقعیت رفته باشه، تیک بعدی که میاد و دوباره دقیقاً
// روی TimeCurrent() ست می‌کنه، ممکنه عددی کمتر از چیزی بده که همین الان رو چارت نشون داده
// بودیم - یعنی شمارش لحظه‌ای به عقب می‌پره (دقیقاً چیزی که گزارش شد). فیکس: تخمین رو monotonic
// نگه می‌داریم - هیچ‌وقت اجازه نمی‌دیم کمتر از آخرین مقداری بشه که قبلاً برگردوندیم، چون زمان
// واقعی هیچ‌وقت به عقب نمی‌ره.
datetime EstimateServerTime()
{
   if(TimeCurrent() != g_ctLastServerSync)
   {
      g_ctLastServerSync = TimeCurrent();
      g_ctLastLocalSync  = TimeLocal();
   }
   datetime est = (g_ctLastServerSync == 0) ? TimeCurrent() : g_ctLastServerSync + (TimeLocal() - g_ctLastLocalSync);
   if(est < g_ctLastEstimate) est = g_ctLastEstimate;  // v26.9: هرگز به عقب برنگرده
   g_ctLastEstimate = est;
   return est;
}

bool     g_hlDailyOn     = false;  // Daily H/L toggle
bool     g_hlWeeklyOn    = false;  // Weekly H/L toggle
bool     g_hlMonthlyOn   = false;  // Monthly H/L toggle - new in v34

#define HL_LN_D1HIGH  "RMH124LN_DHIGH"
#define HL_LN_D1LOW   "RMH124LN_DLOW"
#define HL_LN_W1HIGH  "RMH124LN_WHIGH"
#define HL_LN_W1LOW   "RMH124LN_WLOW"
#define HL_LN_MN1HIGH "RMH124LN_MHIGH"
#define HL_LN_MN1LOW  "RMH124LN_MLOW"
// v48 (Item 3 - فیچر جدید): خط PDC (Previous Day Close) - فقط توی حالت Daily، همون توگل
// g_hlDailyOn - نه Weekly، نه Monthly.
#define HL_LN_D1CLOSE  "RMH124LN_DCLOSE"
// v79 (FEAT-032): خط Open - قیمت باز-شدن. v83 (فیکس BUG گزارش‌شده - جزئیات کامل بالای
// UpdateDailyHL): شیفت از ۰ (کندل روز جاری) به ۱ اصلاح شد تا PDH/PDL/PDC/Open همه یک باکس
// بسته‌ی هم‌قاب از رِنج دیروز باشن؛ برچسب هم به "PDO" تغییر کرد. روی همون توگل واحد g_hlDailyOn
// سوار می‌شه - نه اینپوت/دکمه‌ی جدا.
#define HL_LN_D1OPEN   "RMH124LN_DOPEN"
// v34.1 (Mahmoud feedback - line identification): small text labels sitting to the right of each
// H/L line so the trader can tell at a glance what each line is (e.g. "PDL" = Previous Day Low).
#define HL_LBL_D1HIGH  "RMH124LB_DHIGH"
#define HL_LBL_D1LOW   "RMH124LB_DLOW"
#define HL_LBL_W1HIGH  "RMH124LB_WHIGH"
#define HL_LBL_W1LOW   "RMH124LB_WLOW"
#define HL_LBL_MN1HIGH "RMH124LB_MHIGH"
#define HL_LBL_MN1LOW  "RMH124LB_MLOW"
#define HL_LBL_D1CLOSE "RMH124LB_DCLOSE"  // v48 (Item 3)
#define HL_LBL_D1OPEN  "RMH124LB_DOPEN"   // v79 (FEAT-032)
// Fibonacci R-Multiple - single reusable native OBJ_FIBO object, purely a manual drawing tool.
#define FIBO_RMULT_OBJ "RMH124LN_FIBO_RMULT"
// v34 (Item 4): Fibonacci Measure Move - second, independent native OBJ_FIBO object, same manual-
// drawing philosophy as FIBO_RMULT_OBJ (no auto-anchor to trade data), own object name so the two
// tools never collide and can be dragged/repositioned independently of each other.
#define FIBO_MEASURE_OBJ "RMH124LN_FIBO_MEASURE"
// v42 (Punch List follow-up): FIBO_RMULT_PREVIEW/FIBO_MEASURE_PREVIEW moved up next to the other
// Fibo arm-state globals (near FIBO_ARM_MS) - see the comment there for why.

// v34 (Item 1): shared contrast-aware color helper for every Tools drawing (Daily/Weekly/Monthly
// H/L, BE Ref Line, both Fibonacci tools) - same CHART_COLOR_BACKGROUND luminance logic
// UpdateCandleTimerChart() (v26.6) already uses, generalized to take a per-tool "on dark
// background" / "on light background" color pair instead of hardcoding one fixed color, so every
// Tools line stays both visually distinct from the others AND legible regardless of the trader's
// chart theme (previously fixed colors like the plain blue/orange PD/PW lines could go
// low-contrast on some chart themes).
color GetContrastColor(color forDarkBg, color forLightBg)
{
   color chartBg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   int bgR = (int)(chartBg & 0xFF);
   int bgG = (int)((chartBg >> 8) & 0xFF);
   int bgB = (int)((chartBg >> 16) & 0xFF);
   double bgLuminance = 0.299*bgR + 0.587*bgG + 0.114*bgB; // same standard perceived-luminance formula as UpdateCandleTimerChart()
   return (bgLuminance > 140) ? forLightBg : forDarkBg;
}

void RemoveDailyHL()   { ObjectDelete(0,HL_LN_D1HIGH);  ObjectDelete(0,HL_LN_D1LOW);  ObjectDelete(0,HL_LBL_D1HIGH);  ObjectDelete(0,HL_LBL_D1LOW); ObjectDelete(0,HL_LN_D1CLOSE); ObjectDelete(0,HL_LBL_D1CLOSE); ObjectDelete(0,HL_LN_D1OPEN); ObjectDelete(0,HL_LBL_D1OPEN); }

void RemoveWeeklyHL()  { ObjectDelete(0,HL_LN_W1HIGH);  ObjectDelete(0,HL_LN_W1LOW);  ObjectDelete(0,HL_LBL_W1HIGH);  ObjectDelete(0,HL_LBL_W1LOW); }

void RemoveMonthlyHL() { ObjectDelete(0,HL_LN_MN1HIGH); ObjectDelete(0,HL_LN_MN1LOW); ObjectDelete(0,HL_LBL_MN1HIGH); ObjectDelete(0,HL_LBL_MN1LOW); }

// v48 (Item 1 - چهارمین/نهایی تلاش، پیشنهاد خود Mahmoud): به‌جای هل‌دادن لنگر از عرض کل پنل
// رد بشه (که وسط چارت رو شلوغ می‌کرد)، این لیبل‌ها کلاً می‌رن سمت مقابل پنل - وقتی پنل باز و
// بالا-راسته، لیبل‌ها سمت چپ چارت می‌شینن؛ وقتی پنل باز و بالا-چپه، لیبل‌ها سمت راست می‌مونن
// (همون رفتار قبلی، چون اونجا دیگه پنل مزاحم نیست). وقتی پنل مینیمایزه هم اصلاً مزاحم نیست
// (بدنه‌ی پنل دیگه رسم نمی‌شه)، پس سمت راست پیش‌فرض کافیه.
bool ToolsLabelAnchorLeft() { return (ObjectFind(0,"RM9_TITLEBAR")==0); }

void UpdateDailyHL()
{
   if(!g_hlDailyOn) { RemoveDailyHL(); return; }
   if(iBars(Symbol(), PERIOD_D1) < 2) { RemoveDailyHL(); return; }
   double hi = iHigh(Symbol(), PERIOD_D1, 1);
   double lo = iLow (Symbol(), PERIOD_D1, 1);
   if(hi<=0 || lo<=0) { RemoveDailyHL(); return; }
   bool aLeft = ToolsLabelAnchorLeft();
   color c = GetContrastColor(C'80,180,255', C'0,90,170');  // blue family
   HLine(HL_LN_D1HIGH, hi, c, 1, STYLE_DASH);
   HLine(HL_LN_D1LOW,  lo, c, 1, STYLE_DASH);
   HLineLabel(HL_LBL_D1HIGH, hi, c, "PDH", true, aLeft);  // v34.1: Previous Day High; v43 (Item 5): above the line now
   HLineLabel(HL_LBL_D1LOW,  lo, c, "PDL", true, aLeft);  // v34.1: Previous Day Low; v43 (Item 5): above the line now

   // v48 (Item 3 - فیچر جدید): PDC (Previous Day Close) - فقط Daily، دقیقاً همون توگل بالا
   // (g_hlDailyOn) و همون history-readiness guard (iBars(...)<2 که همین تابع بالاتر چک کرده،
   // به‌علاوه‌ی چک close<=0 مخصوص خود این خط) - تا موقع لود نشدن هیستوری D1، خط اشتباه/صفر
   // کشیده نشه. رنگ کاملاً متفاوت از خانواده‌ی آبی High/Low همین ابزار و از رنگ‌های Weekly
   // (نارنجی)/Monthly (بنفش) هم جدا - خانواده‌ی سبز/زرد-سبز انتخاب شد تا تداخل بصری نداشته باشه.
   double pdc = iClose(Symbol(), PERIOD_D1, 1);
   if(pdc<=0) { ObjectDelete(0,HL_LN_D1CLOSE); ObjectDelete(0,HL_LBL_D1CLOSE); }
   else
   {
      color cClose = GetContrastColor(C'140,220,90', C'50,120,20');  // green family - distinct from PDH/PDL blue
      HLine(HL_LN_D1CLOSE, pdc, cClose, 1, STYLE_DASH);
      HLineLabel(HL_LBL_D1CLOSE, pdc, cClose, "PDC", true, aLeft);  // aboveLine=true, same convention as PDH/PDL
   }

   // v79 (FEAT-032 - فیچر جدید): خط Open - در v79 عمداً shift=0 (کندل روزِ جاری، هنوز در حال
   // شکل‌گیری) انتخاب شده بود، برخلاف PDH/PDL/PDC (شیفت=۱، کندل دیروزِ کامل‌شده).
   // فیکس (v83، گزارش Mahmoud ۲۰۲۶-۰۸-۲۰): این دقیقاً همون اختلافیه که باعث می‌شد خط Open غلط به
   // نظر برسه - این ابزار یک باکس بسته از رِنج *دیروز* رو نشون می‌ده (High/Low/Close همه شیفت=۱)،
   // ولی Open با شیفت=۰ یک مقدار کاملاً بی‌ربط از *امروز* رو وسط همون باکس می‌کشید - هر جای بازار
   // که امروز باشه، نه جایی که واقعاً به رِنج دیروز مربوط باشه؛ به همین خاطر محل خط "غلط"/بی‌ربط با
   // بقیه به نظر می‌رسید. فیکس: شیفت به ۱ تغییر کرد تا این خط هم واقعاً Previous Day Open باشه -
   // دقیقاً هم‌راستا و هم‌قاب با سه خط دیگه (منبع قیمت/HLine/HLineLabel هیچ‌کدوم عوض نشدن، فقط
   // همین یک عدد). برچسب هم از "OPEN" به "PDO" تغییر کرد تا با نام‌گذاری PDH/PDL/PDC هم‌خونی
   // داشته باشه و مقدار جدید (دیروز، نه امروز) رو درست نشون بده.
   double dOpen = iOpen(Symbol(), PERIOD_D1, 1);
   if(dOpen<=0) { ObjectDelete(0,HL_LN_D1OPEN); ObjectDelete(0,HL_LBL_D1OPEN); return; }
   color cOpen = GetContrastColor(C'230,230,235', C'90,90,95');  // white/grey family - distinct from High/Low/Close
   HLine(HL_LN_D1OPEN, dOpen, cOpen, 1, STYLE_DASH);
   HLineLabel(HL_LBL_D1OPEN, dOpen, cOpen, "PDO", true, aLeft);  // v83: "OPEN"->"PDO" - هم‌قرارداد PDH/PDL/PDC، بعد از فیکس شیفت بالا
}

void UpdateWeeklyHL()
{
   if(!g_hlWeeklyOn) { RemoveWeeklyHL(); return; }
   if(iBars(Symbol(), PERIOD_W1) < 2) { RemoveWeeklyHL(); return; }
   double hi = iHigh(Symbol(), PERIOD_W1, 1);
   double lo = iLow (Symbol(), PERIOD_W1, 1);
   if(hi<=0 || lo<=0) { RemoveWeeklyHL(); return; }
   bool aLeft = ToolsLabelAnchorLeft();  // v48 (Item 1) - ببین کامنت کامل بالای ToolsLabelAnchorLeft()
   color c = GetContrastColor(C'255,180,80', C'170,100,0');  // orange family
   HLine(HL_LN_W1HIGH, hi, c, 1, STYLE_DASH);
   HLine(HL_LN_W1LOW,  lo, c, 1, STYLE_DASH);
   HLineLabel(HL_LBL_W1HIGH, hi, c, "PWH", true, aLeft);  // v34.1: Previous Week High; v43 (Item 5): above the line now
   HLineLabel(HL_LBL_W1LOW,  lo, c, "PWL", true, aLeft);  // v34.1: Previous Week Low; v43 (Item 5): above the line now
}

// v34 (Item 5): Monthly H/L - new, same simple native-candle-read approach as Daily/Weekly, just
// off PERIOD_MN1 instead.
void UpdateMonthlyHL()
{
   if(!g_hlMonthlyOn) { RemoveMonthlyHL(); return; }
   if(iBars(Symbol(), PERIOD_MN1) < 2) { RemoveMonthlyHL(); return; }
   double hi = iHigh(Symbol(), PERIOD_MN1, 1);
   double lo = iLow (Symbol(), PERIOD_MN1, 1);
   if(hi<=0 || lo<=0) { RemoveMonthlyHL(); return; }
   bool aLeft = ToolsLabelAnchorLeft();  // v48 (Item 1) - ببین کامنت کامل بالای ToolsLabelAnchorLeft()
   color c = GetContrastColor(C'180,120,255', C'90,40,160');  // purple family - distinct from Daily/Weekly
   HLine(HL_LN_MN1HIGH, hi, c, 1, STYLE_DASH);
   HLine(HL_LN_MN1LOW,  lo, c, 1, STYLE_DASH);
   HLineLabel(HL_LBL_MN1HIGH, hi, c, "PMH", true, aLeft);  // v34.1: Previous Month High; v43 (Item 5): above the line now
   HLineLabel(HL_LBL_MN1LOW,  lo, c, "PML", true, aLeft);  // v34.1: Previous Month Low; v43 (Item 5): above the line now
}

void CancelFiboArm()
{
   if(g_fiboArmedRR || g_fiboArmedMeasure) ResetPreviewFrame();
   if(ObjectFind(0,P+"BTN_FIBRMULT")>=0)  ObjectSetInteger(0,P+"BTN_FIBRMULT", OBJPROP_BGCOLOR, CLR_BTN_DEFAULT);
   if(ObjectFind(0,P+"BTN_FIBMEASURE")>=0) ObjectSetInteger(0,P+"BTN_FIBMEASURE",OBJPROP_BGCOLOR, CLR_BTN_DEFAULT);
   // v42 (Punch List follow-up, Mahmoud feedback): the live mouse-follow preview object (if the
   // trader was mid-drag, waiting on the 2nd click) never got a chance to be replaced by the real
   // instance - clean it up here too, on every cancellation path (manual cancel, re-arming the
   // other tool, or the 5s timeout), so it never gets stranded on the chart.
   ObjectDelete(0, FIBO_RMULT_PREVIEW);
   ObjectDelete(0, FIBO_MEASURE_PREVIEW);  // v79.1 (اصلاح): برگشت به آبجکت واحد OBJ_FIBO - دیگه چندزیرآبجکتی نیست
   ObjectDelete(0, LN_FIBOCURSOR);  // v42 follow-up: the cursor-following "click here" tag
   g_fiboArmedRR      = false;
   g_fiboArmedMeasure = false;
   g_fiboWaitingP2    = false;
   g_fiboArmDeadline  = 0;
}

// v42 (Punch List, Part 1, Items 1+2+3): arms toolId (1 = R/R, 2 = Measure Move) - turns that
// button the shared Tools-drawer active teal (CLR_TOOLS_ACTIVE, Item 4), resets the two-click
// point capture, and starts the 5s arm deadline. Always cancels any existing arm first, so arming
// one tool while the other is armed (or re-arming the same one) always starts clean.
void ArmFiboTool(int toolId)
{
   CancelFiboArm();
   if(toolId==1)
   {
      g_fiboArmedRR = true;
      if(ObjectFind(0,P+"BTN_FIBRMULT")>=0) ObjectSetInteger(0,P+"BTN_FIBRMULT",OBJPROP_BGCOLOR,CLR_TOOLS_ACTIVE);
      SetStatus("R/R: click base point on chart", GetFiboRRColor());  // v42 follow-up (Mahmoud feedback): matches the tool's actual line color
   }
   else
   {
      g_fiboArmedMeasure = true;
      if(ObjectFind(0,P+"BTN_FIBMEASURE")>=0) ObjectSetInteger(0,P+"BTN_FIBMEASURE",OBJPROP_BGCOLOR,CLR_TOOLS_ACTIVE);
      SetStatus("Measure Move: click base point on chart", GetFiboMeasureColor());  // v42 follow-up (Mahmoud feedback): matches the tool's actual line color
   }
   g_fiboArmDeadline = GetTickCount() + FIBO_ARM_MS;
   ChartRedraw();
}

void CreateFiboRMultiple(string objName, datetime t1, double p1, datetime t2, double p2, bool isPreview=false)
{
   if(ObjectFind(0,objName)>=0) ObjectDelete(0,objName);  // defensive - names are unique per call, this should never actually hit
   ObjectCreate(0, objName, OBJ_FIBO, 0, t1, p1, t2, p2);

   // v79 (FEAT-034 - فیچر جدید): یک لول جدید صرفاً نمایشی اضافه شد - "2X"، دقیقاً نیمه‌راه فاصله‌ی
   // SL(0.0) تا Entry(1.0)، یعنی value=0.5 - همون استایل هندسی/رسمی بقیه‌ی لول‌های این ابزار
   // (خط پله‌ای Fibo، نه یه خط افقی مستقل جدا). از 8 لول (SL,Entry,R1..R6) به 9 لول رفت؛ چون
   // لول جدید بین SL و Entry می‌شینه (نه یه عدد صحیح ترتیبی جدید)، ساخت لیبل دیگه با فرمول
   // ساده‌ی index-based قبلی (i==0/i==1/else "R"+(i-1)) جواب نمی‌داد - به آرایه‌ی صریح مقدار/
   // لیبل (همون الگوی CreateFiboMeasureMove() پایین‌تر همین فایل) تبدیل شد. هیچ منطق محاسباتی/
   // اجرایی جدیدی اضافه نشده - صرفاً یه لول نمایشی دیگه‌ست، دقیقاً مثل R1..R6 موجود.
   int levelCount = 9;  // SL, 2X, Entry, R1..R6
   double levelVals[9] = {0.0, 0.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0};
   string levelLbls[9] = {"SL", "2X", "Entry", "R1", "R2", "R3", "R4", "R5", "R6"};
   ObjectSetInteger(0, objName, OBJPROP_LEVELS, levelCount);
   // v34.4 (Item 4, overrides base v34's GetContrastColor() treatment for this tool specifically):
   // color now comes straight from the chart's own bullish-candle color instead of the dark/light
   // contrast-aware helper - read fresh every call so it tracks live if the trader changes it.
   // v42 (Punch List follow-up): now via GetFiboRRColor() (includes the Item 1.5 light-background
   // darkening) - shared with the cursor tag so both always match exactly.
   color lvlColor = GetFiboRRColor();
   for(int i=0;i<levelCount;i++)
   {
      ObjectSetDouble (0, objName, OBJPROP_LEVELVALUE, i, levelVals[i]);
      ObjectSetString (0, objName, OBJPROP_LEVELTEXT,  i, levelLbls[i]);
      ObjectSetInteger(0, objName, OBJPROP_LEVELCOLOR, i, lvlColor);
      ObjectSetInteger(0, objName, OBJPROP_LEVELSTYLE, i, STYLE_SOLID);  // v34 (Item 6): was STYLE_DOT - now solid
      ObjectSetInteger(0, objName, OBJPROP_LEVELWIDTH, i, 2);  // v34.1 (Mahmoud feedback): was 1, one degree thicker
   }
   ObjectSetInteger(0, objName, OBJPROP_COLOR, lvlColor);
   ObjectSetInteger(0, objName, OBJPROP_STYLE, STYLE_DOT);   // v108: connecting start-end line = fine dots
   ObjectSetInteger(0, objName, OBJPROP_WIDTH, 1);
   // v33.1: MQL4 has a known quirk where OBJPROP_RAY_RIGHT alone isn't always honored on
   // programmatically-created OBJ_FIBO objects - setting both properties is the documented
   // workaround (both exist on Fibo; RAY_RIGHT is the one that actually matters here since Fibo
   // only ever extends right, never left).
   ObjectSetInteger(0, objName, OBJPROP_RAY, false);
   ObjectSetInteger(0, objName, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, !isPreview);
   ObjectSetInteger(0, objName, OBJPROP_SELECTED, !isPreview);
   if(!isPreview) ChartRedraw();
   if(!isPreview) SetStatus("R/R placed - drag to fine-tune", GetFiboRRColor());  // v34.4 (Item 7): renamed from "Fib R-Multiple"; v42 follow-up: matches the tool's actual line color
}

// v34 (Item 4): Fibonacci Measure Move - second, independent OBJ_FIBO action button alongside the
// R-Multiple tool, same manual/draggable philosophy (no auto-anchor to trade data of any kind).
// Levels relabeled to plain measured-move semantics: level 0 = BASE, levels 1-2 = MEASURE 1,
// MEASURE 2. v34.1 (Mahmoud feedback): trimmed from the original 8-level headroom (matching
// R-Multiple) down to just 3 levels (BASE, MEASURE 1, MEASURE 2) - that's all this tool needs.
// v42 (Punch List, Item 1.1+1.2): same rework as CreateFiboRMultiple() above - explicit
// click-captured anchor points and a unique per-instance object name instead of a fixed single
// object auto-anchored near the last 20 bars.
// v49 (Punch List, Item 2): reworked from the 3-level BASE/MEASURE 1/MEASURE 2 set to a 5-level
// set built around the base range (BASE=0.0 .. MEASURE 1=1.0, the distance between the trader's
// two clicks):
//   -1.0  "MEASURE -1"  - retargeted projection marker: 1:1 mirror of the measured move on the
//                         OPPOSITE side of BASE (replaces the old level-2 "MEASURE 2", which was
//                         a 2x projection continuing in the SAME direction as MEASURE 1)
//   -0.3  "-30%"         - new reference line, 30% of the measured-move distance below BASE
//    0.0  "BASE"         - unchanged
//    1.0  "MEASURE 1"    - unchanged (the trader's second click - the move itself)
//    1.3  "+30%"          - new reference line, 30% of the measured-move distance above MEASURE 1
// The ±30% lines bracket the base range for judging how proportional a breakout move is; the
// ±1.0 markers give a symmetric 1:1 projection target in either direction instead of the old
// same-direction-only 2x target.
// v79.1 (اصلاح - Mahmoud): بازطراحی v79 اشتباه بود - اون توضیح (FEAT-030 با آبجکت‌های سفارشی/
// شید‌دار) در واقع مال یک ابزار کاملاً جدید در Executive Hub بود، نه این ابزار در پنل Utility.
// این ابزار به فرمت اصلی‌اش (native OBJ_FIBO، دقیقاً مثل قبل) برگشت - فقط لول‌ها/لیبل‌ها طبق
// تصویر مرجع Mahmoud به‌روز شدن. کدِ نسخه‌ی آبجکت-سفارشی (MMLine/MMLabel/MMRect/
// RemoveMeasureMoveTool) به Executive Hub منتقل شد (ExecutiveHub_v1.14.mq4 - دکمه‌ی Measure
// جدید در پنل Draw).
//
// نگاشت level→معنی (طبق تصویر مرجع؛ rangeSize = |p2-p1|):
//   -1.0  "measure"       - بیرون از high، هم‌فاصله‌ی کامل رِنج (بالاترین/پایین‌ترین خط، بسته به جهت)
//   -0.25 "range buffer"  - ۲۵٪ رِنج بیرون از high
//    0.0  "high"          - نقطه‌ی بیشینه‌ی قیمت بین دو کلیک (نه لزوماً کلیک اول)
//    0.5  "mid range"     - وسط دقیق high/low
//    1.0  "low"           - نقطه‌ی کمینه‌ی قیمت بین دو کلیک
//    1.25 "range buffer"  - ۲۵٪ رِنج بیرون از low
//    2.0  "MEASURE"       - بیرون از low، هم‌فاصله‌ی کامل رِنج
// نکته‌ی فنی: چون OBJ_FIBO لول ۰ رو همیشه دقیقاً روی anchor اول (t1/p1) و لول ۱ رو دقیقاً روی
// anchor دوم (t2/p2) می‌ذاره (نه بر اساس مقدار عددی)، قبل از ObjectCreate خودمون high/low رو با
// MathMax/MathMin تعیین می‌کنیم و anchor اول/دوم رو بر همون اساس مرتب می‌کنیم - این‌طوری صرف‌نظر
// از این‌که تریدر کدوم نقطه رو اول کلیک کرده، "high" همیشه واقعاً بالاتره و "low" همیشه واقعاً
// پایین‌تر.
// v106 (BUG-062): مجموعه‌ی لول‌ها دقیقاً لول‌های Fibonacci شخصی Mahmoud شد تا این ابزار لول‌های ابزار
// native او را عوض نکند. نگاشت جدید (۷ لول، به همین ترتیب):
//   0.0 "END" | 0.5 "50%" | 0.618 "61.8%" | 1.0 "START" | 1.236 "123.6%" | 1.618 "161.8%" | 2.0 "200%"
// لنگرها طبق ترتیب کلیک است (کلیک اول = سطح 0 = END، کلیک دوم = سطح 1 = START، مثل Fibo native؛ مرتب‌سازی high/low قبلی حذف شد، پس
// اکستنشن‌ها (1.236/1.618/2.0) همیشه در جهت سطح 0->1 ادامه می‌یابند. استایل: همه‌ی لول‌ها خط ممتد
// نازک (STYLE_SOLID، عرض ۱) تا با Weekly Map و خطوط High/Low (خط‌چین) اشتباه نشوند.
void CreateFiboMeasureMove(string objName, datetime t1, double p1, datetime t2, double p2, bool isPreview=false)
{
   if(ObjectFind(0,objName)>=0) ObjectDelete(0,objName);  // defensive - names are unique per call, this should never actually hit

   // v106 (BUG-062): لنگرها به همان ترتیب کلیک - OBJ_FIBO لول 0 را روی anchor اول و لول 1 را روی anchor دوم می‌گذارد
   ObjectCreate(0, objName, OBJ_FIBO, 0, t1, p1, t2, p2);

   int levelCount = 7;
   double levelVals[7] = {0.0, 0.5, 0.618, 1.0, 1.236, 1.618, 2.0};
   string levelLbls[7] = {"END", "50%", "61.8%", "START", "123.6%", "161.8%", "200%"};  // v106: تگ‌ها طبق Fibo native جابه‌جا: سطح 0 (کلیک اول)=END، سطح 1 (کلیک دوم)=START
   ObjectSetInteger(0, objName, OBJPROP_LEVELS, levelCount);
   color lvlColor = GetFiboMeasureColor();  // v49 (Punch List, Item 1): همون رنگ کنتراست‌دار قبلی
   // v79.2 (اصلاح - Mahmoud): همه‌ی ۷ لول یک استایل یکسان می‌گیرن - خط‌چین ریز (STYLE_DOT) به‌جای
   // ترکیب قبلی DASH/DASHDOTDOT؛ همون قرارداد رنگ/عرض دیگه، فقط استایل عوض شد.
   for(int i=0;i<levelCount;i++)
   {
      ObjectSetDouble (0, objName, OBJPROP_LEVELVALUE, i, levelVals[i]);
      ObjectSetString (0, objName, OBJPROP_LEVELTEXT,  i, levelLbls[i]);
      ObjectSetInteger(0, objName, OBJPROP_LEVELCOLOR, i, lvlColor);
      ObjectSetInteger(0, objName, OBJPROP_LEVELSTYLE, i, STYLE_SOLID);  // v106 (BUG-062): خط ممتد نازک (قبلاً STYLE_DOT)
      ObjectSetInteger(0, objName, OBJPROP_LEVELWIDTH, i, 1);
   }
   ObjectSetInteger(0, objName, OBJPROP_COLOR, lvlColor);
   ObjectSetInteger(0, objName, OBJPROP_STYLE, STYLE_DOT);   // v108: connecting start-end line = fine dots
   ObjectSetInteger(0, objName, OBJPROP_WIDTH, 1);
   // Same RAY/RAY_RIGHT workaround as CreateFiboRMultiple() - no ray on either Fibo tool.
   ObjectSetInteger(0, objName, OBJPROP_RAY, false);
   ObjectSetInteger(0, objName, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, !isPreview);
   ObjectSetInteger(0, objName, OBJPROP_SELECTED, !isPreview);
   if(!isPreview) ChartRedraw();
   if(!isPreview) SetStatus("Measure Move placed - drag to fine-tune", GetFiboMeasureColor());
}

//+------------------------------------------------------------------+
// v54 (فیچر جدید): Session Windows (SW / "KEY TIME") - در ابتدا سه باکس زمان+قیمت-anchor روی
// خود چارت بود (Tokyo/London/NewYork). FEAT-033 (v81) این رفتار را کاملاً حذف و با ۱۴ خط عمودی
// سراسری (OBJ_VLINE، خط‌چین، رنگ نزدیک بک‌گراند) جایگزین کرد - بدون توگل/حالت دوم، فقط همین یک
// رفتار جدید. دکمه‌ی toggle (BTN_SW در RM_Dashboard.mqh) و GlobalVariable پرسیستنس (GV_SW_ON)
// دست‌نخورده مانده‌اند - فقط چیزی که رسم می‌شود عوض شده.
//+------------------------------------------------------------------+
bool     g_swOn = false;  // Session Windows toggle - dashboard-driven, persisted via GlobalVariable (GV_SW_ON)
string   GV_SW_ON = "H124_SWOn_"+(string)ChartID()+"_" + Symbol();
#define  SW_HISTORY_DAYS 30   // ~1 month of history lines for manual backtesting on the chart (per spec, دست‌نخورده از v54)
datetime g_swCullTime = 0;  // v95: مرز چپ برای ساخت خطوط Key Time (۰ = بدون محدودیت)
#define  SW_BOX_PREFIX   "RMH124RC_SW_"   // اسم پیشوند از v54 مونده (فقط خط‌های عمودی می‌سازه، نه باکس)
#define  SW_LBL_PREFIX   "RMH124LB_SW_"
// عمداً با پیشوند P (پنل) شروع نمی‌شن - دقیقاً همون دلیل CANDLE_TIMER_OBJ بالاتر همین فایل: اگه
// پیشوند P داشتن، هر rebuild پنل پاکشون می‌کرد.
string   g_swBoxNames[];   // اسم قدیمی (v54) مونده - حالا اسم خط‌های عمودی (OBJ_VLINE) رو نگه می‌داره
string   g_swLblNames[];
int      g_swObjCount = 0;
// KEY TIME cycles OFF -> FULL -> COMPACT -> WINDOW -> OFF.
#define  KEYTIME_MODE_FULL     0
#define  KEYTIME_MODE_COMPACT  1
#define  KEYTIME_MODE_WINDOW   2
int      g_swMode = KEYTIME_MODE_FULL;
string   GV_SW_MODE = "H124_SWMode_"+(string)ChartID()+"_" + Symbol();
datetime g_swWindowUtc[2];       // elapsed and upcoming, in that order
datetime g_swWindowServer[2];
int      g_swWindowLine[2];
datetime g_swWindowLastCheck = 0;
color    g_swWindowBackground;

// FEAT-033 (v81) - جدول ثابت ۱۴ خط KEY TIME، همه به‌وقت نیویورک (طبق سند تسک). dayOffset=1 یعنی
// این خط به روز تقویمی نیویورکِ *قبل* از daysAgo جاری تعلق داره (مثلاً سشن عصر که از شب قبل
// شروع می‌شه) - با ST_GetNYCalendarDate هم‌معنی (daysAgo بزرگ‌تر = یک روز عقب‌تر)، پس این‌جا فقط
// با +1 به daysAgo پاس داده می‌شه، بدون منطق تاریخ جدا.
#define KEYTIME_LINE_COUNT 16  // v97: ۱۴ -> ۱۶ (دو خط فرعی جدید: ۱۲:۰۰ و ۰۵:۰۰ نیویورک = ۱۹:۰۰ و ۱۲:۰۰ وقت بروکر)
string KeyTime_Id(int i)
{
   string ids[KEYTIME_LINE_COUNT] = {"M1","M2","M3","M4","M5","M6","M7","M8","S1","S2","S3","S4","S5","S6","S7","S8"};
   return ids[i];
}
// v107 (FEAT-060): هر خط حالا یک «بازارِ لنگر» دارد (mkt) و ساعتِ h:m = ساعتِ *محلیِ همان بازار* (DSTِ خودش، per-day).
// خطوطِ NY (۱۷:۰۰ روزِ قبل، ۰۹:۳۰، ۱۱:۰۰، ۱۳:۰۰، ۰۸:۳۰، ۱۴:۰۰، ۱۶:۰۰) عیناً مثلِ v106 با ساعتِ نیویورک می‌مانند.
// dayOffset فقط برای نام‌گذاریِ آبجکت و خطوطِ NY معنا دارد؛ خطوطِ بازارِ غیر-NY تاریخِ محلی را از (daysAgo - dayOffset) می‌گیرند
// (یعنی همان روزِ حلقه) - مثلاً «Tokyo open 09:00 JST» روی همان تاریخِ = 00:00 UTC = همان لحظه‌ی «۲۰:۰۰ NY روزِ قبل» در تابستان.
void KeyTime_GetLine(int i, int &h, int &m, bool &isMain, int &dayOffset, int &mkt)
{
   // اصلی (۸ تا، i=0..7)
   //                   M1      M2          M3          M4           M5          M6    M7    M8
   //                   NY17   Tokyo open  Tokyo+1h   Frankfurt    London      NY    NY    NY
   int mainH[8]   = {17,  9, 10,  8,  8,  9, 11, 13};
   int mainM[8]   = { 0,  0,  0,  0,  0, 30,  0,  0};
   int mainOff[8] = { 1,  1,  1,  0,  0,  0,  0,  0};   // M1/M2/M3 = «روزِ قبل» در نام‌گذاری (مثلِ v106)
   int mainMkt[8] = {ST_MKT_NY, ST_MKT_TOKYO, ST_MKT_TOKYO, ST_MKT_BERLIN, ST_MKT_LONDON, ST_MKT_NY, ST_MKT_NY, ST_MKT_NY};
   // فرعی (۸ تا، i=8..15)
   //                   S1(00) S2(01)   S3(06)  S4(08:30) S5(14) S6(16) S7(12)   S8(05)
   //                   Tokyo+4h Sydney Tokyo-cl+1h NY news NY    NY   London-cl Tokyo close
   int subH[8]   = {13, ST_SYDNEY_FINAL_HOUR_LOCAL, 19,  8, 14, 16, 17, 18};
   int subM[8]   = { 0,  0,  0, 30,  0,  0,  0,  0};
   int subMkt[8] = {ST_MKT_TOKYO, ST_MKT_SYDNEY, ST_MKT_TOKYO, ST_MKT_NY, ST_MKT_NY, ST_MKT_NY, ST_MKT_LONDON, ST_MKT_TOKYO};

   if(i<8)
   {
      h=mainH[i]; m=mainM[i]; isMain=true; dayOffset=mainOff[i]; mkt=mainMkt[i];
   }
   else
   {
      int j=i-8;
      h=subH[j]; m=subM[j]; isMain=false; dayOffset=0; mkt=subMkt[j];
   }
}

// رنگ خودکار نزدیک بک‌گراند چارت - هرچه blendPct کمتر، به بک‌گراند نزدیک‌تر (به‌سختی دیده می‌شه).
// خطوط اصلی درصد بیشتر (پررنگ‌تر) از فرعی می‌گیرن - طبق تسک "یک پله واضح‌تر".
color GetKeyTimeLineColor(bool isMain)
{
   color chartBg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   int bgR = (int)(chartBg & 0xFF);
   int bgG = (int)((chartBg >> 8) & 0xFF);
   int bgB = (int)((chartBg >> 16) & 0xFF);
   double bgLuminance = 0.299*bgR + 0.587*bgG + 0.114*bgB;
   int refR, refG, refB;
   if(bgLuminance > 140) { refR=0;   refG=0;   refB=0;   } // بک‌گراند روشن -> به سمت سیاه بلند شو
   else                  { refR=255; refG=255; refB=255; } // بک‌گراند تیره -> به سمت سفید بلند شو

   // فیدبک Mahmoud (بعد از v81): کنتراست قبلی (26/11) هنوز خیلی محسوس بود - فضای بصری رو آلوده
   // می‌کرد. حالا خیلی نزدیک‌تر به بک‌گراند - به‌سختی دیده می‌شه، صرفاً یه مرجع کم‌رنگ.
   // فیدبک Mahmoud (v83): برعکس - حالا خیلی کم‌رنگ و به‌سختی دیدنی شده بودن. هر دو نوع خط دقیقاً
   // ۵ واحد درصد بیشتر از بک‌گراند فاصله می‌گیرن (12->17، 5->10) - فقط همین دو عدد؛ بقیه‌ی منطق
   // (تشخیص روشن/تیره بودن بک‌گراند، جهت بلندشدن رنگ) دست‌نخورده.
   // v106 (FEAT-047): دو عدد ثابت 17/10 با ورودی InpKeyTimeIntensity جایگزین شد (پیش‌فرض 30). خطوط اصلی
   // مستقیماً همان درصد؛ فرعی با همان نسبت قبلی 10:17 (در 30 -> 18، حداقل 8). عدد ساعت همان رنگ خط را
   // دارد (BuildOneKeyTimeLine)، پس بالا بردن شدت خوانایی عدد را هم بالا می‌برد. clamp بی‌صدا؛ رنگ فقط
   // موقع (باز)ساخته‌شدن خطوط خوانده می‌شود - هیچ تایمر/پولینگ جدیدی اضافه نشد.
   int kp = InpKeyTimeIntensity;
   if(kp < KEYTIME_INTENSITY_MIN) kp = KEYTIME_INTENSITY_MIN;
   if(kp > KEYTIME_INTENSITY_MAX) kp = KEYTIME_INTENSITY_MAX;
   int blendPct = kp;
   if(!isMain)
   {
      blendPct = (int)MathRound(kp * 10.0 / 17.0);
      if(blendPct < 1) blendPct = 1;  // کف ۸ برداشته شد (حداقل ورودی ۵): با کف ۸ فرعی از اصلی پررنگ‌تر می‌شد
   }
   int r = bgR + (int)((refR-bgR)*blendPct/100.0);
   int g = bgG + (int)((refG-bgG)*blendPct/100.0);
   int b = bgB + (int)((refB-bgB)*blendPct/100.0);
   return (color)(r | (g<<8) | (b<<16));
}

// v78 (بازنویسیِ Session Tools): منطقِ DST/NY->server + کشِ آفست به ماژولِ مشترکِ
// RM_SessionTime.mqh منتقل شد. IsUSDST_UTC/GetNYCalendarDate + کشِ static اینجا حذف و
// با ST_* جایگزین شدند (همان منبعی که Hub و Session Level هم استفاده می‌کنند). آفستِ سرور
// حالا پایدار است (کالیبره از تیکِ تازه + ذخیره در GlobalVariable)، پس سوییچِ تایم‌فریم
// (که این ابزارها را بازرسم می‌کند) و سکوتِ تیک/آخرِ هفته دیگر باکس را جابه‌جا نمی‌کنند، و
// زمان کاملاً تقویمی/قطعی است (immutable برای روزهای بسته). امضای این wrapper هم‌شکلِ قبلی
// نگه داشته شد تا فراخوان‌ها (BuildOneSessionBox) دست‌نخورده بمانند.
void ComputeSessionWindowServerTime(int daysAgo, int nyStartH, int nyStartM, int nyEndH, int nyEndM, datetime &outStart, datetime &outEnd)
{
   ST_ComputeSessionByDaysAgo(daysAgo, nyStartH, nyStartM, nyEndH, nyEndM, outStart, outEnd);
}

// v54.1: height cut to one-third. v54.2: bottom anchor bumped 2%->4% of visible price range (still
// not enough - see v54.3). v54.3 (فیکس - گزارش Mahmoud): مشکل ریشه‌ای این بود که لنگر از "پایین‌ترین
// قیمت دیده‌شده در کل بازه‌" حساب می‌شد - وقتی خودِ قیمت به همون ناحیه‌ی پایینی بازه‌ی دیده‌شده
// می‌رسید (که دقیقاً یعنی کندل‌های واقعی همون‌جا نشستن)، درصد از پایین باکس رو می‌برد داخل شکم
// همون کندل‌ها. راه‌حل واقعی: دیگه از درصد قیمت استفاده نمی‌شه - مستقیماً یه بافر پیکسلی ثابت از
// پایین کل ناحیه‌ی چارت (نزدیک نوار زمان) گرفته می‌شه، از طریق ChartXYToTimePrice() (تبدیل
// pixel -> price، همون تابعی که HLineLabel() هم برای تبدیل pixel -> time استفاده می‌کنه) - این
// بافر کاملاً به پیکسل صفحه‌ست، نه به بازه‌ی قیمت، پس مستقل از این‌که خود قیمت الان کجای بازه‌ی
// دیده‌شده باشه همیشه همون‌جا (بالای نوار زمان) می‌مونه. اگه تبدیل به هر دلیلی شکست بخوره (مثلاً
// یه ساب‌ویندوی غیرمنتظره)، به همون روش درصدی قبلی fallback می‌کنه.
void GetSessionWindowPriceRange(double &priceTop, double &priceBot)
{
   int chartH      = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   int xPix        = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS) / 2;  // تبدیل pixel->price در MT4 مستقل از X است، فقط باید داخل بازه‌ی معتبر چارت باشه
   int marginBotPx = 14+BottomInset();  // فاصله‌ی پیکسلی پایین باکس از پایین کل ناحیه‌ی چارت - v54.4: از 26 به 14 (نزدیک‌تر به نوار زمان)
   int boxHPx      = 6;   // ارتفاع باکس به پیکسل - v54.4: از 9 به 6 (یک‌سوم دیگه کم شد)

   int subWinBot = -1, subWinTop = -1;
   datetime tDummy = 0;
   bool okBot = ChartXYToTimePrice(0, xPix, chartH-marginBotPx,        subWinBot, tDummy, priceBot);
   bool okTop = ChartXYToTimePrice(0, xPix, chartH-marginBotPx-boxHPx, subWinTop, tDummy, priceTop);

   if(!okBot || !okTop || subWinBot!=0 || subWinTop!=0)  // fallback ایمن - شکست تبدیل، یا نقطه داخل یه ساب‌ویندوی دیگه (نه چارت اصلی) افتاده
   {
      double pMax = WindowPriceMax(0);
      double pMin = WindowPriceMin(0);
      double range = pMax - pMin;
      if(range <= 0) { priceTop = Bid; priceBot = Bid; return; }
      priceBot = pMin + range*0.04;
      priceTop = pMin + range*0.05;
   }
}

// BUG-046 fix: تضمین می‌کنه چارت یه فضای خالی (Chart Shift) کافی سمت راست داشته باشه تا آبجکت‌های
// زمان‌محورِ فراتر از آخرین کندل واقعی (Time[0]) درست تخصیص/رندر بشن - بدون این، MT4 می‌تونه این
// آبجکت‌ها رو کج/نامرئی نگه داره تا وقتی کاربر دستی اسکرول کنه. اگه زمان هدف از Time[0] جلوتر
// نباشه، هیچ تغییری اعمال نمی‌شه (بدون side effect روی باکس‌های کاملاً تاریخی).
void SessionLevel_EnsureChartShift(datetime latestObjTime)
{
   if(ArraySize(Time) <= 0) return;
   if(latestObjTime <= Time[0]) return;
   if(ChartGetInteger(0, CHART_SHIFT) == 0)
      ChartSetInteger(0, CHART_SHIFT, true);
   double shiftSize = ChartGetDouble(0, CHART_SHIFT_SIZE);  // فیکس کامپایل: CHART_SHIFT_SIZE از نوع double است (درصد)، نه integer - برخلاف CHART_SHIFT خودش
   if(shiftSize < 20)
      ChartSetDouble(0, CHART_SHIFT_SIZE, 20);  // درصد از عرض چارت - فضای کافی برای باکس‌های فردا/امروزِ هنوز-شروع‌نشده
}

// v105: خبرهای USD داخل KEY TIME - قبل از RemoveSessionWindows/BuildSessionWindows تا فراخوانی‌هایشان بدون پروتوتایپ باشد
#include "RM_News.mqh"

// Paint history in small slices on the indicator thread.
int nextKeyDay=31,nextSessionDay=31;
int BottomInset(){return MathMax(0,hubChartH-hubBottomLimit);}
void RemoveSessionWindows()
{
   nextKeyDay=31;
   g_swWindowUtc[1] = 0;
   RM_NewsRemove();  // v105
   for(int i=0; i<g_swObjCount; i++)
   {
      ObjectDelete(0, g_swBoxNames[i]);
      ObjectDelete(0, g_swLblNames[i]);
   }
   g_swObjCount = 0;
   ArrayResize(g_swBoxNames, 0);
   ArrayResize(g_swLblNames, 0);
}

// Use the start of the existing market-local session calculation for each line.
datetime KeyTime_CalculateTime(int daysAgo, int h, int m, int mkt, int dayOffset, bool asUtc=false)
{
   datetime t1, t2dummy;
   if(mkt == ST_MKT_NY)
      ST_ComputeSessionByDaysAgo(daysAgo, h, m, h, m, t1, t2dummy, asUtc);
   else
      ST_ComputeSessionByDaysAgoMkt(daysAgo - dayOffset, mkt, h, m, h, m, t1, t2dummy, asUtc);
   return t1;
}

void DrawKeyTimeLine(string lineName, string lblName, datetime t1, bool isMain, color c)
{
   SessionLevel_EnsureChartShift(t1);
   double priceTop, priceBot;
   GetSessionWindowPriceRange(priceTop, priceBot);  // priceTop همون لنگر نزدیک-پایین‌چارت قبلی (v54) - برای لیبل زیر خط استفاده می‌شه

   if(ObjectFind(0,lineName)<0) ObjectCreate(0,lineName,OBJ_VLINE,0,t1,0);
   ObjectSetInteger(0,lineName,OBJPROP_TIME,  t1);
   ObjectSetInteger(0,lineName,OBJPROP_COLOR, c);
   ObjectSetInteger(0,lineName,OBJPROP_STYLE, STYLE_DASH);
   // فیکس (فیدبک Mahmoud - خط اصلی solid دیده می‌شد): محدودیت شناخته‌شده‌ی MT4 - اگه WIDTH بیشتر
   // از ۱ باشه، استایل خط‌چین (STYLE_DASH) کلاً نادیده گرفته می‌شه و خط solid رسم می‌شه، فارغ از
   // این‌که OBJPROP_STYLE چی باشه. پس هر ۱۴ خط باید عرض ۱ بمونن تا خط‌چین واقعاً کار کنه؛ تمایز
   // اصلی/فرعی کامل روی رنگ (GetKeyTimeLineColor بالا) می‌مونه، نه عرض.
   ObjectSetInteger(0,lineName,OBJPROP_WIDTH, 1);
   ObjectSetInteger(0,lineName,OBJPROP_BACK,  true);
   ObjectSetInteger(0,lineName,OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0,lineName,OBJPROP_RAY,   false);

   // لیبل ساعت (به‌وقت بروکر - t1 از قبل به وقت سرور تبدیل شده) - زیر خط، نزدیک پایین چارت
   string hourLbl = StringFormat("%02d:%02d", TimeHour(t1), TimeMinute(t1));
   if(ObjectFind(0,lblName)<0) ObjectCreate(0,lblName,OBJ_TEXT,0,t1,priceTop);
   ObjectSetInteger(0,lblName,OBJPROP_TIME,  t1);
   ObjectSetDouble (0,lblName,OBJPROP_PRICE, priceTop);
   ObjectSetString (0,lblName,OBJPROP_TEXT,  hourLbl);
   ObjectSetInteger(0,lblName,OBJPROP_COLOR, c);
   ObjectSetInteger(0,lblName,OBJPROP_FONTSIZE, isMain ? 7 : 6);
   ObjectSetString (0,lblName,OBJPROP_FONT,  "Arial");
   ObjectSetInteger(0,lblName,OBJPROP_ANCHOR, ANCHOR_LOWER);
   ObjectSetInteger(0,lblName,OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0,lblName,OBJPROP_BACK,   false);
}

void BuildOneKeyTimeLine(int daysAgo, int lineIdx, int nyH, int nyM, bool isMain, color c, int mkt = ST_MKT_NY, int dayOffset = 0)
{
   datetime t1 = KeyTime_CalculateTime(daysAgo, nyH, nyM, mkt, dayOffset);
   if(g_swCullTime > 0 && t1 < g_swCullTime) return;

   string id = KeyTime_Id(lineIdx) + "_" + IntegerToString(daysAgo);
   string lineName = SW_BOX_PREFIX + id;
   string lblName = SW_LBL_PREFIX + id;
   DrawKeyTimeLine(lineName, lblName, t1, isMain, c);

   ArrayResize(g_swBoxNames, g_swObjCount+1,64);
   ArrayResize(g_swLblNames, g_swObjCount+1,64);
   g_swBoxNames[g_swObjCount] = lineName;
   g_swLblNames[g_swObjCount] = lblName;
   g_swObjCount++;
}

// Compare UTC instants so a broker clock change cannot reverse their order.
void UpdateKeyTimeWindow(bool refresh=false)
{
   if(!g_swOn || g_swMode != KEYTIME_MODE_WINDOW) return;

   datetime now = ST_NowUTC();
   bool select = g_swWindowUtc[1] == 0 || now >= g_swWindowUtc[1] || now < g_swWindowLastCheck;
   // Check the broker-time mapping once per minute, or on a chart refresh.
   if(!select && !refresh && now / 60 == g_swWindowLastCheck / 60) return;
   g_swWindowLastCheck = now;

   datetime utc[2] = {0, 0};
   int line[2] = {0, 0};
   if(select)
   {
      // Market-local dates can fall on either side of the NY calendar date.
      // At coincident times, use the first line in the existing schedule (main first).
      for(int daysAgo=-2; daysAgo<=2; daysAgo++)
      {
         for(int i=0; i<KEYTIME_LINE_COUNT; i++)
         {
            int h, m, dayOffset, mkt; bool isMain;
            KeyTime_GetLine(i, h, m, isMain, dayOffset, mkt);
            datetime candidate = KeyTime_CalculateTime(daysAgo+dayOffset, h, m, mkt, dayOffset, true);
            int side = (candidate <= now) ? 0 : 1;
            if(utc[side] == 0 || (side == 0 && candidate > utc[side]) ||
               (side == 1 && candidate < utc[side]) ||
               (candidate == utc[side] && i < line[side]))
            {
               utc[side] = candidate;
               line[side] = i;
            }
         }
      }
      if(utc[0] == 0 || utc[1] == 0) return;
   }
   else
   {
      ArrayCopy(utc, g_swWindowUtc);
      ArrayCopy(line, g_swWindowLine);
   }

   color background = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   bool changed = false;
   for(int i=0; i<g_swObjCount; i++)
   {
      if((g_swWindowUtc[i] == utc[0] && g_swWindowLine[i] == line[0]) ||
         (g_swWindowUtc[i] == utc[1] && g_swWindowLine[i] == line[1])) continue;
      ObjectDelete(0, g_swBoxNames[i]);
      ObjectDelete(0, g_swLblNames[i]);
      changed = true;
   }

   ArrayResize(g_swBoxNames, 2);
   ArrayResize(g_swLblNames, 2);
   datetime server[2] = {0, 0};
   for(int i=0; i<2; i++)
   {
      server[i] = utc[i] + ST_ServerOffsetForUtc(utc[i]);
      int existing = -1;
      for(int j=0; j<g_swObjCount; j++)
      {
         if(g_swWindowUtc[j] == utc[i] && g_swWindowLine[j] == line[i]) existing = j;
      }
      string id = KeyTime_Id(line[i]) + "_W_" + IntegerToString(utc[i]);
      g_swBoxNames[i] = SW_BOX_PREFIX + id;
      g_swLblNames[i] = SW_LBL_PREFIX + id;
      if(existing >= 0 && server[i] == g_swWindowServer[existing] && background == g_swWindowBackground &&
         (!refresh || (ObjectFind(0, g_swBoxNames[i]) >= 0 && ObjectFind(0, g_swLblNames[i]) >= 0))) continue;

      int h, m, dayOffset, mkt; bool isMain;
      KeyTime_GetLine(line[i], h, m, isMain, dayOffset, mkt);
      DrawKeyTimeLine(g_swBoxNames[i], g_swLblNames[i], server[i], isMain, GetKeyTimeLineColor(isMain));
      changed = true;
   }
   ArrayCopy(g_swWindowUtc, utc);
   ArrayCopy(g_swWindowLine, line);
   ArrayCopy(g_swWindowServer, server);
   g_swObjCount = 2;
   g_swWindowBackground = background;
   if(refresh) SessionLevel_EnsureChartShift(server[1]);
   else if(changed) ChartRedraw();
}

void BuildSessionWindows()
{
   if(g_swOn && g_swMode == KEYTIME_MODE_WINDOW)
   {
      if(g_swWindowUtc[1] == 0) RemoveSessionWindows();
      g_swCullTime = 0;
      UpdateKeyTimeWindow(true);
      RM_NewsBuild();
      UpdateSessionWindowsVertical(true);
      ChartRedraw();
      return;
   }

   RemoveSessionWindows();
   if(!g_swOn) return;

   // v95 (BUG-059): مرز چپِ ناحیه‌ی دیده‌شده (یک روز حاشیه) - خطوط قدیمی‌تر از اون ساخته نمی‌شن
   g_swCullTime = 0;
   int firstVis = (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR);
   if(firstVis >= 0 && firstVis < Bars)
   {
      datetime leftT = iTime(Symbol(), Period(), firstVis);
      if(leftT > 0) g_swCullTime = leftT - 86400;
   }

   nextKeyDay=-1;
   RM_NewsBuild();  // v105: خبرهای USD امروز (فقط از حافظه)
   ChartRedraw();
}

// هر تیک صدا زده می‌شه - فقط موقعیت عمودی (PRICE لیبل‌ها) رو با بازه‌ی قیمت دیده‌شده‌ی لحظه‌ای
// هماهنگ می‌کنه (زوم/اسکرول چارت)، بدون لمس زمان - خیلی ارزون. خودِ خط عمودی (OBJ_VLINE) قیمت
// نداره (سراسری/تمام‌ارتفاع)، پس فقط لیبل‌ها نیاز به sync دارن.
// v95 (BUG-059): این تابع هر تیک صدا زده می‌شد و هر بار چند فراخوانی هم‌گام با UI چارت
// (ChartGetInteger/ChartXYToTimePrice) می‌زد - ولی موقعیت لیبل‌ها فقط با زوم/اسکرول/تغییر اندازه‌ی
// چارت عوض می‌شه (که CHARTEVENT_CHART_CHANGE هم همون لحظه sync می‌کنه). الان از تیک حداکثر هر ۳
// ثانیه یه‌بار (شبکه‌ی ایمنی)، و بدون throttle از CHART_CHANGE با force=true. فقط اگه priceTop واقعاً
// عوض شده باشه آبجکت‌ها دست می‌خورن.
uint   g_swVertLastMs  = 0;
double g_swVertLastTop = 0;
void UpdateSessionWindowsVertical(bool force=false)
{
   if(!g_swOn || g_swObjCount<=0) return;
   uint nowMs = GetTickCount();
   if(!force && nowMs - g_swVertLastMs < 3000) return;
   g_swVertLastMs = nowMs;
   // v95: اگه کاربر بیشتر از مرز فعلی به عقب اسکرول کرده (و رویداد CHART_CHANGE به‌خاطر throttle ۱ثانیه‌ای
   // گم شده)، خطوط قدیمی‌تر رو دوباره بساز
   if(g_swCullTime > 0)
   {
      int fv = (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR);
      if(fv >= 0 && fv < Bars)
      {
         datetime lt = iTime(Symbol(), Period(), fv);
         if(lt > 0 && lt < g_swCullTime) { BuildSessionWindows(); return; }
      }
   }
   RM_NewsUpdateVertical();  // v105
   double priceTop, priceBot;
   GetSessionWindowPriceRange(priceTop, priceBot);
   if(!force && priceTop == g_swVertLastTop) return;
   g_swVertLastTop = priceTop;
   for(int i=0; i<g_swObjCount; i++)
   {
      if(ObjectFind(0,g_swLblNames[i])>=0)
         ObjectSetDouble(0,g_swLblNames[i],OBJPROP_PRICE, priceTop);
   }
}

void SaveSessionWindowsState()
{
   GlobalVariableSet(GV_SW_ON, g_swOn ? 1.0 : 0.0);
   GlobalVariableSet(GV_SW_MODE, (double)g_swMode);   // v107 (FEAT-061)
}

void LoadSessionWindowsState()
{
   // Clear Key Time objects left on the chart after an unclean shutdown.
   ObjectsDeleteAll(0, SW_BOX_PREFIX);
   ObjectsDeleteAll(0, SW_LBL_PREFIX);
   if(GlobalVariableCheck(GV_SW_ON))
      g_swOn = (GlobalVariableGet(GV_SW_ON) != 0.0);
   // v107 (FEAT-061): نبودنِ GV (کاربرِ قدیمی) = FULL = رفتارِ قبلی
   int savedMode = GlobalVariableCheck(GV_SW_MODE) ? (int)GlobalVariableGet(GV_SW_MODE) : KEYTIME_MODE_FULL;
   g_swMode = (savedMode == KEYTIME_MODE_COMPACT || savedMode == KEYTIME_MODE_WINDOW) ? savedMode : KEYTIME_MODE_FULL;
}

//+------------------------------------------------------------------+
//| v57 (فیچر جدید مستقل): Session Level                               |
//+------------------------------------------------------------------+
// هدف: مرزهای سه سشن (Tokyo/London/New York) روی چارت - همون سبک بصری باکس‌های باریک بالای
// SESSIONS (بالا، v54) که فقط شروع/پایان هر سشن رو نشون می‌ده (بدون خط کف/سقف قیمتی) - از
// GetSessionWindowPriceRange()/GetFiboRRColor() موجود (کاملاً عمومی، ربطی به منطق سشن ندارن)
// دوباره استفاده می‌شه. اما طبق تسک v57، خودِ منطق مرزبندی زمانی (DST/NY->UTC->سرور) از صفر
// بازنویسی شده - v54/SESSIONS منبع معتبری براش نیست، چون BUG-046 نشون داد MT4 آبجکت‌های
// زمان‌محور فراتر از آخرین کندل واقعی (زمانی که هنوز کندلی براش نساخته) رو بدون یه فضای رزرو
// شده‌ی صریح در سمت راست چارت (Chart Shift) درست تخصیص/رندر نمی‌کنه - باکس‌های "امروز" که هنوز
// شروع نشدن (یا باکس فردا، برای رسیدگی به لبه‌ی نیمه‌شب) دقیقاً همین حالتن. راه‌حل زیر
// (SessionLevel_EnsureChartShift) این مشکل رو مستقیماً با تضمین یه فضای خالی کافی سمت راست چارت
// دور می‌زنه، هر بار قبل از ساخت/آپدیت هر باکسی که زمانش از آخرین کندل واقعی جلوتره.
//
// این منطق (توابع SessionLevel_*) طبق تسک عمداً generic/reusable نگه داشته شده - قراره در v58
// (Session-entry tagging) هم مستقیماً صدا زده بشه، پس این‌جا (داخل خود EA، نه یه indicator جدا)
// می‌مونه.
// v107 (FEAT-063): حالتِ نمایشِ SESSION - 0=COMPACT (نوارِ باریکِ پایین، رفتارِ قبلی)، 1=EXPANDED (باکسِ High..Low روی کندل‌ها).
// چرخه با همان دکمه: OFF -> COMPACT -> EXPANDED -> OFF. در GV ذخیره می‌شود؛ نبودنِ GV = COMPACT.
#define  SL_MODE_COMPACT   0
#define  SL_MODE_EXPANDED  1
#define  SL_EXP_BLEND_PCT  30           // v107: درصدِ رنگِ سشن روی بک‌گراند (MT4 آلفا ندارد؛ «شفافیت» = ترکیبِ رنگ با بک‌گراند)
#define  SL_HL_TF          PERIOD_M15   // تایم‌فریمِ محاسبه‌ی High/Low سشن (مستقل از TFِ چارت؛ مثلِ M5ِ SOB در Hub)
int      g_slMode = SL_MODE_COMPACT;
string   GV_SESSLVL_MODE = "H124_SessLvlMode_"+(string)ChartID()+"_" + Symbol();
datetime g_slLastHLBar = 0;             // آخرین کندلِ M15ی که EXPANDED با آن ساخته شد (بازسازی فقط با کندلِ جدید، نه هر تیک)
bool     g_sessLvlOn = false;  // Session Level toggle - dashboard-driven, persisted via GlobalVariable (GV_SESSLVL_ON)
string   GV_SESSLVL_ON = "H124_SessLvlOn_"+(string)ChartID()+"_" + Symbol();
#define  SESSLVL_HISTORY_DAYS 30   // ~1 month تاریخچه برای بک‌تست دستی روی چارت - هم‌راستا با SW_HISTORY_DAYS بالا
#define  SESSLVL_BOX_PREFIX   "RMH124RC_SL_"
#define  SESSLVL_LBL_PREFIX   "RMH124LB_SL_"
// عمداً با پیشوند P (پنل) شروع نمی‌شن - همون دلیل CANDLE_TIMER_OBJ/SW_BOX_PREFIX بالاتر همین
// فایل: اگه پیشوند P داشتن، هر rebuild پنل پاکشون می‌کرد.
string   g_slBoxNames[];
string   g_slLblNames[];
int      g_slLane[];        // v57.2: موازی با آرایه‌های بالا - کدوم لِین عمودی (0/1/2) این باکس رو نشون می‌ده
int      g_slObjCount = 0;

// v78 (بازنویسیِ Session Tools): SessionLevel_IsUSDST/SessionLevel_GetNYDate + کشِ static
// حذف و به ماژولِ مشترکِ RM_SessionTime.mqh منتقل شدند (همان یک منبع که SW و Hub هم استفاده
// می‌کنند - هر سه DST قبلاً منطقاً یکسان بودند، پس ادغام بی‌خطر است). آفستِ سرور حالا پایدار
// است، و چون Session Level سشنِ عبورکننده از نیمه‌شب (Tokyo 20:00->05:00) دارد، فیکسِ
// عبور-از-نیمه‌شبِ ماژول (end<=start -> +86400) آن را درست هندل می‌کند. امضای این wrapper
// هم‌شکلِ قبلی نگه داشته شد تا فراخوان‌ها دست‌نخورده بمانند.
// v107 (FEAT-060): + پارامترِ بازار (پیش‌فرض NY = امضای قبلی). ساعت‌ها = ساعتِ محلیِ همان بازار.
int SessionOpenHour(int market){
   return market==ST_MKT_LONDON?8:9;
}
void SessionLevel_ComputeServerTime(int daysAgo, int nyStartH, int nyStartM, int nyEndH, int nyEndM, datetime &outStart, datetime &outEnd, int mkt = ST_MKT_NY)
{
   if(mkt == ST_MKT_NY) ST_ComputeSessionByDaysAgo(daysAgo, nyStartH, nyStartM, nyEndH, nyEndM, outStart, outEnd);
   else                 ST_ComputeSessionByDaysAgoMkt(daysAgo, mkt, nyStartH, nyStartM, nyEndH, nyEndM, outStart, outEnd);
}

// v58 (Session-entry tagging): مشخص می‌کنه لحظه‌ی ورود یه معامله (زمان سرور - مثلاً
// OrderOpenTime()) توی کدوم سشن واقعی (Tokyo/London/NewYork) بوده - برای تحلیل
// win-rate-per-session در فاز C/D. فقط از SessionLevel_IsUSDST بالا (بدون تغییر) استفاده
// می‌کنه؛ چیزی از ظاهر/منطق بصری Session Level (باکس‌های چارت، v57) اینجا لمس نمی‌شه - این فقط
// یه تابع محاسباتی جدا برای تگ‌گذاریه.
//
// طبق تسک، سه قانون:
//   ۱) همپوشانی: وقتی چند سشن هم‌زمان فعالن، سشنی که دیرتر (جدیدتر) شروع شده ملاک قرار می‌گیره -
//      نه سشنی که زودتر شروع شده.
//   ۲) شکاف: با بازه‌های نهایی v57 (وقت نیویورک: Tokyo 20:00->05:00، London 03:00->12:00،
//      NewYork 09:00->18:00)، یه شکاف ۲ساعته‌ی بدون‌سشن بین بسته‌شدن NY و باز شدن Tokyo وجود
//      داره (18:00->20:00 وقت نیویورک) -> تگ "OUT OF TRADING SESSION".
//   ۳) این صرفاً یه تگ داده‌ایه - بدون هیچ هشدار/رنگ/مسدودکردنی روی داشبورد.
//
// پیاده‌سازی: زمان سرور -> UTC -> وقت نیویورک (دقیقه‌ی روز)، بعد عضویت در هر سه بازه (Tokyo با
// رد از نیمه‌شب) چک می‌شه. برای قانون همپوشانی، "چند دقیقه از شروع اسمی هر سشنِ فعال گذشته"
// حساب می‌شه - کمترین فاصله = دیرتر (جدیدتر) شروع شده = همون سشنی که باید برگرده.
// TODO v108 (FEAT-060 Phase B): این تگ هنوز مرزهای NY-محورِ v57 را دارد (Tokyo 20:00-05:00 NY، London 03:00-12:00 NY) و با باکس‌های
// market-aware جدید (Tokyo 00-09 UTC، London 08-17 London) یکی نیست. عمداً در v107 دست نخورد؛ ردیف‌های قدیمیِ CSV هرگز بازنویسی نمی‌شوند.
string SessionLevel_TagForTime(datetime serverTime)
{
   // v78: آفستِ خامِ TimeCurrent()-TimeGMT() (که در سکوتِ تیک drift می‌کرد) با آفستِ
   // پایدارِ ماژول جایگزین شد؛ SessionLevel_IsUSDST هم -> ST_IsUSDST.
   int serverOffsetSec = ST_ServerOffsetSec();
   datetime utcTime = serverTime - serverOffsetSec;
   bool dst = ST_IsUSDST(utcTime);
   int nyOffsetSec = dst ? (-4*3600) : (-5*3600);
   datetime nyTime = utcTime + nyOffsetSec;

   int nyMinutes = TimeHour(nyTime)*60 + TimeMinute(nyTime);

   // بازه‌های نهایی v57 (وقت نیویورک، به دقیقه از نیمه‌شب): Tokyo 20:00->05:00 (1200->300، رد از
   // نیمه‌شب)، London 03:00->12:00 (180->720)، NewYork 09:00->18:00 (540->1080).
   bool inTokyo  = (nyMinutes>=1200 || nyMinutes<300);
   bool inLondon = (nyMinutes>=180  && nyMinutes<720);
   bool inNY     = (nyMinutes>=540  && nyMinutes<1080);

   if(!inTokyo && !inLondon && !inNY)
      return "OUT OF TRADING SESSION"; // شکاف ۱۸:۰۰->۲۰:۰۰ وقت نیویورک (سیدنی کم‌حجم)

   // چند دقیقه از شروع اسمی هر سشنِ فعال گذشته - غیرفعال‌ها یه مقدار خیلی بزرگ می‌گیرن که هیچ‌وقت
   // برنده‌ی مقایسه‌ی زیر نشن.
   int elapsedTokyo  = inTokyo  ? (((nyMinutes-1200)%1440+1440)%1440) : 999999;
   int elapsedLondon = inLondon ? (((nyMinutes-180) %1440+1440)%1440) : 999999;
   int elapsedNY     = inNY     ? (((nyMinutes-540) %1440+1440)%1440) : 999999;

   if(elapsedNY<=elapsedLondon && elapsedNY<=elapsedTokyo) return "NewYork";
   if(elapsedLondon<=elapsedTokyo)                         return "London";
   return "Tokyo";
}

void SessionLevel_RemoveWindows()
{
   nextSessionDay=31;
   for(int i=0; i<g_slObjCount; i++)
   {
      ObjectDelete(0, g_slBoxNames[i]);
      ObjectDelete(0, g_slLblNames[i]);
   }
   g_slObjCount = 0;
   ArrayResize(g_slBoxNames, 0);
   ArrayResize(g_slLblNames, 0);
   ArrayResize(g_slLane, 0);
}

// v57.2 (فیدبک Mahmoud - همپوشانی): سه بازه (Tokyo/London/NewYork) روی هم افتاده بودن، چون هر سه
// از یه لنگر ارتفاع مشترک استفاده می‌کردن - در حالی که این سه بازه از نظر زمانی خودشون با هم
// همپوشانی دارن (London هم با Tokyo هم با NewYork تداخل ساعتی داره)، پس اگه همزمان روی چارت
// دیده بشن باید هرکدوم روی یه "لِین" عمودی جدا بشینن. lane=0 نزدیک‌ترین به Key Time (پایین‌ترین)،
// lane=2 بالاترین. فاصله‌ی هر لِین از لِین بعدی = boxHPx (6) + یه گپ کوچک (2px) بین خودِ سه بازه -
// جدا از گپ بزرگ‌تر (4px) که lane=0 رو از باکس Key Time جدا نگه می‌داره.
void GetSessionLevelPriceRange(int lane, double &priceTop, double &priceBot)
{
   int chartH      = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
   int xPix        = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS) / 2;
   int boxHPx      = 6;
   int laneGapPx   = 2;   // فاصله‌ی بین خودِ سه لِین Session Level
   int keyTimeGapPx= 14;   // v57.4 (فیدبک Mahmoud): از 4 به 14 افزایش یافت - لیبل متنی Key Time (ANCHOR_LOWER) بالای باکسش رندر می‌شه، پس گپ قبلی (4px) برای عبور از زیر فونتش کافی نبود و باهاش تداخل بصری داشت
   int marginBotPx = 20 + BottomInset() + keyTimeGapPx + lane*(boxHPx+laneGapPx);  // lane0=34, lane1=42, lane2=50

   int subWinBot = -1, subWinTop = -1;
   datetime tDummy = 0;
   bool okBot = ChartXYToTimePrice(0, xPix, chartH-marginBotPx,        subWinBot, tDummy, priceBot);
   bool okTop = ChartXYToTimePrice(0, xPix, chartH-marginBotPx-boxHPx, subWinTop, tDummy, priceTop);

   if(!okBot || !okTop || subWinBot!=0 || subWinTop!=0)
   {
      double pMax = WindowPriceMax(0);
      double pMin = WindowPriceMin(0);
      double range = pMax - pMin;
      if(range <= 0) { priceTop = Bid; priceBot = Bid; return; }
      double laneStep = 0.01;  // یه پله‌ی درصدی کوچیک بین لِین‌ها، فقط برای fallback (وقتی تبدیل pixel->price شکست بخوره)
      priceBot = pMin + range*(0.06 + lane*laneStep);
      priceTop = pMin + range*(0.07 + lane*laneStep);
   }
}

// v57.2: کدوم لِین عمودی (0/1/2) به هر لیبل سشن اختصاص داره - NewYork پایین‌ترین (نزدیک‌ترین به
// Key Time)، بعد London، بعد Tokyo بالاترین. ترتیب دلخواهه (فقط باید ثابت/بدون تداخل باشه).
int SessionLevel_LaneForLabel(string label)
{
   if(label=="Tokyo")  return 2;
   if(label=="London") return 1;
   return 0;  // NewYork (یا هر لیبل ناشناخته‌ی دیگه، ایمن)
}

// v107 (FEAT-063): High/Low واقعیِ بازه‌ی [t1,t2) (تا «الان» اگر سشن هنوز تمام نشده) از کندل‌های SL_HL_TF.
// false = سشن هنوز شروع نشده / دیتای تاریخچه کافی نیست -> باکس ساخته نمی‌شود (مثلِ گاردِ M5ِ Hub).
bool SessionLevel_GetHL(datetime t1, datetime t2, double &hi, double &lo)
{
   datetime nowT = TimeCurrent();
   if(t1 >= nowT) return(false);
   int bars = iBars(Symbol(), SL_HL_TF);
   if(bars <= 0) return(false);
   if(iTime(Symbol(), SL_HL_TF, bars - 1) > t1) return(false);
   datetime tEnd = (t2 < nowT) ? t2 : nowT;
   int sOld = iBarShift(Symbol(), SL_HL_TF, t1, false);       // اندیسِ بزرگ‌تر = قدیمی‌تر
   int sNew = iBarShift(Symbol(), SL_HL_TF, tEnd - 1, false);
   if(sOld < 0 || sNew < 0) return(false);
   if(sOld > sNew && iTime(Symbol(), SL_HL_TF, sOld) < t1) sOld--;   // کندلِ قبل از شروع (شکافِ بازار) حساب نشود
   if(sOld < sNew) return(false);
   int cnt = sOld - sNew + 1;
   int ih = iHighest(Symbol(), SL_HL_TF, MODE_HIGH, cnt, sNew);
   int il = iLowest (Symbol(), SL_HL_TF, MODE_LOW,  cnt, sNew);
   if(ih < 0 || il < 0) return(false);
   hi = iHigh(Symbol(), SL_HL_TF, ih);
   lo = iLow (Symbol(), SL_HL_TF, il);
   return(hi > lo);
}

// رنگِ EXPANDED: توکیو زرد، لندن سبز، نیویورک آبی - ترکیب‌شده با بک‌گراندِ چارت (باکس پشتِ کندل‌هاست).
color SessionLevel_ExpandedColor(string label, bool forText)
{
   color base = (label=="Tokyo") ? clrYellow : ((label=="London") ? clrLimeGreen : clrDodgerBlue);
   if(forText) return(base);
   color bg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   int bR=(int)(bg&0xFF), bG=(int)((bg>>8)&0xFF), bB=(int)((bg>>16)&0xFF);
   int fR=(int)(base&0xFF), fG=(int)((base>>8)&0xFF), fB=(int)((base>>16)&0xFF);
   int r = bR + (int)((fR-bR)*SL_EXP_BLEND_PCT/100.0);
   int g = bG + (int)((fG-bG)*SL_EXP_BLEND_PCT/100.0);
   int b = bB + (int)((fB-bB)*SL_EXP_BLEND_PCT/100.0);
   return((color)(r | (g<<8) | (b<<16)));
}

// daysAgo می‌تونه منفی باشه (روز آینده) - ببین SessionLevel_GetNYDate بالا.
datetime g_slCullTime = 0;  // v95: مرز چپ ساخت باکس‌های Session Level (۰ = بدون محدودیت)
void SessionLevel_BuildOneBox(int daysAgo, string label, int sh, int sm, int eh, int em, color c, int mkt = ST_MKT_NY)
{
   datetime t1, t2;
   SessionLevel_ComputeServerTime(daysAgo, sh, sm, eh, em, t1, t2, mkt);   // v107: بازارِ لنگر
   if(g_slCullTime > 0 && t2 < g_slCullTime) return;  // v95 (BUG-059): باکس‌های کاملاً چپِ ناحیه‌ی دیده‌شده ساخته نمی‌شن
   if(g_slMode == SL_MODE_EXPANDED) { SessionLevel_BuildOneBoxExpanded(daysAgo, label, t1, t2); return; }   // v107 (FEAT-063)
   SessionLevel_EnsureChartShift(t2);  // BUG-046 fix - قبل از ساخت/آپدیت هر آبجکتی که ممکنه فراتر از Time[0] باشه

   string boxName = SESSLVL_BOX_PREFIX + label + "_" + IntegerToString(daysAgo);
   string lblName = SESSLVL_LBL_PREFIX + label + "_" + IntegerToString(daysAgo);

   int lane = SessionLevel_LaneForLabel(label);  // v57.2: هر سشن لِین عمودی خودش رو داره - بدون قاطی با بقیه
   double priceTop, priceBot;
   GetSessionLevelPriceRange(lane, priceTop, priceBot);

   if(ObjectFind(0,boxName)<0) ObjectCreate(0,boxName,OBJ_RECTANGLE,0,t1,priceBot,t2,priceTop);
   ObjectSetInteger(0,boxName,OBJPROP_TIME1,  t1);
   ObjectSetInteger(0,boxName,OBJPROP_TIME2,  t2);
   ObjectSetDouble (0,boxName,OBJPROP_PRICE1, priceBot);
   ObjectSetDouble (0,boxName,OBJPROP_PRICE2, priceTop);
   ObjectSetInteger(0,boxName,OBJPROP_COLOR,  c);
   ObjectSetInteger(0,boxName,OBJPROP_FILL,   true);
   ObjectSetInteger(0,boxName,OBJPROP_BACK,   true);
   ObjectSetInteger(0,boxName,OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0,boxName,OBJPROP_WIDTH,  1);
   ObjectSetInteger(0,boxName,OBJPROP_STYLE,  STYLE_SOLID);

   datetime tMid = t1 + (t2-t1)/2;
   if(ObjectFind(0,lblName)<0) ObjectCreate(0,lblName,OBJ_TEXT,0,tMid,priceTop);
   ObjectSetInteger(0,lblName,OBJPROP_TIME,  tMid);
   ObjectSetDouble (0,lblName,OBJPROP_PRICE, priceTop);
   ObjectSetString (0,lblName,OBJPROP_TEXT,  label);
   ObjectSetInteger(0,lblName,OBJPROP_COLOR, c);
   ObjectSetInteger(0,lblName,OBJPROP_FONTSIZE, 7);
   ObjectSetString (0,lblName,OBJPROP_FONT,  "Arial Bold");
   ObjectSetInteger(0,lblName,OBJPROP_ANCHOR, ANCHOR_LOWER);
   ObjectSetInteger(0,lblName,OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0,lblName,OBJPROP_BACK,   false);

   ArrayResize(g_slBoxNames, g_slObjCount+1,64);
   ArrayResize(g_slLblNames, g_slObjCount+1,64);
   ArrayResize(g_slLane,     g_slObjCount+1,64);
   g_slBoxNames[g_slObjCount] = boxName;
   g_slLblNames[g_slObjCount] = lblName;
   g_slLane[g_slObjCount]     = lane;
   g_slObjCount++;
}

// v107 (FEAT-063): حالتِ EXPANDED - باکسِ پرِ High..Low سشن روی چارت (پشتِ کندل‌ها)، رنگِ هر سشن جدا. اسمِ آبجکت‌ها و
// آرایه‌های ردیابی همان قبلی؛ lane=-1 یعنی «قیمتِ ثابت» (UpdateVertical دستش نمی‌زند).
void SessionLevel_BuildOneBoxExpanded(int daysAgo, string label, datetime t1, datetime t2)
{
   double hi, lo;
   if(!SessionLevel_GetHL(t1, t2, hi, lo)) return;
   SessionLevel_EnsureChartShift(t2);
   string boxName = SESSLVL_BOX_PREFIX + label + "_" + IntegerToString(daysAgo);
   string lblName = SESSLVL_LBL_PREFIX + label + "_" + IntegerToString(daysAgo);
   color  cBox = SessionLevel_ExpandedColor(label, false);
   color  cTxt = SessionLevel_ExpandedColor(label, true);

   if(ObjectFind(0,boxName)<0) ObjectCreate(0,boxName,OBJ_RECTANGLE,0,t1,lo,t2,hi);
   ObjectSetInteger(0,boxName,OBJPROP_TIME1,  t1);
   ObjectSetInteger(0,boxName,OBJPROP_TIME2,  t2);
   ObjectSetDouble (0,boxName,OBJPROP_PRICE1, lo);
   ObjectSetDouble (0,boxName,OBJPROP_PRICE2, hi);
   ObjectSetInteger(0,boxName,OBJPROP_COLOR,  cBox);
   ObjectSetInteger(0,boxName,OBJPROP_FILL,   true);
   ObjectSetInteger(0,boxName,OBJPROP_BACK,   true);
   ObjectSetInteger(0,boxName,OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0,boxName,OBJPROP_WIDTH,  1);
   ObjectSetInteger(0,boxName,OBJPROP_STYLE,  STYLE_SOLID);

   datetime tMid = t1 + (t2-t1)/2;
   if(ObjectFind(0,lblName)<0) ObjectCreate(0,lblName,OBJ_TEXT,0,tMid,hi);
   ObjectSetInteger(0,lblName,OBJPROP_TIME,  tMid);
   ObjectSetDouble (0,lblName,OBJPROP_PRICE, hi);
   ObjectSetString (0,lblName,OBJPROP_TEXT,  label);
   ObjectSetInteger(0,lblName,OBJPROP_COLOR, cTxt);
   ObjectSetInteger(0,lblName,OBJPROP_FONTSIZE, 7);
   ObjectSetString (0,lblName,OBJPROP_FONT,  "Arial Bold");
   ObjectSetInteger(0,lblName,OBJPROP_ANCHOR, ANCHOR_LOWER);
   ObjectSetInteger(0,lblName,OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0,lblName,OBJPROP_BACK,   false);

   ArrayResize(g_slBoxNames, g_slObjCount+1,64);
   ArrayResize(g_slLblNames, g_slObjCount+1,64);
   ArrayResize(g_slLane,     g_slObjCount+1,64);
   g_slBoxNames[g_slObjCount] = boxName;
   g_slLblNames[g_slObjCount] = lblName;
   g_slLane[g_slObjCount]     = -1;
   g_slObjCount++;
}

// v57.1 (فیدبک Mahmoud - محدوده‌ها): سه بازه‌ی جدید - Tokyo 20:00->05:00 (از نیمه‌شب رد می‌شه)،
// London 03:00->12:00، New York 09:00->18:00 (همه به وقت نیویورک). daysAgo از -1 (فردا - تا
// سشن‌های هنوز-شروع‌نشده‌ی نزدیک لبه‌ی نیمه‌شب از قبل آماده باشن) تا SESSLVL_HISTORY_DAYS
// (تاریخچه) لوپ می‌زنه - دقیقاً همین "ساخت آبجکت‌های سشن آینده" جاییه که SessionLevel_EnsureChartShift
// بالا لازم می‌شه.
void SessionLevel_BuildWindows()
{
   SessionLevel_RemoveWindows();
   if(!g_sessLvlOn) return;
   g_slCullTime = 0;  // v95 (BUG-059): همون cull چپِ Key Time
   int slFirstVis = (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR);
   if(slFirstVis >= 0 && slFirstVis < Bars)
   {
      datetime slLeftT = iTime(Symbol(), Period(), slFirstVis);
      if(slLeftT > 0) g_slCullTime = slLeftT - 86400;
   }
   // v57.1 (فیدبک Mahmoud - رنگ): از GetFiboMeasureColor() (بر پایه‌ی رنگ بدنه‌ی کندل نزولی،
   // با کنتراست خودکار در برابر بک‌گراند از قبل داخل ResolveFiboLineColor()) استفاده می‌شه - نه
   // GetFiboRRColor() (بولیش) که Key Time استفاده می‌کنه - تا این دو ابزار همیشه رنگ متفاوت داشته
   // باشن، بدون کد جدید برای منطق کنتراست (از قبل موجوده و امتحان‌پس‌داده).
   g_slLastHLBar = iTime(Symbol(), SL_HL_TF, 0);   // v107 (FEAT-063)
   nextSessionDay=-1;
   ChartRedraw();
}

// هر تیک صدا زده می‌شه - فقط موقعیت عمودی رو با بازه‌ی قیمت دیده‌شده هماهنگ می‌کنه، بدون لمس زمان.
// v57.2: سه لِین جدا (نه یه بازه‌ی مشترک) - هر لِین فقط یک‌بار در ابتدای تابع محاسبه می‌شه (نه به
// ازای هر آبجکت)، بعد بر اساس g_slLane[i] هر آبجکت به لِین خودش وصل می‌شه.
uint g_slVertLastMs = 0;  // v95 (BUG-059): همون throttle ۳ثانیه‌ای UpdateSessionWindowsVertical - CHART_CHANGE موقع زوم/اسکرول خودش rebuild می‌کنه
void SessionLevel_UpdateVertical()
{
   if(!g_sessLvlOn || g_slObjCount<=0) return;
   uint nowSlMs = GetTickCount();
   if(nowSlMs - g_slVertLastMs < 3000) return;
   g_slVertLastMs = nowSlMs;
   if(g_slCullTime > 0)  // v95: اگه کاربر بیشتر از مرز فعلی به عقب اسکرول کرده، دوباره بساز
   {
      int slFv = (int)ChartGetInteger(0, CHART_FIRST_VISIBLE_BAR);
      if(slFv >= 0 && slFv < Bars)
      {
         datetime slLt = iTime(Symbol(), Period(), slFv);
         if(slLt > 0 && slLt < g_slCullTime) { SessionLevel_BuildWindows(); return; }
      }
   }
   // v107 (FEAT-063): EXPANDED - باکس‌ها قیمتِ واقعی دارند (نه لِین)؛ فقط وقتی کندلِ M15 جدید آمد (ریسکِ پایین، نه هر تیک)
   // High/Low سشنِ در جریان دوباره ساخته می‌شود. بدونِ تغییرِ کندل هیچ کاری نمی‌کند.
   if(g_slMode == SL_MODE_EXPANDED)
   {
      datetime hlBar = iTime(Symbol(), SL_HL_TF, 0);
      if(hlBar != g_slLastHLBar) SessionLevel_BuildWindows();
      return;
   }
   double laneTop[3] = {0,0,0}, laneBot[3] = {0,0,0};  // v57.3 (فیکس هشدار کامپایلر): مقداردهی اولیه‌ی صریح - GetSessionLevelPriceRange() همیشه هر دو خروجی رو قبل از استفاده پر می‌کنه، ولی کامپایلر بدون این مقداردهی اولیه نمی‌تونه اینو در حلقه‌ی زیر تشخیص بده
   for(int L=0; L<3; L++) GetSessionLevelPriceRange(L, laneTop[L], laneBot[L]);
   static double prevTop=0,prevBot=0,prevLast=0;
   if(prevTop==laneTop[0] && prevBot==laneBot[0] && prevLast==laneTop[2]) return;
   prevTop=laneTop[0]; prevBot=laneBot[0]; prevLast=laneTop[2];
   for(int i=0; i<g_slObjCount; i++)
   {
      int lane = g_slLane[i];
      if(lane<0 || lane>2) lane=0;  // ایمنی - نباید پیش بیاد، ولی fallback بی‌ضرر
      if(ObjectFind(0,g_slBoxNames[i])>=0)
      {
         ObjectSetDouble(0,g_slBoxNames[i],OBJPROP_PRICE1, laneBot[lane]);
         ObjectSetDouble(0,g_slBoxNames[i],OBJPROP_PRICE2, laneTop[lane]);
      }
      if(ObjectFind(0,g_slLblNames[i])>=0)
         ObjectSetDouble(0,g_slLblNames[i],OBJPROP_PRICE, laneTop[lane]);
   }
}

void SessionLevel_SaveState()
{
   GlobalVariableSet(GV_SESSLVL_ON, g_sessLvlOn ? 1.0 : 0.0);
   GlobalVariableSet(GV_SESSLVL_MODE, (double)g_slMode);   // v107 (FEAT-063)
}

void SessionLevel_LoadState()
{
   if(GlobalVariableCheck(GV_SESSLVL_ON))
      g_sessLvlOn = (GlobalVariableGet(GV_SESSLVL_ON) != 0.0);
   // v107 (FEAT-063): نبودنِ GV = COMPACT = رفتارِ قبلی
   g_slMode = (GlobalVariableCheck(GV_SESSLVL_MODE) && (int)GlobalVariableGet(GV_SESSLVL_MODE) == SL_MODE_EXPANDED) ? SL_MODE_EXPANDED : SL_MODE_COMPACT;
}
color DimForButton(color c)
{
   int r = (int)(c & 0xFF);
   int g = (int)((c >> 8) & 0xFF);
   int b = (int)((c >> 16) & 0xFF);
   r = (int)(r*0.55); g = (int)(g*0.55); b = (int)(b*0.55);
   return (color)(r + (g<<8) + (b<<16));
}
color ResolveFiboLineColor(color bodyColor)
{
   color chartBg = (color)ChartGetInteger(0, CHART_COLOR_BACKGROUND);
   double bgLum   = 0.299*(chartBg & 0xFF)   + 0.587*((chartBg >> 8) & 0xFF)   + 0.114*((chartBg >> 16) & 0xFF);
   double bodyLum = 0.299*(bodyColor & 0xFF) + 0.587*((bodyColor >> 8) & 0xFF) + 0.114*((bodyColor >> 16) & 0xFF);
   color lvlColor = bodyColor;
   // نزدیک به بک‌گراند (اختلاف luminance کمتر از ۳۰ از ۲۵۵) یا اصلاً بدون رنگ (clrNONE) -> به
   // جای بدنه، رنگ Wick/Line چارت (که خیلی از تمپلیت‌ها عمداً متفاوت از بدنه نگه می‌دارن) استفاده
   // می‌شه
   bool bodyBlendsIntoBg = (MathAbs(bodyLum - bgLum) < 30) || (bodyColor == clrNONE);
   if(bodyBlendsIntoBg) lvlColor = (color)ChartGetInteger(0, CHART_COLOR_CHART_LINE);
   if(bgLum > 140) lvlColor = DimForButton(lvlColor);
   return lvlColor;
}
color GetSessionLevelBoxColor()
{
   color bodyColor = (color)ChartGetInteger(0, CHART_COLOR_CANDLE_BEAR);
   return ResolveFiboLineColor(bodyColor);
}

void HistorySlice(){
   if(g_fiboArmedRR || g_fiboArmedMeasure) return;
   uint start=GetTickCount();
   while(g_swOn && g_swMode!=KEYTIME_MODE_WINDOW && nextKeyDay<=SW_HISTORY_DAYS){
      int daysAgo=nextKeyDay++;
      for(int i=0; i<KEYTIME_LINE_COUNT; i++)
      {
         int h, m, dayOffset, mkt; bool isMain;
         KeyTime_GetLine(i, h, m, isMain, dayOffset, mkt);
         if(g_swMode == KEYTIME_MODE_COMPACT && !isMain) continue;   // v107 (FEAT-061): COMPACT = فقط خطوطِ اصلی
         color c = GetKeyTimeLineColor(isMain);
         // dayOffset=1 -> این خط به روز تقویمی نیویورکِ قبل از daysAgo جاری تعلق داره (سشن عصر که
         // از شب قبل شروع می‌شه) - ST_GetNYCalendarDate(daysAgo+1,...) دقیقاً همون یک روز عقب‌تره.
         BuildOneKeyTimeLine(daysAgo+dayOffset, i, h, m, isMain, c, mkt, dayOffset);   // v107: + بازارِ لنگر
      }

      if(GetTickCount()-start>=6) return;
   }
   while(g_sessLvlOn && nextSessionDay<=SESSLVL_HISTORY_DAYS){
      int daysAgo=nextSessionDay++;
      color boxColor=GetSessionLevelBoxColor();
      SessionLevel_BuildOneBox(daysAgo, "Tokyo",    SessionOpenHour(ST_MKT_TOKYO),0, 18,0, boxColor, ST_MKT_TOKYO);
      SessionLevel_BuildOneBox(daysAgo, "London",   SessionOpenHour(ST_MKT_LONDON),0, 17,0, boxColor, ST_MKT_LONDON);
      SessionLevel_BuildOneBox(daysAgo, "NewYork",  SessionOpenHour(ST_MKT_NY),0, 18,0, boxColor, ST_MKT_NY);

      if(GetTickCount()-start>=6) return;
   }
}

void RefreshLevelAnchors(){
   if(!g_hlDailyOn && !g_hlWeeklyOn && !g_hlMonthlyOn) return;
   int win=0;datetime t;double p;
   bool left=ToolsLabelAnchorLeft();
   if(!ChartXYToTimePrice(0,left?8:hubWidth-8,0,win,t,p)) return;
   string names[8]={HL_LBL_D1HIGH,HL_LBL_D1LOW,HL_LBL_D1OPEN,HL_LBL_D1CLOSE,
                    HL_LBL_W1HIGH,HL_LBL_W1LOW,HL_LBL_MN1HIGH,HL_LBL_MN1LOW};
   for(int i=0;i<8;i++){
      if((i<4 && !g_hlDailyOn) || (i>=4 && i<6 && !g_hlWeeklyOn) || (i>=6 && !g_hlMonthlyOn)) continue;
      if(ObjectFind(0,names[i])==0 && ObjectGetInteger(0,names[i],OBJPROP_TIME)!=t)
         ObjectSetInteger(0,names[i],OBJPROP_TIME,t);
   }
}
