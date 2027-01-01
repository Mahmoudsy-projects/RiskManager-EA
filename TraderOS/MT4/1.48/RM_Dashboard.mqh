//+------------------------------------------------------------------+
//| RM_Dashboard.mqh                                                  |
//| Risk Manager EA - Dashboard (Architecture Refactor, R2)            |
//| استخراج‌شده از RiskManager_EA_v45_R1.mq4 - شامل BuildPanel و همه‌ی   |
//| توابع رسم/آپدیت پنل (نه ابزارهای روی چارت مثل H/L یا Trailing).    |
//| صرفاً جابه‌جایی کد، بدون هیچ تغییر مقدار/رفتار (Golden Rule فاز R2).|
//+------------------------------------------------------------------+

// === Panel layout constants (v28/v32) - scaled once per session by ApplyLayoutScale() ===

// panel dimensions - v28 (Dashboard Visual Polish Part 1, Change 1): panel widened 145->210 and
// every row given more breathing room so font sizes could meaningfully increase (v27's compaction
// made text too small/cramped, per Mahmoud's screenshot). All geometry below is derived from named
// constants and a running layout cursor in BuildPanel()/ComputeBodyH() instead of one-off
// magic-number y-offsets, so FULL/COMPACT and the collapsible drawers stay in sync automatically -
// this replaces v27's BH/BH_COMPACT/BH_PERF_OPEN_EXTRA/BH_TOOLS_OPEN_EXTRA constant scheme.
// v32 (Global Layout Scaling): every one of these was a fixed #define literal through v31. They're
// now global variables computed once by ApplyLayoutScale() (called from OnInit(), before the first
// BuildPanel()) from the LayoutScale input - same names, same meaning, just no longer compile-time
// constants, so a single multiplier can scale all of them together. CW stays a macro (PW/MX are
// still plain arithmetic wherever it expands, just against variables now instead of literals).
int PW, TH, MX, GP;
#define CW   (PW-2*MX)  // body content width

// v28 (Change 3): true single merged background behind Status + Open Risk + Floating (3 lines,
// one shared RectC instead of v27's three adjacent BG_STATUS/BG_OPEN/BG_FDD boxes)
int ALERT_H;
int STATBOX_H, INFOBOX_H;   // v110 P2
// v110 P4h: Utility در تم Mono باکس آمار ۳ ستونه (RISK / OPEN / FLOAT) دارد - مطابق ماکاپ V5/V6
bool RM_UtilCompact() { return (g_themeId==RM_THEME_MONO && g_dashboardMode==DASH_UTILITY); }
int  RM_InfoBoxH()    { return RM_UtilCompact() ? SC(40) : INFOBOX_H; }
int  RM_AlertTotalH() { return STATBOX_H + GP + RM_InfoBoxH(); }
string g_statusSub = "";   // v110 P4d: خط دوم اعلان کولداون
int g_cdSegM = 0, g_cdSegB = 0;   // v110 P3: تعداد پله‌های کولداون    // v28 revision 2: 70->56 - still had room to condense per feedback
int STATUS_H;   // status sub-area - v28 revision 2: 30->24
int SUBROW_H;   // Open Risk / Floating sub-rows - v28 revision 2: 20->16

int RISKRR_H;   // Full Risk / RR row
int SCALEIN_H;  // v90 (FEAT-044): Scale-in row - thin full-width row above MARKET/PENDING

int MP_H;       // v28 (Change 4, revised): MARKET ORDER/PENDING ORDER made taller than
                 // surrounding rows - grown further (44->56) to fit the stacked 2-line
                 // bold "MARKET"/"ORDER" labels from the revision round

int ACT_H;      // BE/Half Close, Full Close/Trailing rows (FULL mode)
int CD_H;       // Mkt CD / Beh CD row

int PERF_HDR_H;   // v28 (Change 5): "Performance" header/toggle button
int PERF_ROW_H;   // each Daily/Weekly/Monthly line inside the merged box
int PERF_BOX_PAD; // top/bottom padding inside the merged Performance box
int PERF_ROW_FONT; // v28 revision (bugfix): fixed shared font size for all 3 Performance
                           // rows - previously each row auto-sized independently off its own text
                           // length, which made "Monthly P/L" (a few chars longer) render smaller
                           // than "Daily P/L"/"Weekly P/L" for no functional reason
// v36 (Change 1 revision - Mahmoud feedback): فونت ثابت برای همه‌ی حساب‌ها کار نمی‌کنه - یه حساب
// با اعداد ۱ رقمی (RB +0.0) زیادی ریز می‌شه، حساب دیگه‌ای با اعداد ۴-۵ رقمی (RB +14056.3) سرریز
// می‌کنه. این دو آرایه طول متن واقعی هر ردیف (Daily/Weekly/Monthly) رو نگه می‌دارن تا فونت هر بار
// بر اساس بلندترین متنِ همون لحظه محاسبه بشه - ولی هر سه ردیف همیشه از یه فونت مشترک استفاده
// می‌کنن (همون قانون قدیمی PERF_ROW_FONT که نذاشت ردیف‌ها مستقل از هم اندازه بگیرن و از تراز خارج بشن).
int g_perfPctLen[3]; // index 0=Daily,1=Weekly,2=Monthly - طول متن ستون % (یا کل متن قفل DD)
int g_perfRbLen[3];  // همون برای ستون R/RB

int PERF_MONO_FONT; // v36 (Change 1 bugfix): the padded Consolas text used for column alignment
                     // is wider per character than the old proportional Arial text was, so reusing
                     // PERF_ROW_FONT (8) overflowed the row boxes badly (Mahmoud's screenshot -
                     // text spilling past both edges and overlapping the neighboring column).
                     // v36 revision: no longer applied directly - kept only as the absolute floor
                     // BestFitMonoFont() falls back to when even the smallest candidate overflows.

int TOOLS_HDR_H;  // "Tools" drawer header (unchanged behavior from v26/v27)
int TOOLS_ROW_H;  // Candle Timer row inside the drawer (also reused for every v33 Tools row - all
                   // rows in the drawer are the same height)

// v35 (Utility Phase A, Part 2): "Trading Reports" drawer geometry - header (same shape as
// TOOLS_HDR_H/BTN_PERF), a 3-way Daily/Weekly/Monthly tab row, and a merged stats box holding
// REPORTS_ROW_COUNT rows of two metrics each (six metrics total, same "two labels per row" split
// BuildPanel() already uses for the Performance box).
int REPORTS_HDR_H;   // "Trading Reports" drawer header
int REPORTS_TAB_H;   // Daily/Weekly/Monthly tab row
int REPORTS_ROW_H;   // each metric row inside the merged stats box
int REPORTS_BOX_PAD; // top/bottom padding inside the merged stats box
int REPORTS_ROW_FONT; // fixed shared font size for all metric rows - same reasoning as PERF_ROW_FONT


// === Panel build / hit-test / integrity ===


// MT4 object dimensions are pixels. Point sizes already include Windows DPI.
int dashboardDpi=96, dashboardW=0, dashboardH=0;
int dashboardX=0, dashboardY=0;

int DisplayDpi()
{
   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   return (dpi>=72 && dpi<=480) ? dpi : 96;
}

int SCF(int sz)
{
   return MathMax(1,(int)MathRound(sz*g_layoutScale*96.0/dashboardDpi));
}

// Negative tenths of a point match OBJPROP_FONTSIZE on Windows.
int FitPoints(string txt,string face,int points,int w,int h)
{
   if(txt=="") return points;
   for(int pt=points; pt>1; --pt)
   {
      uint tw=0, th=0;
      if(TextSetFont(face,-10*pt) && TextGetSize(txt,tw,th) && tw>0 && th>0)
      {
         if((int)tw<=w && (int)th<=h) return pt;
      }
      else
      {
         double em=pt*dashboardDpi/72.0;
         if(StringLen(txt)*em*0.75<=w && em*1.4<=h) return pt;
      }
   }
   return 1;
}

// Remember the cell, since OBJ_LABEL exposes text bounds only after rendering.
struct DashboardCell { string name,lastText,lastFace; int width,height,size; };
DashboardCell cells[64];
int cellCount=0;

void FitCell(string name,string txt)
{
   for(int i=0;i<cellCount;i++)
   {
      if(cells[i].name!=name) continue;
      string face=ObjectGetString(0,name,OBJPROP_FONT);
      if(cells[i].lastText==txt && cells[i].lastFace==face) return;
      cells[i].lastText=txt;
      cells[i].lastFace=face;
      int pt=FitPoints(txt,face,SCF(cells[i].size),cells[i].width-SC(6),cells[i].height);
      ObjectSetInteger(0,name,OBJPROP_FONTSIZE,pt);
      return;
   }
}

// Pick one layout for both metrics on rebuild, so changing P/L never moves the titles.
enum MetricLayout { METRIC_FULL, METRIC_SHORT, METRIC_STACK };
MetricLayout barMetrics=METRIC_FULL;
string MetricText(string full,string shortTitle,string values)
{
   if(barMetrics==METRIC_FULL) return full;
   return barMetrics==METRIC_SHORT ? shortTitle+" "+values : values;
}

void ApplyLayoutScale(double limit=10.0)
{
   dashboardDpi=DisplayDpi();
   g_layoutScale=MathMin(limit,LayoutScale*dashboardDpi/9600.0);

   // v110 P2: 220px wide; titlebar = title row (30) + tab row (28)
   PW = SC(220); TH = SC(62); MX = (DashTheme==THEME_MONO) ? SC(10) : SC(5); GP = SC(5);

   STATUS_H = SC(24);
   SUBROW_H = SC(16);
   // v43 (Item 4): margin/gap = SC(3); ALERT_H grown from the old exact-fit SC(56) to
   // STATUS_H+2*SUBROW_H+4*ALERT_PAD so there's room for an equal top margin, equal gap between
   // Status/Open-Risk, equal gap between Open-Risk/Floating, and equal bottom margin (see
   // BuildPanel() for the actual line placement using this).
   ALERT_PAD = SC(3);
   STATBOX_H = SC(34);   // v110 P2: notification box 34px, two lines (L_STATUS + L_STATUS2)
   INFOBOX_H = SUBROW_H*3 + ALERT_PAD*4;
   ALERT_H  = STATBOX_H + GP + INFOBOX_H;  // v99 (FEAT-045): یک ردیف جدید L_RISKINFO (درصد ریسک + حالت) بین Status و Open Risk

   RISKRR_H = SC(30);
   SCALEIN_H = SC(28);   // v90 (FEAT-044)
   MP_H     = SC(56);

   ACT_H = SC(30);
   CD_H  = SC(54);   // v110 P2: prominent cooldown block

   PERF_HDR_H    = SC(26);
   PERF_ROW_H    = SC(22);
   PERF_BOX_PAD  = SC(4);
   PERF_ROW_FONT = SCF(8);
   PERF_MONO_FONT = 6;

   TOOLS_HDR_H = SC(26);
   TOOLS_ROW_H = SC(26);

   // v35 (Utility Phase A, Part 2): Trading Reports drawer
   REPORTS_HDR_H   = SC(26);
   REPORTS_TAB_H   = SC(22);
   REPORTS_ROW_H   = SC(20);
   REPORTS_BOX_PAD = SC(4);
   REPORTS_ROW_FONT = 8;

   CLOSE_GRID_ROW_H = SC(30);
   CLOSE_GRID_GAP   = SC(5);
}


