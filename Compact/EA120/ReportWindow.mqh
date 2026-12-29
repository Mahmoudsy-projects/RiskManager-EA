void CompactReport(){
   int corner=CORNER_LEFT_UPPER;
   int bx=reportX+GP,cy=reportY+SC(24),cw=reportW-2*GP;
   RectC(P+"REPORT_FRAME",reportX,reportY,reportW,reportH,TH_PANEL_BG,corner);
   CompactHeader("Report",reportX,reportY,reportW);
   BtnC(P+"REP_X",reportX+reportW-SC(21),reportY,SC(21),SC(21),"X",TH_TAB,corner,7);
      BtnC(P+"BTN_PERF", bx, cy, cw, PERF_HDR_H, "Performance", TH_DRAWER, corner, 8);   // v110 P2: static header (no collapse)
      cy += PERF_HDR_H;

      {
         cy += SC(3);  // v32: scaled drawer top padding
         int perfBoxH = PERF_ROW_H*3 + PERF_BOX_PAD*2;
         RectC(P+"BG_PERF", bx, cy, cw, perfBoxH, TH_BOX_BG, corner);
         // v29 (Part 3): each row split into two label objects so only the P/L percentage can
         // follow the grey/orange/red 3-state rule while the Trade R and RB figures stay
         // permanently grey (they have no limit/lock tied to them). Left segment holds the
         // "<Period> P/L: x.xx%" text (colored), right segment holds "x.xR   RB x.x" (always
         // CLR_NEUTRAL). PERF_PCT_W splits the shared row width between the two.
         int pctW = (int)(cw*PERF_PCT_W_RATIO), rbW = cw-pctW;
         LblCC(P+"L_DPL",    bx,      cy+PERF_BOX_PAD,              pctW, PERF_ROW_H, PadR("Daily",7)+PadL("+0.00",5)+"%",   CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_DPL_RB", bx+pctW, cy+PERF_BOX_PAD,              rbW,  PERF_ROW_H, PadL("+0.0",4)+"R "+PadL("+0.0",4)+"RB", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_WDD",    bx,      cy+PERF_BOX_PAD+PERF_ROW_H,   pctW, PERF_ROW_H, PadR("Weekly",7)+PadL("+0.00",5)+"%",  CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_WDD_RB", bx+pctW, cy+PERF_BOX_PAD+PERF_ROW_H,   rbW,  PERF_ROW_H, PadL("+0.0",4)+"R "+PadL("+0.0",4)+"RB", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_MDD",    bx,      cy+PERF_BOX_PAD+PERF_ROW_H*2, pctW, PERF_ROW_H, PadR("Monthly",7)+PadL("+0.00",5)+"%", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_MDD_RB", bx+pctW, cy+PERF_BOX_PAD+PERF_ROW_H*2, rbW,  PERF_ROW_H, PadL("+0.0",4)+"R "+PadL("+0.0",4)+"RB", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         // v36 (Change 1): فونت مونواسپیس (Consolas) روی هر ۶ آبجکت ردیف Performance - چون
         // SetLbl() فقط TEXT/COLOR رو آپدیت می‌کنه نه FONT، همین یه بار در BuildPanel() کافیه.
         // با فونت متغیر-عرض قبلی (Arial پیش‌فرض)، حتی متن پد شده هم تراز نمی‌موند چون هر کاراکتر
         // عرض متفاوتی داشت؛ با فونت مونواسپیس هر کاراکتر عرض یکسان داره پس عمود هم ستون‌ها می‌افتن.
         ObjectSetString(0, P+"L_DPL",    OBJPROP_FONT, "Consolas");
         ObjectSetString(0, P+"L_DPL_RB", OBJPROP_FONT, "Consolas");
         ObjectSetString(0, P+"L_WDD",    OBJPROP_FONT, "Consolas");
         ObjectSetString(0, P+"L_WDD_RB", OBJPROP_FONT, "Consolas");
         ObjectSetString(0, P+"L_MDD",    OBJPROP_FONT, "Consolas");
         ObjectSetString(0, P+"L_MDD_RB", OBJPROP_FONT, "Consolas");
         cy += perfBoxH + GP;
      }
      // v35 (Utility Phase A, Part 2): "Trading Reports" drawer - second module, directly below
      // Tools. Same collapsible header mechanic (BtnC toggle, full rebuild on click - see
      // OnChartEvent()). Defaults CLOSED, like Tools (not Performance).
      BtnC(P+"BTN_REPORTS", bx, cy, cw, REPORTS_HDR_H, "Trading Reports", TH_DRAWER, corner, 8);   // v110 P2: static header
      cy += REPORTS_HDR_H;

      {
         cy += SC(3);  // v32-style scaled drawer top padding, same as Tools/Performance

         // Daily/Weekly/Monthly tab row - three equal thirds, selected tab highlighted blue-grey
         // (same accent used elsewhere for a non-forbidden-zone "selected" state, distinct from
         // the toggle teal and the action-button greys). Actual color/text refresh on click is
         // handled by UpdateReportsDisplay() (no full rebuild needed - see OnChartEvent()).
         int repTabW1 = (cw-2*GP)/3;
         int repTabW2 = repTabW1;
         int repTabW3 = cw-2*GP-repTabW1-repTabW2;
         BtnC(P+"BTN_REP_DAILY", bx, cy, repTabW1, REPORTS_TAB_H, "DAILY",
              (g_reportsPeriod==0) ? TH_SEL_BLUE : TH_BTN_DARK, corner, 7);
         BtnC(P+"BTN_REP_WEEKLY", bx+repTabW1+GP, cy, repTabW2, REPORTS_TAB_H, "WEEKLY",
              (g_reportsPeriod==1) ? TH_SEL_BLUE : TH_BTN_DARK, corner, 7);
         BtnC(P+"BTN_REP_MONTHLY", bx+repTabW1+GP+repTabW2+GP, cy, repTabW3, REPORTS_TAB_H, "MONTHLY",
              (g_reportsPeriod==2) ? TH_SEL_BLUE : TH_BTN_DARK, corner, 7);
         cy += REPORTS_TAB_H + GP;

         // Merged stats box - REPORTS_ROW_COUNT rows x 2 metrics each, same "one shared RectC
         // background, split label objects per row" pattern as BG_PERF above. All six metric
         // labels are CLR_NEUTRAL always - this is a statistical report box, not a limit/lock
         // display, so the grey/orange/red 3-state rule (WARN_RATIO etc.) intentionally does not
         // apply here (see UpdateReportsDisplay()).
         int repBoxH = REPORTS_ROW_COUNT*REPORTS_ROW_H + REPORTS_BOX_PAD*2;
         RectC(P+"BG_REPORTS", bx, cy, cw, repBoxH, TH_BOX_BG, corner);
         // v45 (Mahmoud feedback after Item 5): DD row got longer once "(-X.X%)" was added, so the
         // left column now reads cramped/flush against the box's left edge while the right column
         // (shorter PF/Exp/Trades strings) leaves visible spare room on the right - all 6 items
         // nudged right together by a small inset to use that spare room, box itself (bx/cw) unchanged.
         int repInset = SC(10);
         int repX     = bx + repInset;
         int repColW  = cw/2;
         LblCC(P+"L_REP_WINRATE", repX,         cy+REPORTS_BOX_PAD,                 repColW,        REPORTS_ROW_H, "Win Rate: --", CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_PF",      repX+repColW, cy+REPORTS_BOX_PAD,                 cw-repColW-repInset, REPORTS_ROW_H, "PF: --",       CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_AVGRR",   repX,         cy+REPORTS_BOX_PAD+REPORTS_ROW_H,   repColW,        REPORTS_ROW_H, "Avg R:R: --",  CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_EXP",     repX+repColW, cy+REPORTS_BOX_PAD+REPORTS_ROW_H,   cw-repColW-repInset, REPORTS_ROW_H, "Exp: --",      CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_DD",      repX,         cy+REPORTS_BOX_PAD+REPORTS_ROW_H*2, repColW,        REPORTS_ROW_H, "DD: --",       CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_COUNT",   repX+repColW, cy+REPORTS_BOX_PAD+REPORTS_ROW_H*2, cw-repColW-repInset, REPORTS_ROW_H, "Trades: --",   CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         cy += repBoxH + GP;
      }
}
