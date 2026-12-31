void CompactReport(){
   // Allocate scaled pixels once. The second header absorbs integer rounding.
   int space=reportH-SC(24)-2*SC(3)-3*GP-2*(PERF_BOX_PAD+REPORTS_BOX_PAD);
   int weight=PERF_HDR_H+REPORTS_HDR_H+REPORTS_TAB_H+3*PERF_ROW_H+REPORTS_ROW_COUNT*REPORTS_ROW_H;
   double factor=(double)space/weight;
   int perfHeader=(int)MathRound(PERF_HDR_H*factor);
   int tabH=(int)MathRound(REPORTS_TAB_H*factor);
   int perfRow=(int)MathRound(PERF_ROW_H*factor);
   int statsRow=(int)MathRound(REPORTS_ROW_H*factor);
   int statsHeader=space-perfHeader-tabH-3*perfRow-REPORTS_ROW_COUNT*statsRow;
   int corner=CORNER_LEFT_UPPER;
   int bx=reportX+GP,cy=reportY+SC(24),cw=reportW-2*GP;
   RectC(P+"REPORT_FRAME",reportX,reportY,reportW,reportH,TH_PANEL_BG,corner);
   CompactHeader("Report",reportX,reportY,reportW);
   BtnC(P+"REP_X",reportX+reportW-SC(21),reportY,SC(21),SC(21),"X",TH_TAB,corner,7);
      BtnC(P+"BTN_PERF", bx, cy, cw, perfHeader, "Performance", TH_DRAWER, corner, 8);   // v110 P2: static header (no collapse)
      cy += perfHeader;

      {
         cy += SC(3);  // v32: scaled drawer top padding
         int perfBoxH = perfRow*3 + PERF_BOX_PAD*2;
         RectC(P+"BG_PERF", bx, cy, cw, perfBoxH, TH_BOX_BG, corner);
         // v29 (Part 3): each row split into two label objects so only the P/L percentage can
         // follow the grey/orange/red 3-state rule while the Trade R and RB figures stay
         // permanently grey (they have no limit/lock tied to them). Left segment holds the
         // "<Period> P/L: x.xx%" text (colored), right segment holds "x.xR   RB x.x" (always
         // CLR_NEUTRAL). PERF_PCT_W splits the shared row width between the two.
         int pctW = (int)(cw*PERF_PCT_W_RATIO), rbW = cw-pctW;
         LblCC(P+"L_DPL",    bx,      cy+PERF_BOX_PAD,              pctW, perfRow, PadR("Daily",7)+PadL("+0.00",5)+"%",   CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_DPL_RB", bx+pctW, cy+PERF_BOX_PAD,              rbW,  perfRow, PadL("+0.0",4)+"R "+PadL("+0.0",4)+"RB", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_WDD",    bx,      cy+PERF_BOX_PAD+perfRow,   pctW, perfRow, PadR("Weekly",7)+PadL("+0.00",5)+"%",  CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_WDD_RB", bx+pctW, cy+PERF_BOX_PAD+perfRow,   rbW,  perfRow, PadL("+0.0",4)+"R "+PadL("+0.0",4)+"RB", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_MDD",    bx,      cy+PERF_BOX_PAD+perfRow*2, pctW, perfRow, PadR("Monthly",7)+PadL("+0.00",5)+"%", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
         LblCC(P+"L_MDD_RB", bx+pctW, cy+PERF_BOX_PAD+perfRow*2, rbW,  perfRow, PadL("+0.0",4)+"R "+PadL("+0.0",4)+"RB", CLR_NEUTRAL, PERF_MONO_FONT, false, corner, 0);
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
      BtnC(P+"BTN_REPORTS", bx, cy, cw, statsHeader, "Trading Reports", TH_DRAWER, corner, 8);   // v110 P2: static header
      cy += statsHeader;

      {
         cy += SC(3);  // v32-style scaled drawer top padding, same as Tools/Performance

         // Daily/Weekly/Monthly tab row - three equal thirds, selected tab highlighted blue-grey
         // (same accent used elsewhere for a non-forbidden-zone "selected" state, distinct from
         // the toggle teal and the action-button greys). Actual color/text refresh on click is
         // handled by UpdateReportsDisplay() (no full rebuild needed - see OnChartEvent()).
         int repTabW1 = (cw-2*GP)/3;
         int repTabW2 = repTabW1;
         int repTabW3 = cw-2*GP-repTabW1-repTabW2;
         BtnC(P+"BTN_REP_DAILY", bx, cy, repTabW1, tabH, "DAILY",
              (g_reportsPeriod==0) ? TH_SEL_BLUE : TH_BTN_DARK, corner, 7);
         BtnC(P+"BTN_REP_WEEKLY", bx+repTabW1+GP, cy, repTabW2, tabH, "WEEKLY",
              (g_reportsPeriod==1) ? TH_SEL_BLUE : TH_BTN_DARK, corner, 7);
         BtnC(P+"BTN_REP_MONTHLY", bx+repTabW1+GP+repTabW2+GP, cy, repTabW3, tabH, "MONTHLY",
              (g_reportsPeriod==2) ? TH_SEL_BLUE : TH_BTN_DARK, corner, 7);
         cy += tabH + GP;

         // Merged stats box - REPORTS_ROW_COUNT rows x 2 metrics each, same "one shared RectC
         // background, split label objects per row" pattern as BG_PERF above. All six metric
         // labels are CLR_NEUTRAL always - this is a statistical report box, not a limit/lock
         // display, so the grey/orange/red 3-state rule (WARN_RATIO etc.) intentionally does not
         // apply here (see UpdateReportsDisplay()).
         int repBoxH = REPORTS_ROW_COUNT*statsRow + REPORTS_BOX_PAD*2;
         RectC(P+"BG_REPORTS", bx, cy, cw, repBoxH, TH_BOX_BG, corner);
         // v45 (Mahmoud feedback after Item 5): DD row got longer once "(-X.X%)" was added, so the
         // left column now reads cramped/flush against the box's left edge while the right column
         // (shorter PF/Exp/Trades strings) leaves visible spare room on the right - all 6 items
         // nudged right together by a small inset to use that spare room, box itself (bx/cw) unchanged.
         int repInset = SC(10);
         int repX     = bx + repInset;
         int repColW  = cw/2;
         LblCC(P+"L_REP_WINRATE", repX,         cy+REPORTS_BOX_PAD,                 repColW,        statsRow, "Win Rate: --", CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_PF",      repX+repColW, cy+REPORTS_BOX_PAD,                 cw-repColW-repInset, statsRow, "PF: --",       CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_AVGRR",   repX,         cy+REPORTS_BOX_PAD+statsRow,   repColW,        statsRow, "Avg R:R: --",  CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_EXP",     repX+repColW, cy+REPORTS_BOX_PAD+statsRow,   cw-repColW-repInset, statsRow, "Exp: --",      CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_DD",      repX,         cy+REPORTS_BOX_PAD+statsRow*2, repColW,        statsRow, "DD: --",       CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         LblCC(P+"L_REP_COUNT",   repX+repColW, cy+REPORTS_BOX_PAD+statsRow*2, cw-repColW-repInset, statsRow, "Trades: --",   CLR_NEUTRAL, REPORTS_ROW_FONT, false, corner, 0);
         cy += repBoxH + GP;
      }
}