// v34 (BUG-033): MT4's manual "Delete All Objects" removes every chart object, including the
// dashboard panel's own objects - there is no true object "lock" that survives it (OBJPROP_SELECTABLE
// only affects mouse interaction with the object, not Delete-All). Self-healing check instead: once
// per second (reusing this existing 1Hz OnTimer(), no second timer added), verify that the titlebar
// background - the very first object BuildPanel() creates, and the only one guaranteed to exist
// regardless of Trading/Utility mode OR minimized state - still exists via ObjectFind(). If it's
// missing, immediately call BuildPanel() to fully reconstruct the dashboard (BuildPanel() already
// refreshes every display at the end of a rebuild, so nothing else needs to be called here). Applies
// equally to both Trading and Utility, since both go through the same BuildPanel(). The trader should
// see at most a sub-second flash, never a permanently broken/missing panel.
void CheckPanelIntegrity()
{
   if(ObjectFind(0, P+"TITLEBAR") < 0 || dashboardDpi!=DisplayDpi() ||
      dashboardW!=ChartGetInteger(0,CHART_WIDTH_IN_PIXELS) ||
      dashboardH!=ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS,0))
   {
      BuildPanel();
      UpdateCooldownDisplay();
      UpdateSystemStatus();
   }
}


void StartButtonFlash(string objName, color flashColor, uint &deadline)
{
   if(ObjectFind(0, objName) < 0) return;  // Minimized یا COMPACT/FULL دیگه‌ای که این دکمه توش نیست
   BtnBg(objName, flashColor);
   deadline = GetTickCount() + BTN_FLASH_MS;
   ChartRedraw();
}


// v30 (Button Click Feedback - Part 1): هر ثانیه (از OnTimer) صدا زده می‌شه - هر سه دکمه رو مستقل
// چک می‌کنه و هر کدوم که ددلاینش رسیده باشه رو به رنگ خاکستری پیش‌فرض برمی‌گردونه و غیرفعالش می‌کنه
// (deadline=0). تفریق uint با کست به int به‌جای مقایسه‌ی مستقیم، تا سرریز GetTickCount() (که هر
// ~49.7 روز اتفاق می‌افته) باعث محاسبه‌ی غلط نشه.
void CheckButtonFlashExpiry()
{
   uint now = GetTickCount();
   if(g_beFlashEnd != 0 && (int)(now - g_beFlashEnd) >= 0)
   {
      if(ObjectFind(0,P+"BTN_BE")>=0) BtnBg(P+"BTN_BE", CLR_BTN_DEFAULT);
      g_beFlashEnd = 0;
      ChartRedraw();
   }
   if(g_halfFlashEnd != 0 && (int)(now - g_halfFlashEnd) >= 0)
   {
      if(ObjectFind(0,P+"BTN_HALF")>=0) BtnBg(P+"BTN_HALF", CLR_BTN_DEFAULT);
      g_halfFlashEnd = 0;
      ChartRedraw();
   }
   if(g_fullFlashEnd != 0 && (int)(now - g_fullFlashEnd) >= 0)
   {
      if(ObjectFind(0,P+"BTN_FULL")>=0) BtnBg(P+"BTN_FULL", CLR_BTN_DEFAULT);
      g_fullFlashEnd = 0;
      ChartRedraw();
   }
   // v60 (EXPORT CSV Feedback): همون الگوی سه بلوک بالا - بعد از ۵ ثانیه به CLR_BTN_DEFAULT برمی‌گرده
   if(g_exportFlashEnd != 0 && (int)(now - g_exportFlashEnd) >= 0)
   {
      if(ObjectFind(0,P+"BTN_EXPORTCSV")>=0) BtnBg(P+"BTN_EXPORTCSV", CLR_BTN_DEFAULT);
      g_exportFlashEnd = 0;
      ChartRedraw();
   }
   // v42 (Punch List, Item 1.3): R/R and Measure Move are now "arm, then click the chart" tools
   // (see the g_fiboArmed* globals above) - if the trader arms one but doesn't finish clicking
   // both chart points within FIBO_ARM_MS, auto-disarm back to grey so the button never gets
   // stuck colored and the next click always starts a clean, fresh placement.
   if((g_fiboArmedRR || g_fiboArmedMeasure) && g_fiboArmDeadline != 0 && (int)(now - g_fiboArmDeadline) >= 0)
   {
      CancelFiboArm();
      SetStatus("Cancelled - timed out", TH_ORANGE);
      ChartRedraw();
   }
}


//+------------------------------------------------------------------+
bool IsOnPanel(int x, int y)
{
   // v28: now delegates to ComputeBodyH() (declared just above BuildPanel()) instead of
   // duplicating the height formula - keeps this in sync automatically with FULL/COMPACT, the
   // Performance/Tools drawers, AND the Close submenu's reserved COMPACT-mode space (Change 6),
   // so clicks on any of those always register as "on panel" instead of being misrouted as chart clicks.
   int bodyH = ComputeBodyH();
   int h = g_minimized ? TH : TH+bodyH;
   return CompactHit(x,y) || (x>=dashboardX && x<=dashboardX+PW && y>=dashboardY && y<=dashboardY+h);
}


// v27 (Change 1): Floating P/L moved into the merged Open Risk/Floating alert box under Status -
// that box now exists in BOTH dashboard modes (previously FULL-only), so the early-return for
// COMPACT is removed. Color logic (text color 4-way + background exceeded-threshold tint) is
// byte-for-byte the same as v26, just writing to the repositioned L_FDD/BG_FDD objects.
void UpdateFloatingDisplay()
{
   double floatPct = GetFloatingPLPercent();
   // v29 (Part 3): 4-way green/white/yellow/red replaced with the panel-wide grey/orange/red
   // 3-state rule - Floating P/L has a real forbidden zone (the emergency-close threshold).
   color c;
   if(floatPct <= -InpMaxFloatingDDPercent)                 c = CLR_BREACHED;
   else if(floatPct <= -InpMaxFloatingDDPercent*WARN_RATIO) c = CLR_APPROACHING;
   else                                                     c = CLR_NEUTRAL;
   string fddTxt = "Floating: "+DoubleToStr(floatPct,2)+"% / "+DoubleToStr(MathAbs(InpMaxFloatingDDPercent),2)+"%";   // v102: مثل Open Risk (فعلی / سقف)
   SetLbl(P+"L_FDD",MetricText(fddTxt,"Float",DoubleToStr(floatPct,2)+"%/"+DoubleToStr(MathAbs(InpMaxFloatingDDPercent),2)+"%"),c);
   if(ObjectFind(0,P+"U_FDD_V")>=0) SetLbl(P+"U_FDD_V", DoubleToStr(floatPct,2)+"%", c);   // v110 P4h
   // v28 (Change 3): the dedicated BG_FDD background no longer exists (Floating now lives inside
   // the single merged BG_ALERT box) - the 4-way text color scale above (green/white/yellow/red)
   // already flags a critical breach, so no alert information is lost by dropping the tint.
}


void SaveDashboardModeState()
{
   GlobalVariableSet(GV_DASH_MODE, (double)g_dashboardMode);
}


void LoadDashboardModeState()
{
   // v104: ورود به اکسپرت (اجرای تازه/ری‌استارت ترمینال/Attach) همیشه روی صفحه‌ی Trading باز می‌شود.
   // فقط در تغییر تایم‌فریم/نماد، تغییر پارامتر یا تعویض حساب (همان اکسپرت در حال کار) حالت قبلی حفظ می‌شود.
   int rsn = UninitializeReason();
   bool keepSaved = (rsn == REASON_CHARTCHANGE || rsn == REASON_PARAMETERS || rsn == REASON_ACCOUNT);
   if(keepSaved && GlobalVariableCheck(GV_DASH_MODE))
      g_dashboardMode = (EDashboardMode)(int)GlobalVariableGet(GV_DASH_MODE);
   else
   {
      g_dashboardMode = DASH_TRADING;
      SaveDashboardModeState();
   }
}


// v84 (FEAT-038 Addendum): شمارنده‌ی Market حالا می‌تونه مضرب 0.125 باشه؛ تا 3 رقم اعشار، صفرهای انتهایی حذف (حداقل 1 رقم) -> 1.5 مثل قبل، 0.25، 0.125
string FmtStopCount(double v)
{
   string t = DoubleToStr(v, 3);
   int dot = StringFind(t, ".");
   int len = StringLen(t);
   if(dot < 0) return t;
   while(len > dot + 2 && StringGetChar(t, len - 1) == '0') len--;
   return StringSubstr(t, 0, len);
}

//+------------------------------------------------------------------+
// Update cooldown display on panel
//+------------------------------------------------------------------+
void UpdateCooldownDisplay()
{

   // Market/Behavior Cooldown and Weekly/Monthly DD boxes only exist on the Trading dashboard
   // (renamed v31 from FULL). Enforcement (locks/counters) keeps running in the background
   // regardless of mode - only the on-screen display is skipped here.
   
   {
      string mktTxt="", behTxt="";
      color  mktClr=CLR_NEUTRAL, behClr=CLR_NEUTRAL;
      color  mktBg, behBg;

      datetime now = TimeCurrent();

      // Market CD - v29 (Part 3): 3-way "255,150,150"/red scheme replaced with the panel-wide
      // grey/orange/red rule (a real forbidden zone exists here - the lock itself). Text and
      // BG_MKT background both follow the same 3 states now.
      if(g_mktCooldownEnd>0 && now<g_mktCooldownEnd)
      {
         int rem = (int)(g_mktCooldownEnd - now);
         int hh=rem/3600, mm=(rem%3600)/60, ss=rem%60;
         mktTxt = IntegerToString(hh)+":"+StringFormat("%02d",mm)+":"+StringFormat("%02d",ss);
         mktClr = CLR_BREACHED;
         mktBg  = TH_CD_BG_ALERT;
      }
      else
      {
         // v19 (BUG-022): g_mktStopCount is now fractional (Half Risk stops add 0.5) - show
         // one decimal place only when it's actually fractional (e.g. "1.5/3"), otherwise
         // keep the plain whole-number look (e.g. "2/3") to match the pre-v19 display.
         bool isFractional = (MathAbs(g_mktStopCount - MathRound(g_mktStopCount)) > 0.001);
         string mktCountTxt = isFractional ? DoubleToStr(g_mktStopCount,1) : IntegerToString((int)MathRound(g_mktStopCount));  // v99 (FEAT-045): حداکثر یک رقم اعشار (سه رقم از کادر بیرون می‌زد)  // v84 (FEAT-038 Addendum): با گام 0.25/0.125 یک رقم اعشار گمراه‌کننده بود (0.25 -> "0.3")
         mktTxt = mktCountTxt+"/"+IntegerToString(MarketCDCount);
         if(g_mktStopCount >= MarketCDCount*WARN_RATIO) { mktClr = CLR_APPROACHING; mktBg = TH_CD_BG_WARN; }
         else                                           { mktClr = CLR_NEUTRAL;     mktBg = TH_CD_BG; }
      }
      ObjectSetInteger(0,P+"BG_MKT",OBJPROP_BGCOLOR,mktBg);

      // Behavior CD - v29 (Part 3): same grey/orange/red rule now applied consistently. Previously
      // this box's background never changed dynamically (only Market's did) and the text used a
      // fixed blue/orange scheme unrelated to the panel-wide philosophy - both now match Market CD.
      if(g_behCooldownEnd>0 && now<g_behCooldownEnd)
      {
         int rem = (int)(g_behCooldownEnd - now);
         int hh=rem/3600, mm=(rem%3600)/60, ss=rem%60;
         behTxt = IntegerToString(hh)+":"
                  +StringFormat("%02d",mm)+":"+StringFormat("%02d",ss);
         behClr = CLR_BREACHED;
         behBg  = TH_CD_BG_ALERT;
      }
      else
      {
         behTxt = IntegerToString(g_behCount)+"/"+IntegerToString(BehaviorCDCount);
         if(g_behCount >= BehaviorCDCount*WARN_RATIO) { behClr = CLR_APPROACHING; behBg = TH_CD_BG_WARN; }
         else                                         { behClr = CLR_NEUTRAL;     behBg = TH_CD_BG; }
      }
      ObjectSetInteger(0,P+"BG_BEH",OBJPROP_BGCOLOR,behBg);
      // v110 P3: رنگ پله‌ها (پر = شمارنده؛ در قفل همه پر)
      {
         bool mLock = (g_mktCooldownEnd>0 && now<g_mktCooldownEnd), bLock = (g_behCooldownEnd>0 && now<g_behCooldownEnd);
         for(int s1=0; s1<g_cdSegM; s1++)
            if(ObjectFind(0,P+"SEG_M"+IntegerToString(s1))>=0)
               ObjectSetInteger(0,P+"SEG_M"+IntegerToString(s1),OBJPROP_BGCOLOR, (mLock || g_mktStopCount > s1+0.25) ? TH_RED : TH_BTN);
         for(int s2=0; s2<g_cdSegB; s2++)
            if(ObjectFind(0,P+"SEG_B"+IntegerToString(s2))>=0)
               ObjectSetInteger(0,P+"SEG_B"+IntegerToString(s2),OBJPROP_BGCOLOR, (bLock || g_behCount > s2) ? TH_RED : TH_BTN);
      }

      SetLbl(P+"L_MKTCD", "MKT "+(g_mktCooldownEnd>now ? DoubleToStr(g_mktStopCount,1)+"/"+(string)MarketCDCount+" " : "")+mktTxt, mktClr);
      SetLbl(P+"L_BEHCD", "BEH "+(g_behCooldownEnd>now ? (string)g_behCount+"/"+(string)BehaviorCDCount+" " : "")+behTxt, behClr);


      // v27 (Change 2): Weekly/Monthly P/L rows only exist when the "📊 Performance" box is
      // expanded - same guard pattern as UpdatePLDisplay()'s Daily row. Enforcement (the actual
      // lock trigger in CheckDrawdownLimits()) is completely separate and keeps running
      // regardless of whether this box is visible.
      if(ObjectFind(0,P+"L_WDD")>=0)
      {
         datetime now2 = TimeCurrent();

         // Weekly - v29 (Part 3): green/red-by-sign replaced with the grey/orange/red 3-state rule
         // (MaxWeeklyDD is a real forbidden zone - it can trigger the weekly lock). Only the
         // percentage segment (L_WDD) is colored; the R/RB segment (L_WDD_RB) always stays
         // CLR_NEUTRAL. When locked, the countdown text takes over L_WDD as before and L_WDD_RB
         // is simply cleared so no stale R/RB text sits next to it.
         string wddTxt, wRbTxt="";
         color  wc;
         if(g_weeklyLockEnd>0 && now2<g_weeklyLockEnd)
         {
            int rem=(int)(g_weeklyLockEnd-now2);
            int hh=rem/3600,mm=(rem%3600)/60,ss=rem%60;
            wddTxt = "Weekly DD: "+IntegerToString(hh)+":"+StringFormat("%02d",mm)+":"+StringFormat("%02d",ss);
            wc = CLR_BREACHED;
            // v28 (Change 5): BG_WDD no longer exists (Weekly now lives inside the single merged
            // BG_PERF box) - the red lock-countdown text above already flags this state.
         }
         else
         {
            double wpl=GetWeeklyNetResultPercent();
            double wR =GetWeeklyR();  // v11 (FEAT-016) - منطق دست‌نخورده
            double wRB=GetWeeklyRB(); // v25 (FEAT-017) - منطق دست‌نخورده
            double wLossMag = -wpl;
            if(wLossMag >= g_effMaxWeeklyDD)                 wc = CLR_BREACHED;
            else if(wLossMag >= g_effMaxWeeklyDD*WARN_RATIO) wc = CLR_APPROACHING;
            else                                        wc = CLR_NEUTRAL;
            // v36 (Change 1): همون پد ثابت-عرض که در UpdatePLDisplay() برای Daily استفاده شد
            wddTxt = PadR("Weekly",7)+PadL((wpl>=0?"+":"")+DoubleToStr(wpl,2),5)+"%";
            wRbTxt = PadL((wR>=0?"+":"")+DoubleToStr(wR,1),4)+"R "+PadL((wRB>=0?"+":"")+DoubleToStr(wRB,1),4)+"RB";  // v42 (Punch List, Part 3): number-before-label order now matches R (was "RB +0.0", label-before-number)
         }
         SetLbl(P+"L_WDD", wddTxt, wc);
         SetLbl(P+"L_WDD_RB", wRbTxt, CLR_NEUTRAL);
         // v36 (Change 1 revision): فونت اینجا دیگه مستقیم ست نمی‌شه - فقط طول متن رو کش می‌کنیم؛
         // UpdatePLDisplay() هر تیک بعد از این تابع صدا زده می‌شه و یه فونت مشترک برای هر سه ردیف
         // (بر اساس بلندترین طول بین Daily/Weekly/Monthly) محاسبه و روی هر ۶ آبجکت اعمال می‌کنه.
         g_perfPctLen[1] = StringLen(wddTxt);
         g_perfRbLen[1]  = StringLen(wRbTxt);

         // Monthly - same treatment as Weekly above
         string mddTxt, mRbTxt="";
         color  mc;
         if(g_monthlyLockEnd>0 && now2<g_monthlyLockEnd)
         {
            int rem=(int)(g_monthlyLockEnd-now2);
            int dd2=rem/86400,hh=(rem%86400)/3600,mm=(rem%3600)/60;
            mddTxt = "Monthly DD: "+IntegerToString(dd2)+"d "+IntegerToString(hh)+":"+StringFormat("%02d",mm);
            mc = CLR_BREACHED;
            // v28 (Change 5): BG_MDD no longer exists (Monthly now lives inside the single merged
            // BG_PERF box) - the red lock-countdown text above already flags this state.
         }
         else
         {
            double mpl=GetMonthlyNetResultPercent();
            double mR =GetMonthlyR();  // v11 (FEAT-016) - منطق دست‌نخورده
            double mRB=GetMonthlyRB(); // v25 (FEAT-017) - منطق دست‌نخورده
            double mLossMag = -mpl;
            if(mLossMag >= g_effMaxMonthlyDD)                 mc = CLR_BREACHED;
            else if(mLossMag >= g_effMaxMonthlyDD*WARN_RATIO) mc = CLR_APPROACHING;
            else                                         mc = CLR_NEUTRAL;
            // v36 (Change 1): همون پد ثابت-عرض که در UpdatePLDisplay() برای Daily استفاده شد
            mddTxt = PadR("Monthly",7)+PadL((mpl>=0?"+":"")+DoubleToStr(mpl,2),5)+"%";
            mRbTxt = PadL((mR>=0?"+":"")+DoubleToStr(mR,1),4)+"R "+PadL((mRB>=0?"+":"")+DoubleToStr(mRB,1),4)+"RB";  // v42 (Punch List, Part 3): number-before-label order now matches R (was "RB +0.0", label-before-number)
         }
         SetLbl(P+"L_MDD", mddTxt, mc);
         SetLbl(P+"L_MDD_RB", mRbTxt, CLR_NEUTRAL);
         // v36 (Change 1 revision): همون توضیح Weekly بالا - فقط طول متن کش می‌شه
         g_perfPctLen[2] = StringLen(mddTxt);
         g_perfRbLen[2]  = StringLen(mRbTxt);
      }
   }

   UpdateModeButtons();
   ChartRedraw();
}


//+------------------------------------------------------------------+
// v8 (BUG-011): نوار وضعیت یک‌خطی - همون کادر پیام‌های اکشن لحظه‌ای (L_STATUS) رو
// برای نمایش وضعیت دائمی سیستم هم استفاده می‌کنه. وقتی SetStatus() یه پیام اکشن
// می‌ذاره (مثلاً "Trailing: ON")، g_actionMsgUntil ست می‌شه و این تابع تا اون لحظه
// چیزی رو بازنویسی نمی‌کنه؛ بعد از رد شدن زمان، دوباره وضعیت دائمی سیستم رو می‌نویسه.
// مستقیم روی L_STATUS می‌نویسه (نه از طریق SetStatus) تا تایمر پیام اکشن ریست نشه.
// اطلاعاتی محضه - هیچ منطق معاملاتی رو تغییر نمی‌ده. اولویت طبق درخواست:
// Monthly Lock > Weekly Lock > Daily Limit > Market CD > Behavior CD > Trailing ON > BE Active > Ready
//+------------------------------------------------------------------+
void UpdateSystemStatus()
{

   // پیام اکشن لحظه‌ای هنوز روی صفحه‌ست - وضعیت دائمی رو بعداً می‌نویسیم
   if(TimeCurrent() < g_actionMsgUntil && ObjectGetString(0,P+"L_STATUS",OBJPROP_TEXT)!="") return;

   datetime now = TimeCurrent();
   string txt; color clr; string sub = "";

   if(g_monthlyLockEnd>0 && now<g_monthlyLockEnd)
   { txt="MONTHLY DRAWDOWN LOCK"; clr=TH_RED; }
   else if(g_weeklyLockEnd>0 && now<g_weeklyLockEnd)
   { txt="WEEKLY DRAWDOWN LOCK"; clr=TH_RED; }
   // v51 (Parking Lot #1): الان قفل Daily هم persisted شد (g_dailyLockEnd) - نمایش وضعیت از روی
   // خودِ قفل می‌خونه، نه فقط مقایسه‌ی زنده‌ی EnableDailyDD/GetDailyRisk، وگرنه بعد از خاموش‌کردن
   // EnableDailyDD وسط قفل، این خط اشتباهاً READY نشون می‌داد در حالی که IsTradingAllowed() هنوز
   // بلاک می‌کنه. مقایسه‌ی زنده‌ی قبلی به‌عنوان fallback نگه داشته شده تا لحظه‌ی رسیدن به آستانه
   // (قبل از این‌که CheckDrawdownLimits() قفل رو واقعاً بسازه) هم روی داشبورد دیده بشه.
   else if(g_dailyLockEnd>0 && now<g_dailyLockEnd)
   { txt="DAILY DRAWDOWN LOCK"; clr=TH_RED; }
   else if(EnableDailyDD && GetDailyRisk() >= g_effMaxDailyRisk)
   { txt="DAILY DRAWDOWN LIMIT REACHED"; clr=TH_RED; }
   else if(g_mktCooldownEnd>0 && now<g_mktCooldownEnd)
   { txt="MARKET COOLDOWN ACTIVE"; clr=TH_RED; sub="next entry allowed in "+RM_FmtRem((int)(g_mktCooldownEnd-now)); }
   else if(g_behCooldownEnd>0 && now<g_behCooldownEnd)
   { txt="BEHAVIOR COOLDOWN ACTIVE"; clr=TH_BEH_TXT; sub="next entry allowed in "+RM_FmtRem((int)(g_behCooldownEnd-now)); }
   else if(g_trailingButtonOn)
   { txt="TRAILING ON"; clr=TH_TRAIL_TXT; }
   else if(IsBreakEvenActive())
   { txt="BREAK EVEN ACTIVE"; clr=TH_AQUA; }
   else
   { txt="READY TO TRADE"; clr=TH_OK; }

   if(g_themeId!=RM_THEME_CLASSIC)   // v110 P3: زمینه‌ی قرمز کم‌رنگ فقط برای قفل/محدودیت/کولداون
   {
      bool alertSt = (StringFind(txt,"LOCK")>=0 || StringFind(txt,"LIMIT")>=0 || StringFind(txt,"COOLDOWN")>=0);
      ObjectSetInteger(0,P+"BG_ALERT",OBJPROP_BGCOLOR, alertSt ? TH_CD_BG_ALERT : TH_ALERT_BG);
   }
   ObjectSetString(0,P+"L_STATUS",OBJPROP_TEXT,txt);
   ObjectSetInteger(0,P+"L_STATUS",OBJPROP_COLOR,RM_Txt(clr));
   FitCell(P+"L_STATUS", txt); // v8 (BUG-014): سایز فونت رو با طول متن تطبیق بده تا از کادر بیرون نزنه
   // v43 (Item 4): +ALERT_PAD, same reasoning as SetStatus()/SetStatus2() - row1's slot now starts
   // ALERT_PAD below the box top instead of flush with it.
   ObjectSetInteger(0,P+"L_STATUS",OBJPROP_YDISTANCE, g_statusBoxTop + SC(15));
   g_statusSub = sub;
   if(sub != "")   // v110 P4d: اعلان دو خطی کولداون (خط دوم: زمان ورود بعدی)
   {
      ObjectSetString (0,P+"L_STATUS2",OBJPROP_TEXT,  sub);
      FitCell(P+"L_STATUS2",sub);
      ObjectSetInteger(0,P+"L_STATUS2",OBJPROP_COLOR, RM_Txt(clr));
      ObjectSetInteger(0,P+"L_STATUS", OBJPROP_YDISTANCE, g_statusBoxTop + SC(8));
      ObjectSetInteger(0,P+"L_STATUS2",OBJPROP_YDISTANCE, g_statusBoxTop + SC(22));
   }
   ChartRedraw();
}

string RM_FmtRem(int rem)
{
   if(rem < 0) rem = 0;
   int hh = rem/3600, mm = (rem%3600)/60, ss = rem%60;
   if(hh > 0) return IntegerToString(hh)+":"+StringFormat("%02d",mm)+":"+StringFormat("%02d",ss);
   return StringFormat("%02d",mm)+":"+StringFormat("%02d",ss);
}

// v59 (Item 4 - یادآوری معاملات تگ‌نخورده): L_STATUS2 از v9.4 به بعد استفاده نمی‌شد ("دیگه از v8
// به بعد برای وضعیت دائمی استفاده نمی‌شه" - کامنت بالای SetStatus2()، RiskManager_EA_vXX.mq4) -
// همون خط دوم بی‌استفاده اینجا برای این یادآوری استفاده می‌شه، بدون هیچ دست‌کاری در زنجیره‌ی
// اولویت اصلی L_STATUS (بالا، UpdateSystemStatus) - این صرفاً یک یادآوریه، نه یک قفل/وضعیت
// جدید که بخواد با Monthly/Weekly/Daily Lock یا Cooldownها رقابت کنه. فقط یادآوری - هیچ چیزی
// مسدود نمی‌شه (طبق مشخصات تسک).
void UpdateUntaggedReminder()
{
   // پیام اکشن لحظه‌ای (SetStatus) خودش L_STATUS2 رو خالی می‌کنه و چیدمان تک‌خطی رو موقتاً
   // برمی‌گردونه - تا اون لحظه تموم نشه این‌جا دست نمی‌زنیم، وگرنه هر کلیک روی هر دکمه‌ای
   // لحظه‌ای این یادآوری رو با چیدمان اشتباه پس می‌داد.
   if(TimeCurrent() < g_actionMsgUntil) return;
   if(g_statusSub != "") return;   // v110 P4d: خط دوم الان زمان کولداون است

   int untagged = CountUntaggedToday();  // RM_Tools.mqh

   int partial=JPartialCount(); if(untagged+partial>0)
   {
      string msg=partial==0?(string)untagged+" untagged":untagged==0?(string)partial+" incomplete":(string)untagged+" new / "+(string)partial+" partial";
      ObjectSetString (0,P+"L_STATUS2",OBJPROP_TEXT,  msg);
      FitCell(P+"L_STATUS2",msg);
      ObjectSetInteger(0,P+"L_STATUS2",OBJPROP_COLOR, untagged>0?TH_RED:clrDarkOrange);
      // v2/v43 چیدمان دوخطی: خط اول کمی بالاتر، خط دوم پایین‌تر - همون افست‌های SetStatus2()
      ObjectSetInteger(0,P+"L_STATUS",  OBJPROP_YDISTANCE, g_statusBoxTop + SC(8));
      ObjectSetInteger(0,P+"L_STATUS2", OBJPROP_YDISTANCE, g_statusBoxTop + SC(22));
   }
   else
   {
      ObjectSetString(0,P+"L_STATUS2",OBJPROP_TEXT,"");
      ObjectSetInteger(0,P+"L_STATUS", OBJPROP_YDISTANCE, g_statusBoxTop + SC(15));
   }
   ChartRedraw();
}


// v28 (Change 6): dims every panel object except the Close button and the (separately-created)
// submenu grid to a neutral grey while the submenu is open. Deliberately does not attempt to
// remember/restore original colors - CloseFullCloseMenu() always does a full BuildPanel() rebuild,
// which recreates every object with its correct color from scratch.
void GreyOutPanel(string exceptName)
{
   string names[16];
   names[0]="TITLEBAR";       names[1]="BTN_DASH_TRADING"; names[2]="BTN_DASH_UTILITY";
   names[3]="BG_ALERT";
   names[4]="BTN_RISKTOGGLE"; names[5]="BTN_RR";
   names[6]="BTN_MARKET";     names[7]="BTN_PENDING";
   names[8]="BTN_BE";         names[9]="BTN_HALF";       names[10]="BTN_TRAIL";
   names[11]="BG_MKT";        names[12]="BG_BEH";
   names[13]="BTN_PERF";      names[14]="BG_PERF";       names[15]="BTN_FULL";

   color grey = TH_BTN_DARK;
   for(int i=0;i<ArraySize(names);i++)
   {
      if(names[i]==exceptName) continue;
      string n = P+names[i];
      if(ObjectFind(0,n)<0) continue;
      // buttons and rectangle-labels both expose OBJPROP_BGCOLOR
      ObjectSetInteger(0,n,OBJPROP_BGCOLOR,grey);
   }
   ChartRedraw();
}


// v7 (FEAT-002): CancelPending() حذف شد - دکمه‌ی Del Pending دیگه روی داشبورد وجود نداره
// و جاش رو دکمه‌ی Trailing گرفته (طبق پلن توسعه‌ی نسخه‌ی v7)

// v28 (Dashboard Visual Polish Part 1): pure function of current dashboard state - no object
// creation, just arithmetic - so BuildPanel() (to size the BG rectangle up front) and IsOnPanel()
// (hit-testing, called on every mouse move/click) always agree on the current body height without
// duplicating the layout logic in two places. Order/sizes here MUST match the row-by-row cursor in
// BuildPanel() below exactly.
#include "Compact.mqh"

void UpdateTrailButton()
{
   if(ObjectFind(0,P+"BTN_TRAIL")<0) return;  // Minimized, or on Utility where this button doesn't exist
   // v31: BTN_TRAIL now only ever exists on Trading (v28 Change 8's condensed COMPACT/Utility
   // action row with the shortened "Trl" label is gone), so the label is always the full text -
   // the compact/full label branch this used to need is no longer reachable.
   // v29 revision (Mahmoud feedback): dropped the ":ON"/":OFF" text suffix entirely - the color
   // (teal vs grey) is now the only state indicator.
   // v39 (Mahmoud feedback): label renamed "Trail" -> "Auto Trail" to match the two-word naming
   // convention of the other action buttons (BULK CLOSE, Break Even, Half Close). Functionality
   // (manual toggle + Auto Trigger) is unchanged - this is a label-only edit.
   BtnBg(P+"BTN_TRAIL", g_trailingButtonOn?TH_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_TRAIL",OBJPROP_TEXT, "Auto Trail");
   ChartRedraw();
}


// v79 (Item 4): UpdateCandleTimerButton() حذف شد - دکمه‌ی متناظرش (BTN_CANDLETIMER) دیگه
// وجود نداره؛ شمارش معکوس کندل همیشه‌فعاله و نیازی به آپدیت رنگ/متن دکمه نداره.


// v33/v34: same ON=teal/OFF=grey convention as UpdateCandleTimerButton() above, one helper per
// remaining Tools toggle button. Each guards on ObjectFind() first, same as UpdateTrailButton() -
// the drawer may be collapsed or the trader may be on Trading (not that this drawer exists there)
// when these fire.
// v34 (Items 3+5): PD/PW's single UpdatePDPWButton() replaced by three independent helpers.
void UpdateHLDailyButton()
{
   if(ObjectFind(0,P+"BTN_HLDAILY")<0) return;
   BtnBg(P+"BTN_HLDAILY", g_hlDailyOn?TH_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_HLDAILY",OBJPROP_TEXT,   "D H/L");  // v54.1: shortened from "DAILY H/L" - see BuildPanel()
   ChartRedraw();
}


void UpdateHLWeeklyButton()
{
   if(ObjectFind(0,P+"BTN_HLWEEKLY")<0) return;
   BtnBg(P+"BTN_HLWEEKLY", g_hlWeeklyOn?TH_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_HLWEEKLY",OBJPROP_TEXT,   "W H/L");  // v54.1: shortened from "WEEKLY H/L" - see BuildPanel()
   ChartRedraw();
}


void UpdateHLMonthlyButton()
{
   if(ObjectFind(0,P+"BTN_HLMONTHLY")<0) return;
   BtnBg(P+"BTN_HLMONTHLY", g_hlMonthlyOn?TH_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_HLMONTHLY",OBJPROP_TEXT,   "M H/L");  // v54.1: shortened from "MONTHLY H/L" - see BuildPanel()
   ChartRedraw();
}


// v34 (Item 2): Hide/Show's single UpdateHideShowButton() replaced with just the objects helper -
// v34.4 removed the indicator side (UpdateHideIndButton()) entirely along with the feature.
void UpdateHideObjButton()
{
   if(ObjectFind(0,P+"BTN_HIDEOBJ")<0) return;
   BtnBg(P+"BTN_HIDEOBJ", g_objectsHidden?CLR_TOOLS_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_HIDEOBJ",OBJPROP_TEXT,   g_objectsHidden?"Show Objects":"Hide Objects");
   FitBtnFontHalf(P+"BTN_HIDEOBJ",ObjectGetString(0,P+"BTN_HIDEOBJ",OBJPROP_TEXT),CW,7);
   ChartRedraw();
}


void UpdateBERefButton()
{
   if(ObjectFind(0,P+"BTN_BEREF")<0) return;
   BtnBg(P+"BTN_BEREF", g_beRefOn?TH_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_BEREF",OBJPROP_TEXT,   "BE REF LINE");
   ChartRedraw();
}

// v85: همان قرارداد teal=روشن / خاکستری=خاموش بقیه‌ی دکمه‌های Tools
void UpdateHistoryButton()
{
   if(ObjectFind(0,P+"BTN_HISTORY")<0) return;
   BtnBg(P+"BTN_HISTORY", g_histOn?TH_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_HISTORY",OBJPROP_TEXT,   "HISTORY");
   ChartRedraw();
}


// v54: same ON=teal/OFF=grey convention as UpdateCandleTimerButton()/UpdateBERefButton() above.
// v57.1 (فیدبک Mahmoud - نام‌گذاری): کپشن از "SESSIONS" به "KEY TIME" تغییر کرد - خودِ توگل/گلوبال
// (g_swOn) دست‌نخورده.
string KeyTimeButtonCaption()
{
   // RM_Tools is included after this file (1 = COMPACT, 2 = WINDOW).
   if(g_swOn && g_swMode == 2) return "KEY TIME W";
   if(g_swOn && g_swMode == 1) return "KEY TIME C";
   return "KEY TIME";
}

color KeyTimeButtonColor()
{
   return g_swOn ? (g_swMode != 0 ? TH_ACTIVE_ALT : TH_ACTIVE) : TH_BTN;
}

void UpdateSWButton()
{
   string button = P+"BTN_SW";
   if(ObjectFind(0,button)<0) return;
   string caption = KeyTimeButtonCaption();
   BtnBg(button, KeyTimeButtonColor());
   ObjectSetString(0,button,OBJPROP_TEXT, caption);
   FitBtnFontHalf(button, caption, (int)ObjectGetInteger(0,button,OBJPROP_XSIZE), 7);
   ChartRedraw();
}

// v57: همون الگوی UpdateSWButton بالا - Session Level (فیچر جدید مستقل، ببین RM_Tools.mqh).
// کپشن ساده‌شده "SESSION" (v57.4) - ببین توضیح BuildPanel() ردیف ۶.
void UpdateSessLvlButton()
{
   if(ObjectFind(0,P+"BTN_SESSLVL")<0) return;
   bool slExp = (g_sessLvlOn && g_slMode == 1);   // v107 (FEAT-063)
   BtnBg(P+"BTN_SESSLVL", g_sessLvlOn ? (slExp ? TH_ACTIVE_ALT : TH_ACTIVE) : TH_BTN);
   ObjectSetString (0,P+"BTN_SESSLVL",OBJPROP_TEXT,   slExp ? "SESSION E" : "SESSION");
   FitBtnFontHalf(P+"BTN_SESSLVL",ObjectGetString(0,P+"BTN_SESSLVL",OBJPROP_TEXT),CW,7);
   ChartRedraw();
}

// v57: همون الگو - Entry/Exit Markers. کپشن کوتاه‌شده "MARKERS".
void UpdateMarkersButton()
{
   if(ObjectFind(0,P+"BTN_MARKERS")<0) return;
   BtnBg(P+"BTN_MARKERS", g_markersOn?TH_ACTIVE:TH_BTN);
   ObjectSetString (0,P+"BTN_MARKERS",OBJPROP_TEXT,   "MARKERS");
   ChartRedraw();
}

// v56 (Trade Tagging): همون الگوی UpdateSWButton بالا - رنگ دکمه‌ی "TAG TRADES" رو با
// g_tagWindowOpen هماهنگ می‌کنه، بدون نیاز به rebuild کامل پنل (OpenTagWindow/CloseTagWindow،
// RM_Tools.mqh، این رو صدا می‌زنن).
void UpdateTagTradesButton()
{
   if(ObjectFind(0,P+"BTN_TAGTRADES")<0) return;
   BtnBg(P+"BTN_TAGTRADES", g_tagWindowOpen?CLR_TOOLS_ACTIVE:CLR_BTN_DEFAULT);
   ChartRedraw();
}


void UpdateRiskDisplay()
{
   double tot=GetTotalOpenRisk();
   // v29 (Part 3): green/orange 2-state replaced with the full panel-wide grey/orange/red 3-state
   // rule (Open Risk has a real forbidden zone - MaxTotalRisk blocks new entries once reached).
   color trc;
   if(tot>=g_effMaxTotalRisk)                 trc = CLR_BREACHED;
   else if(tot>=g_effMaxTotalRisk*WARN_RATIO) trc = CLR_APPROACHING;
   else                                  trc = CLR_NEUTRAL;
   string trTxt = "Open Risk: "+DoubleToStr(tot,2)+"%/"+DoubleToStr(g_effMaxTotalRisk,2)+"%";
   SetLbl(P+"L_TRISK",MetricText(trTxt,"Open",DoubleToStr(tot,2)+"%/"+DoubleToStr(g_effMaxTotalRisk,2)+"%"),trc);
   // v99 (FEAT-045): خط ثابت ریسک ورود. حالت عادی: «Risk: 0.25% | Full» (یا 1/2، 1/4، 1/8).
   // Scale-in روشن: «Risk: 0.13% | Scale-in $18.70» - هم درصد (مهم‌تر، اول) هم سقف دلاری مؤثر. درصد از GetEntryRiskPct().
   string riTxt; color riClr = CLR_NEUTRAL;
   if(g_scaleInOn)
   {
      string riWhy; double riCap = ScaleInCapUSD(g_scaleInRoot, riWhy);
      riClr = TH_RISK_PURPLE;
      if(riCap > 0) riTxt = "Risk: "+FmtRiskPct(GetEntryRiskPct())+"% | Scale-in $"+DoubleToStr(riCap,2);
      else          riTxt = "Risk: - | Scale-in (no cap)";
   }
   else riTxt = "Risk: "+FmtRiskPct(GetActiveRiskPct())+"% | "+RiskStepName(g_riskStep);
   SetLbl(P+"L_RISKINFO",riTxt+(g_scaleInOn?" "+RiskStepName(g_riskStep):""),riClr);
   static string lastRiTxt = "";
   // v94 (BUG-059): ChartRedraw() اینجا هر تیک صدا زده می‌شد و طبق لاگ [RM-PERF] تقریباً هر بار ~۱۰۰۰ms کل تیک (و چارت) را متوقف می‌کرد
   // (ChartRedraw همگام با رشته‌ی رسم چارت است). متن Open Risk فقط وقتی عوض می‌شود که معامله/SL/سقف عوض شود - پس فقط همان‌وقت بازرسم می‌کنیم.
   static string lastTrTxt = "";
   static color  lastTrClr = clrNONE;
   bool trChanged = (trTxt != lastTrTxt || trc != lastTrClr || riTxt != lastRiTxt);
   lastRiTxt = riTxt;
   lastTrTxt = trTxt; lastTrClr = trc;
   // v10 (corrected): Daily Risk box removed (redundant with Daily P/L box below) - GetDailyRisk()
   // still runs in CheckLimits() to block new entries, just no longer displayed here.
   // v28 (Change 3): the dedicated BG_OPEN background no longer exists (Open Risk now lives inside
   // the single merged BG_ALERT box) - the orange/green text color above already carries the same
   // near-limit warning, so no information is lost by dropping the separate background tint.
   if(ObjectFind(0,P+"U_OPEN_V")>=0)   // v110 P4h: باکس آمار ۳ستونه‌ی Utility
   {
      SetLbl(P+"U_OPEN_V", DoubleToStr(tot,2)+"%", trc);
      SetLbl(P+"U_RISK_V", FmtRiskPct(g_scaleInOn ? GetEntryRiskPct() : GetActiveRiskPct())+"%", riClr);
   }
   if(trChanged) ChartRedraw();
}


// v27 (Change 2): آپدیت ردیف فشرده‌ی Daily P/L داخل باکس "📊 Performance" - همیشه مقدار خام
// "نتیجه‌ی خالص واقعی%" رو نشون می‌ده (بدون کم کردن ریسک باز فعلی، منطق دست‌نخورده). فقط در
// داشبورد Trading و فقط وقتی هم پنل Minimize نشده و هم باکس Performance باز باشه ساخته/آپدیت می‌شه.
// فرمت جدید طبق اسپک: "Daily P/L: 0.00%   0.0R   RB 0.0" - یک خط، بدون "of X%"، RB به‌عنوان
// پیشوند نه پسوند. سه مقدار % / R / RB دقیقاً همون GetDailyNetResultPercent()/GetDailyR()/
// GetDailyRB() قدیمی‌ان - فقط نمایششون تک‌رنگ و تک‌خطی شده (قبلاً سه رنگ/سه خط بود).
// v31: گارد DASH_COMPACT به DASH_UTILITY تغییر نام داد (Trading/Utility rename) - منطق دست‌نخورده.
void UpdatePLDisplay()
{
   if(!reportOpen) return;  // v110 P2
   if(ObjectFind(0,P+"L_DPL")<0) return; // پنل هنوز در داشبورد Trading بازسازی نشده یا باکس Performance بسته‌ست

   double dpl = GetDailyNetResultPercent();
   double dR  = GetDailyR();   // v11 (FEAT-016) - منطق دست‌نخورده
   double dRB = GetDailyRB();  // v25 (FEAT-017) - منطق دست‌نخورده
   // v29 (Part 3): simple green(>=0)/red(<0) replaced with the panel-wide grey/orange/red rule -
   // Daily P/L has a real forbidden zone (MaxDailyRisk can trigger a lock). Only the percentage
   // segment (L_DPL) is colored; the R/RB segment (L_DPL_RB) always stays CLR_NEUTRAL, regardless
   // of sign, since those figures have no limit/lock tied to them.
   // v36 (Change 1): لیبل با PadR() به عرض ثابت ۱۳ کاراکتر پد می‌شه (پوشش "Monthly P/L:" که
   // بلندترینه) و بخش عددی با PadL() راست‌چین می‌شه - همراه با فونت مونواسپیس روی این آبجکت
   // (تنظیم‌شده در BuildPanel)، یعنی % همیشه از یه پیکسل ثابت شروع می‌شه، فارغ از طول لیبل ردیف.
   string dplTxt = PadR("Daily",7)+PadL((dpl>=0?"+":"")+DoubleToStr(dpl,2),5)+"%";
   string dRbTxt = PadL((dR>=0?"+":"")+DoubleToStr(dR,1),4)+"R "+PadL((dRB>=0?"+":"")+DoubleToStr(dRB,1),4)+"RB";  // v42 (Punch List, Part 3): number-before-label order now matches R (was "RB +0.0", label-before-number) - also 1 char shorter, giving BestFitMonoFont() a bit more room
   double dplLossMag = -dpl; // positive when in loss; forbidden zone is a loss magnitude, not a gain
   color dc;
   if(dplLossMag >= g_effMaxDailyRisk)                 dc = CLR_BREACHED;
   else if(dplLossMag >= g_effMaxDailyRisk*WARN_RATIO) dc = CLR_APPROACHING;
   else                                           dc = CLR_NEUTRAL;
   SetLbl(P+"L_DPL", dplTxt, dc);
   SetLbl(P+"L_DPL_RB", dRbTxt, CLR_NEUTRAL);
   g_perfPctLen[0] = StringLen(dplTxt);
   g_perfRbLen[0]  = StringLen(dRbTxt);
   // v36 (Change 1 revision - Mahmoud feedback): فونت ثابت (PERF_MONO_FONT) جواب نداد - یه حساب
   // با اعداد کوچیک بیش‌ازحد ریز می‌شد، حساب دیگه‌ای با RB چند-رقمی (مثلاً +14056.3) سرریز می‌کرد.
   // حالا هر تیک بلندترین متن بین هر سه ردیف (Daily/Weekly/Monthly - که UpdateCooldownDisplay()
   // همین تیک قبل از این تابع کش کرده) پیدا می‌شه و یه فونت مشترک محاسبه می‌شه که همون بلندترین
   // متن رو جا می‌کنه؛ چون فونت مشترکه (نه جدا برای هر ردیف)، سه ردیف همیشه هم‌سایز و هم‌تراز
   // می‌مونن - دقیقاً همون قانونی که این کامنت‌های قدیمی زیر توضیح می‌دن.
   // v28 revision (bugfix): was FitBoxFontBig(), which auto-sizes PER ROW based on that row's own
   // text length - since "Monthly P/L:" is a few characters longer than "Daily P/L:"/"Weekly P/L:",
   // it was crossing the auto-shrink threshold on its own and rendering smaller than the other two
   // (visible in Mahmoud's screenshot). All three Performance rows now share one fixed size
   // instead of being sized independently, so they always match.
   int maxPctLen = MathMax(g_perfPctLen[0], MathMax(g_perfPctLen[1], g_perfPctLen[2]));
   int maxRbLen  = MathMax(g_perfRbLen[0],  MathMax(g_perfRbLen[1],  g_perfRbLen[2]));
   int pctW = (int)((reportW-2*GP)*PERF_PCT_W_RATIO), rbW = reportW-2*GP-pctW;
   int pctFont = BestFitMonoFont(maxPctLen, pctW);
   int rbFont  = BestFitMonoFont(maxRbLen,  rbW);
   // v36 (فیدبک Mahmoud): قبلاً پرسنت و R/RB هرکدوم فونت خودشون رو جدا محاسبه می‌کردن (چون
   // عرض جعبه‌شون و طول متنشون فرق داره) که باعث می‌شد % بزرگ‌تر از R/RB دیده بشه. حالا یه فونت
   // مشترک برای هر ۶ آبجکت استفاده می‌شه (کوچیک‌ترین بین این دو، تا هر دو ستون جا بشن).
   int perfFont = MathMin(pctFont, rbFont);
   ObjectSetInteger(0, P+"L_DPL",    OBJPROP_FONTSIZE, perfFont);
   ObjectSetInteger(0, P+"L_WDD",    OBJPROP_FONTSIZE, perfFont);
   ObjectSetInteger(0, P+"L_MDD",    OBJPROP_FONTSIZE, perfFont);
   ObjectSetInteger(0, P+"L_DPL_RB", OBJPROP_FONTSIZE, perfFont);
   ObjectSetInteger(0, P+"L_WDD_RB", OBJPROP_FONTSIZE, perfFont);
   ObjectSetInteger(0, P+"L_MDD_RB", OBJPROP_FONTSIZE, perfFont);
}


// v35 (Utility Phase A, Part 2): آپدیت محتوای کشوی "Trading Reports" - رنگ سه تب (بر اساس
// g_reportsPeriod) و شش متریک آماری داخل باکس. فقط روی داشبورد Utility و فقط وقتی کشو باز باشه
// آبجکت‌ها وجود دارن - مثل UpdatePLDisplay/UpdateBERefButton و بقیه، با گارد ObjectFind() به‌سادگی
// no-op می‌شه در غیر این صورت (پنل هنوز بازسازی نشده، کشو بسته‌ست، Minimize شده، یا داشبورد Trading-ه).
// این یه گزارش آماریه - رنگ‌بندی 3-حالته grey/orange/red (که برای Open Risk/Daily P/L و... استفاده
// می‌شه چون یه forbidden zone واقعی دارن) عمداً اینجا اعمال نمی‌شه؛ همه‌چیز همیشه CLR_NEUTRAL می‌مونه.
void UpdateReportsDisplay()
{
   if(!reportOpen) return;  // v110 P2
   if(ObjectFind(0,P+"L_REP_WINRATE")<0) return; // کشو بسته‌ست یا پنل هنوز بازسازی نشده

   // رنگ تب انتخاب‌شده
   BtnBg(P+"BTN_REP_DAILY", (g_reportsPeriod==0) ? TH_SEL_BLUE : TH_BTN_DARK);
   BtnBg(P+"BTN_REP_WEEKLY", (g_reportsPeriod==1) ? TH_SEL_BLUE : TH_BTN_DARK);
   BtnBg(P+"BTN_REP_MONTHLY", (g_reportsPeriod==2) ? TH_SEL_BLUE : TH_BTN_DARK);

   datetime periodStart        = g_dayStart;
   double   periodStartBalance = g_dayStartBalance;  // v45 (Item 5): همون مبنای % که Daily/Weekly/Monthly DD ازش استفاده می‌کنن
   if(g_reportsPeriod==1)      { periodStart = g_weekStart;  periodStartBalance = g_weekStartBalance;  }
   else if(g_reportsPeriod==2) { periodStart = g_monthStart; periodStartBalance = g_monthStartBalance; }

   double winRatePct, profitFactor, avgRR, expectancyR, maxDrawdownR, maxDrawdownPct;
   int    tradeCount;
   CalcTradingReportStats(periodStart, periodStartBalance, winRatePct, profitFactor, avgRR, expectancyR, maxDrawdownR, maxDrawdownPct, tradeCount);

   string winRateTxt = (tradeCount>0) ? "Win Rate: "+DoubleToStr(winRatePct,1)+"%" : "Win Rate: --";

   string pfTxt;
   if(tradeCount==0)        pfTxt = "PF: --";
   else if(profitFactor<0)  pfTxt = "PF: Inf";  // sentinel from CalcTradingReportStats - wins with zero losses
   else                     pfTxt = "PF: "+DoubleToStr(profitFactor,2);

   // avgRR==0 covers both "no trades" and "no losing trades yet" (see CalcTradingReportStats) -
   // either way the payoff ratio isn't a meaningful number to show, so both fall back to "--".
   string avgRRTxt = (avgRR>0) ? "Avg R:R  1:"+DoubleToStr(avgRR,1) : "Avg R:R: --";

   string expTxt = (tradeCount>0) ? "Exp: "+(expectancyR>=0?"+":"")+DoubleToStr(expectancyR,2)+"R" : "Exp: --";

   // v45 (Punch List Round 3, Item 5): % اضافه شد کنار R (نه جایگزینش - Avg R:R/Expectancy ذاتاً
   // R-based می‌مونن) - فرمت "DD: -8.16R (-X.X%)"، طبق تصمیم مستندشده در چت اصلی.
   string ddTxt = (tradeCount>0) ? "DD: -"+DoubleToStr(MathAbs(maxDrawdownR),2)+"R (-"+DoubleToStr(MathAbs(maxDrawdownPct),1)+"%)" : "DD: --";

   string countTxt = "Trades: "+IntegerToString(tradeCount);

   // v29 (Part 3): همه‌ی شش لیبل عمداً CLR_NEUTRAL - این باکس یه گزارش آماریه، نه یه نمایشگر با
   // forbidden zone؛ قانون رنگ‌بندی 3-حالته (grey/orange/red) اینجا کاربرد نداره.
   SetLbl(P+"L_REP_WINRATE", winRateTxt, CLR_NEUTRAL);
   SetLbl(P+"L_REP_PF",      pfTxt,      CLR_NEUTRAL);
   SetLbl(P+"L_REP_AVGRR",   avgRRTxt,   CLR_NEUTRAL);
   SetLbl(P+"L_REP_EXP",     expTxt,     CLR_NEUTRAL);
   SetLbl(P+"L_REP_DD",      ddTxt,      CLR_NEUTRAL);
   SetLbl(P+"L_REP_COUNT",   countTxt,   CLR_NEUTRAL);
}


// v29 revision 3 (Mahmoud feedback - Risk/RR are settings, not actions): dark grey button surface
// at all times, with a thin muted red border (BORDER_COLOR) carrying most of the state signal -
// Full Risk = dark grey + thin dark red border, Half Risk = slightly lighter grey + slightly
// brighter (still muted) red border. Replaces the previous whole-button red glow.
void UpdateHalfRiskButton()
{
   // v84 (FEAT-038): اسم تابع برای سازگاری با فراخوان‌ها (BuildPanel / کلیک) همان ماند؛ حالا ۴ پله را رسم می‌کند.
   int boxW = (int)ObjectGetInteger(0,P+"BTN_RISKTOGGLE",OBJPROP_XSIZE);
   color bg = RISK_BG_FULL, bd = RISK_BORDER_FULL;
   if(g_riskStep == 1)      { bg = RISK_BG_HALF; bd = RISK_BORDER_HALF; }
   else if(g_riskStep == 2) { bg = RISK_BG_Q4;   bd = RISK_BORDER_Q4;   }
   else if(g_riskStep == 3) { bg = RISK_BG_Q8;   bd = RISK_BORDER_Q8;   }
   bool rkLocked = (g_themeId==RM_THEME_MONO && !IsTradingAllowed());   // v110 P4d
   if(g_themeId==RM_THEME_MONO) { bg = rkLocked ? TH_DIS_BG : TH_RISK_BG; bd = rkLocked ? TH_DIS_BG : TH_BTN_BD; }   // v110 P3
   string txt = "Risk: "+RiskStepName(g_riskStep);  // v99 (FEAT-045): فقط حالت (Full / 1/2 / 1/4 / 1/8)؛ درصد در L_RISKINFO
   BtnBg(P+"BTN_RISKTOGGLE", bg);
   ObjectSetInteger(0,P+"BTN_RISKTOGGLE",OBJPROP_BORDER_COLOR,bd);
   if(rkLocked) ObjectSetInteger(0,P+"BTN_RISKTOGGLE",OBJPROP_COLOR,TH_DIS_TXT);
   RM_Flat(P+"BTN_RISKTOGGLE", rkLocked);
   ObjectSetString (0,P+"BTN_RISKTOGGLE",OBJPROP_TEXT,txt);
   FitBtnFontHalf(P+"BTN_RISKTOGGLE", txt, boxW);  // متن پله‌های کم‌ریسک بلندتره؛ فونت خودکار کوچک می‌شود
   UpdateRiskDisplay();  // v99 (FEAT-045): خط L_RISKINFO هم‌زمان با تغییر پله بروز شود (نه منتظر تیک بعدی)
   ChartRedraw();
}


// v45 (Punch List Round 3, Item 3): RR همیشه یه عدد صحیح بین ۱ تا ۵ هست (CycleRR فقط با گام ۱.۰
// جلو می‌ره) - قبلاً یه طرف بدون اعشار و طرف دیگه با یه رقم اعشار نوشته می‌شد ("RR 1:3.0")، الان هر
// دو طرف صحیح و هم‌فرمت‌ان ("RR 1:3"). یه تابع مشترک، هم برای کپشن دکمه هم برای پیام Status، تا
// دوباره از هم جدا نیفتن.
string RRRatioText()
{
   return "1:"+IntegerToString((int)MathRound(g_riskReward));
}

string RRLabelText()
{
   return "RR "+RRRatioText();
}


void UpdateRRButton()
{
   ObjectSetString(0, P+"BTN_RR", OBJPROP_TEXT, RRLabelText());
   FitBtnFontHalf(P+"BTN_RR",ObjectGetString(0,P+"BTN_RR",OBJPROP_TEXT),CW,9);  // v45 (Punch List Round 3, Item 3)
   color rrBg, rrBorder;
   RRGlowColors(g_riskReward, rrBg, rrBorder);
   bool rrLocked = (g_themeId==RM_THEME_MONO && !IsTradingAllowed());   // v110 P4d
   if(g_themeId==RM_THEME_MONO) { rrBg = rrLocked ? TH_DIS_BG : TH_RISK_BG; rrBorder = rrLocked ? TH_DIS_BG : TH_BTN_BD; }   // v110 P3
   BtnBg(P+"BTN_RR", rrBg);
   ObjectSetInteger(0, P+"BTN_RR", OBJPROP_BORDER_COLOR, rrBorder);
   if(rrLocked) ObjectSetInteger(0, P+"BTN_RR", OBJPROP_COLOR, TH_DIS_TXT);
   RM_Flat(P+"BTN_RR", rrLocked);
   ChartRedraw();

   // اگه خط TP از قبل روی چارت تنظیم شده، با RR جدید بازمحاسبه‌اش کن
   if(g_tpPrice != 0 && g_entryPrice != 0 && g_slPrice != 0)
   {
      double dist = MathAbs(g_entryPrice - g_slPrice);
      if(dist > 0)
         g_tpPrice = NormalizeDouble(g_isBuy ? g_entryPrice+dist*g_riskReward : g_entryPrice-dist*g_riskReward, Digits);
   }
}


// v90 (FEAT-044): دکمه‌ی Scale-in - خاموش: خاکستری (قفل Cooldown/DD: تیره‌تر)، روشن: بنفش (= حالت ریسک تغییریافته).
void UpdateScaleInButton()
{
   if(ObjectFind(0,P+"BTN_SCALEIN") < 0) return;
   bool locked = !IsTradingAllowed();
   color bg  = TH_BTN_DARK;
   color bd  = TH_BTN_DARK;
   color txt = TH_WHITE;
   string t  = "Scale-in: OFF";
   if(g_scaleInOn)
   {
      bg = TH_SCALEIN_BG; bd = TH_SCALEIN_BD; t = "Scale-in: ON";
   }
   else if(locked)
   {
      bg = TH_DIS_BG; bd = TH_DIS_BG; txt = TH_DIS_TXT2;
   }
   BtnBg(P+"BTN_SCALEIN", bg);
   ObjectSetInteger(0,P+"BTN_SCALEIN",OBJPROP_BORDER_COLOR,bd);
   ObjectSetInteger(0,P+"BTN_SCALEIN",OBJPROP_COLOR,txt);
   RM_Flat(P+"BTN_SCALEIN", (!g_scaleInOn && locked));   // v110 P4d
   ObjectSetString (0,P+"BTN_SCALEIN",OBJPROP_TEXT,t);
   FitBtnFontHalf(P+"BTN_SCALEIN",t,CW,9);
   UpdateRiskDisplay();  // v99 (FEAT-045): خط L_RISKINFO با روشن/خاموش شدن Scale-in هماهنگ شود
}

void UpdateModeButtons()
{
   if(ObjectFind(0,P+"COMPACT")>=0)
      ObjectSetString(0,P+"COMPACT",OBJPROP_TOOLTIP,g_step==STEP_IDLE?"Risk Manager":"Order placement active");
   if(ObjectFind(0,P+"BTN_MARKET")<0) return;
   UpdateScaleInButton();   // v90 (FEAT-044): هم‌زمان با قفل/باز شدن Market/Pending رنگ دکمه هم هماهنگ می‌شود
   bool locked = !IsTradingAllowed();
   int corner = PanelRight ? CORNER_RIGHT_UPPER : CORNER_LEFT_UPPER;
   // v110 P4d: با قفل/بازشدن معاملات، Risk و RR هم تخت/برجسته شوند (فقط تم Mono، فقط هنگام تغییر وضعیت)
   static int lastLk = -1;
   if(g_themeId==RM_THEME_MONO && lastLk != (locked?1:0))
   {
      lastLk = locked?1:0;
      if(ObjectFind(0,P+"BTN_RISKTOGGLE")>=0) { UpdateHalfRiskButton(); UpdateRRButton(); }
   }

   if(locked)
   {
      BtnBg(P+"BTN_MARKET", TH_DIS_BG);
      BtnBg(P+"BTN_PENDING", TH_DIS_BG);
      RM_Flat(P+"BTN_MARKET", true); RM_Flat(P+"BTN_PENDING", true);   // v110 P4d
      // v28 revision: MARKET/PENDING labels moved off the button caption (Change 4) onto separate
      // overlay label objects - color them here instead of the (now always-empty) button text.
      ObjectSetInteger(0,P+"L_MKT1", OBJPROP_COLOR, TH_DIS_TXT);
      ObjectSetInteger(0,P+"L_MKT2", OBJPROP_COLOR, TH_DIS_TXT);
      ObjectSetInteger(0,P+"L_PND1", OBJPROP_COLOR, TH_DIS_TXT);
      ObjectSetInteger(0,P+"L_PND2", OBJPROP_COLOR, TH_DIS_TXT);
      return;
   }

   // v29 revision 2 (Mahmoud feedback): reset color updated to MP_BASE_GREY to match the new
   // lighter base set in BuildPanel() - Market/Pending stay visually "brighter" than the rest of
   // the panel's grey controls even while inactive/unselected.
   BtnBg(P+"BTN_MARKET", clrWhite);
   BtnBg(P+"BTN_PENDING", clrGainsboro);
   RM_Flat(P+"BTN_MARKET", false); RM_Flat(P+"BTN_PENDING", false);   // v110 P4d
   ObjectSetInteger(0,P+"L_MKT1", OBJPROP_COLOR, TH_WHITE);
   ObjectSetInteger(0,P+"L_MKT2", OBJPROP_COLOR, TH_WHITE);
   ObjectSetInteger(0,P+"L_PND1", OBJPROP_COLOR, TH_WHITE);
   ObjectSetInteger(0,P+"L_PND2", OBJPROP_COLOR, TH_WHITE);

   if(g_step != STEP_IDLE)
   {
      if(g_mode==MODE_MARKET)  BtnBg(P+"BTN_MARKET", TH_MARKET);
      if(g_mode==MODE_PENDING) BtnBg(P+"BTN_PENDING", TH_PENDING);
      if(g_themeId==RM_THEME_MONO)   // v110 P3: متن سفید روی تیل انتخاب‌شده
      {
         if(g_mode==MODE_MARKET)  { ObjectSetInteger(0,P+"L_MKT1",OBJPROP_COLOR,clrWhite); ObjectSetInteger(0,P+"L_MKT2",OBJPROP_COLOR,clrWhite); }
         if(g_mode==MODE_PENDING) { ObjectSetInteger(0,P+"L_PND1",OBJPROP_COLOR,clrWhite); ObjectSetInteger(0,P+"L_PND2",OBJPROP_COLOR,clrWhite); }
      }
   }
}


void FitBtnFontHalf(string objName,string txt,int boxW,int maxSz=8)
{
   int w=MathMin(boxW,(int)ObjectGetInteger(0,objName,OBJPROP_XSIZE));
   int h=(int)ObjectGetInteger(0,objName,OBJPROP_YSIZE);
   int pt=FitPoints(txt,"Arial Bold",SCF(maxSz),w-SC(8),h-SC(4));
   ObjectSetInteger(0,objName,OBJPROP_FONTSIZE,pt);
}

void SetLbl(string n,string t,color c)
{ ObjectSetString(0,n,OBJPROP_TEXT,t); FitCell(n,t); ObjectSetInteger(0,n,OBJPROP_COLOR,RM_Txt(c)); }


void ResetLines()
{
   g_entryPrice=0; g_slPrice=0; g_tpPrice=0; g_step=STEP_IDLE;
   ObjectDelete(0,LN_CUR); ObjectDelete(0,LN_ENT); ObjectDelete(0,LN_SL); ObjectDelete(0,LN_TP);
   ObjectDelete(0,LN_SL+"_LBL"); ObjectDelete(0,LN_TP+"_LBL"); ObjectDelete(0,LN_CUR+"_LBL");
   ObjectDelete(0,LN_ENT+"_LBL"); ObjectDelete(0,LN_TYPE); // v36 (Change 5)
   ObjectSetString(0,P+"L_ENT",OBJPROP_TEXT,"Entry: --");
   ObjectSetString(0,P+"L_SL2",OBJPROP_TEXT,"SL:    --");
   ObjectSetString(0,P+"L_TP2",OBJPROP_TEXT,"TP:    --");
   ObjectSetString(0,P+"L_DIR",OBJPROP_TEXT,"Dir:   --");
   ChartRedraw();
}


void LblC(string n,int x,int y,string t,color c,int sz=7,bool bold=false,int corner=CORNER_LEFT_UPPER)
{
   ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x); ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,n,OBJPROP_TEXT,t);        ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,SCF(sz));  ObjectSetInteger(0,n,OBJPROP_CORNER,corner);  // v32: scaled
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   if(bold) ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   ObjectSetInteger(0,n,OBJPROP_ZORDER, PANEL_ZORDER_FG);  // v45 (Item 6) - see PANEL_ZORDER_* comment
}


// v9.4: لیبل وسط‌چین داخل یک کادر (مشابه چینش متن دکمه‌ها) - مختصات کادر می‌گیره نه نقطه مطلق
void LblCC(string n,int bx,int by,int bw,int bh,string t,color c,int sz=7,bool bold=false,int corner=CORNER_LEFT_UPPER,int yOffset=0)
{
   ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,bx+bw/2);
   ObjectSetInteger(0,n,OBJPROP_YDISTANCE,by+bh/2+yOffset);
   ObjectSetString(0,n,OBJPROP_TEXT,t);        ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,SCF(sz));  ObjectSetInteger(0,n,OBJPROP_CORNER,corner);  // v32: scaled
   ObjectSetInteger(0,n,OBJPROP_ANCHOR,ANCHOR_CENTER);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   if(bold) ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   ObjectSetInteger(0,n,OBJPROP_ZORDER, PANEL_ZORDER_FG);
   if(cellCount<ArraySize(cells))
   {
      cells[cellCount].lastText="";
      cells[cellCount].lastFace="";
      cells[cellCount].name=n;
      cells[cellCount].width=bw;
      cells[cellCount].height=bh;
      cells[cellCount].size=sz;
      cellCount++;
      FitCell(n,t);
   }
}


// v110 P3: لومیناس رنگ + رنگ متن مناسب پس‌زمینه (فقط تم Mono: روی پس‌زمینه‌ی تیره متن سفید، روی روشن متن تیره)
int RM_Lum(color c)
{
   int r=(int)(c & 0xFF), g=(int)((c>>8)&0xFF), b=(int)((c>>16)&0xFF);
   return (r*299+g*587+b*114)/1000;
}
color RM_BtnTxt(color bg)
{
   if(g_themeId==RM_THEME_CLASSIC) return TH_WHITE;
   return (RM_Lum(bg) < 140) ? (color)clrWhite : TH_WHITE;
}
// متن‌های روشن (سبز/نارنجی/آبی لایم و ...) روی زمینه‌ی روشن خوانا نیستند → در تم Mono تیره می‌شوند
color RM_Txt(color c)
{
   if(g_themeId==RM_THEME_CLASSIC) return c;
   int r=(int)(c & 0xFF), g=(int)((c>>8)&0xFF), b=(int)((c>>16)&0xFF);
   if(RM_Lum(c) <= 110) return c;
   return (color)(((int)(r*0.55)) | (((int)(g*0.55))<<8) | (((int)(b*0.55))<<16));
}
// v110 P4d: حالت غیرفعال = تخت (بدون برجستگی) - فقط تم Mono
// v110 P4f/P4h: زمینه‌ی پنجره‌های شناور - هم‌عرض پنل اصلی (بدون بزرگ‌کردن)؛ دکمه‌ها داخلش با فاصله‌ی SC(6) از لبه (inset)
void RectWin(string n,int x,int y,int w,int h,int corner)
{
   RectC(n, x, y, w, h, TH_WIN_BG, corner);
}
int RM_WinInset() { return (g_themeId==RM_THEME_MONO) ? SC(6) : 0; }

// v110 P4d: حالت غیرفعال = تخت (بدون برجستگی) - فقط تم Mono
void RM_Flat(string n, bool flat)
{
   if(g_themeId!=RM_THEME_MONO) return;
   if(ObjectFind(0,n+"_SH")>=0) ObjectSetInteger(0,n+"_SH",OBJPROP_BGCOLOR, flat ? TH_DIS_BG : TH_BEVEL_SH);
   ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR, flat ? TH_DIS_BG : TH_BEVEL_LT);
}
void BtnBg(string n, color bg)
{
   ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   if(g_themeId!=RM_THEME_CLASSIC) ObjectSetInteger(0,n,OBJPROP_COLOR,RM_BtnTxt(bg));
}

void BtnC(string n,int x,int y,int w,int h,string t,color bg,int corner=CORNER_LEFT_UPPER,int sz=7)
{
   // v110 P3: برجستگی - زیرلایه‌ی استاتیک (سایه ۱ پیکسل پایین/راست) + بوردر روشن بالا/چپ
   int bw = w, bh = h;
   if(g_themeId==RM_THEME_MONO)
   {
      RectC(n+"_SH", x, y, w, h, TH_BEVEL_SH, corner);   // v110 P4e: سایه داخل کادر دکمه می‌ماند (بیرون نمی‌زند)
      bw = w-1; bh = h-2;
   }
   ObjectCreate(0,n,OBJ_BUTTON,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x); ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(0,n,OBJPROP_XSIZE,bw);     ObjectSetInteger(0,n,OBJPROP_YSIZE,bh);
   ObjectSetString(0,n,OBJPROP_TEXT,t);        ObjectSetInteger(0,n,OBJPROP_BGCOLOR,bg);
   ObjectSetInteger(0,n,OBJPROP_COLOR,RM_BtnTxt(bg)); ObjectSetInteger(0,n,OBJPROP_FONTSIZE,SCF(sz));  // v32: scaled
   ObjectSetInteger(0,n,OBJPROP_CORNER,corner);
   if(g_themeId==RM_THEME_MONO) ObjectSetInteger(0,n,OBJPROP_BORDER_COLOR,TH_BEVEL_LT);   // v110 P3
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   // v36 (Change 3): همه‌ی دکمه‌های پنل حالا Bold هستن برای خوانایی بهتر - یه تغییر اینجا کافیه،
   // چون همه‌ی ۳۴ دکمه‌ی پنل از همین تابع مشترک ساخته می‌شن (نیازی به دست زدن تک‌تک محل صداشون نیست).
   ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
   FitBtnFontHalf(n,t,bw,sz);
   // v45 (Item 6): همون منطق - یه تغییر اینجا برای Z-order هر ۳۴ دکمه رو هم‌زمان بالا می‌بره.
   // BTN_MARKET/BTN_PENDING بلافاصله بعد از این فراخوانی خودشون صریحاً به PANEL_ZORDER_FG_TOP
   // ست می‌شن (BUG-031) - این مقدار پیش‌فرض فقط برای بقیه‌ی ۳۲ دکمه معتبر می‌مونه.
   ObjectSetInteger(0,n,OBJPROP_ZORDER, PANEL_ZORDER_FG);
}


void Lbl(string n,int x,int y,string t,color c,int sz=7,bool bold=false)
{
   ObjectCreate(0,n,OBJ_LABEL,0,0,0);
   ObjectSetInteger(0,n,OBJPROP_XDISTANCE,x); ObjectSetInteger(0,n,OBJPROP_YDISTANCE,y);
   ObjectSetString(0,n,OBJPROP_TEXT,t);        ObjectSetInteger(0,n,OBJPROP_COLOR,c);
   ObjectSetInteger(0,n,OBJPROP_FONTSIZE,sz);  ObjectSetInteger(0,n,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(0,n,OBJPROP_SELECTABLE,false);
   if(bold) ObjectSetString(0,n,OBJPROP_FONT,"Arial Bold");
}

