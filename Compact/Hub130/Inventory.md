# Hub 1.29 → 1.30 · source inventory
Baseline 193f1c2. Line numbers refer to Compact/Hub129. Object creation sites include dynamic names. The reference records controls, inputs, persistent keys, events and keyboard / mouse dispatch.

## ExecutiveHub_v1.29.mq4

```text
63 #include "RM_SessionTime.mqh"
67 enum ENUM_ConnSource
73 enum ENUM_DISPLAY_MODE
81 input color DefaultColorA      = clrSilver;
82 input color DefaultColorB      = clrDimGray;
83 input color DefaultColorC      = clrTurquoise;
84 input color DefaultColorD      = clrLightPink;
85 input int   DefaultBorderWidth = 2;
86 input color DefaultPathColor   = clrBlue;
87 input int   DefaultPathWidth   = 2;
88 input color DefaultLineColor   = clrRed;
89 input int   DefaultLineWidth   = 3;
90 input color DefaultPath2Color  = clrRed;
91 input int   DefaultPath2Width  = 2;
92 input color DefaultLine2Color  = clrBlue;
93 input int   DefaultLine2Width  = 3;
94 input int   PanelTopY          = 29;
95 input int   PanelWidth         = 195;
96 input int   BtnHeight          = 22;
97 input int   BtnGap             = 4;
98 input int   MasterBtnWidth     = 58;
103 input int   BtnWidth           = 90;
114 input double HubMaxWidthFraction = 0.60;
142 #define BTNWIDTH_FLOOR       62
143 #define MASTERBTNWIDTH_FLOOR 42
144 #define BTNGAP_FLOOR         2
145 #define LABELBTNWIDTH_FLOOR  36
148 input int   LabelDefaultFontSize  = 10;
149 input color LabelDefaultColor     = clrDimGray;
150 input int   LabelBtnHeight        = 18;
151 input int   LabelBtnWidth         = 52;
154 input int     POC_BucketCount           = 100;
155 input double  POC_ExhaustionSegmentPct  = 25.0;
156 input color   POC_LineColor       = clrDodgerBlue;
157 input int     POC_LineWidth       = 3;
158 input color   POC_LVN_Color       = clrLightSkyBlue;
159 input int     POC_LVN_Width       = 1;
160 input color   POC_Exhaustion_Color = clrDeepPink;
161 input int     POC_Exhaustion_Width = 4;
162 input int     POC_LabelFontSize   = 9;
163 input int     POC_LabelRightMargin = 8;
164 input int     POC_LabelAboveLineGap = 4;
173 input color WMAP_ColorExtreme       = clrSilver;
174 input color WMAP_ColorExtreme_Light = clrDimGray;
175 input color WMAP_ColorInner         = clrDimGray;
176 input color WMAP_ColorInner_Light   = clrGray;
177 input color WMAP_ColorExtension     = clrGainsboro;
178 input color WMAP_ColorExtension_Light = C'40,40,40';
179 input bool  WMAP_ShowInnerLevels = true;
180 input bool  WMAP_ShowExtensions  = true;
181 input bool  WMAP_ShowLabels      = true;
182 input int   WMAP_LabelXOffset    = 6;
183 input int   WMAP_FontSize        = 8;
186 input bool   SOB_EnableTokyo         = true;
187 input bool   SOB_EnableLondon        = false;
188 input bool   SOB_EnableNewYork       = false;
191 input string SOB_TokyoStart          = "09:00";
192 input string SOB_TokyoEnd            = "10:00";
193 input color  SOB_TokyoColor          = clrYellow;
194 input string SOB_LondonStart         = "08:00";
195 input string SOB_LondonEnd           = "09:00";
196 input color  SOB_LondonColor         = clrLimeGreen;
197 input string SOB_NewYorkStart        = "08:30";
198 input string SOB_NewYorkEnd          = "09:30";
199 input color  SOB_NewYorkColor        = clrBlue;
200 input int    SOB_ProjectionLevels       = 3;
201 input bool   SOB_ShowOpeningBox         = true;
202 input bool   SOB_ShowProjectionLevels   = true;
203 input bool   SOB_CurrentDayOnly         = true;
204 input int    SOB_ShowLastXDays          = 30;
205 input int    SOB_OpeningFillTransparency = 70;
206 input int    SOB_ProjectionLineWidth    = 1;
207 input int    SOB_EdgeLineWidth          = 2;
208 input ENUM_TIMEFRAMES SOB_BaseTimeframe = PERIOD_M5;
211 input string NYE_NewYorkStart           = "09:00";
212 input string NYE_NewYorkEnd             = "18:00";
213 input color  NYE_EdgeColor              = clrDodgerBlue;
214 input int    NYE_EdgeLineWidth          = 1;
215 input ENUM_TIMEFRAMES NYE_BaseTimeframe = PERIOD_M5;
218 input ENUM_TIMEFRAMES MTFCP_PreviewTF      = PERIOD_H1;
219 input int             MTFCP_CandleCount   = 3;
220 input int             MTFCP_GapPx         = 270;
221 input int             MTFCP_SlotWidthPx   = 52;
222 input double          MTFCP_BodyWidthRatio = 0.65;
223 input bool             MTFCP_ShowCountdown = true;
224 input bool             MTFCP_ShowLiveConnector = true;
225 input ENUM_ConnSource  MTFCP_ConnectorSource = CONN_SRC_LAST_CLOSED;
226 input color            MTFCP_BullColorInp     = clrNONE;
227 input color            MTFCP_BearColorInp     = clrNONE;
228 input color            MTFCP_LabelColorInp    = clrNONE;
229 input bool             MTFCP_DimHistorical = true;
230 input color            MTFCP_HistoricalColorInp = clrNONE;
231 input bool             MTFCP_AutoEnableChartShift = true;
232 input bool             MTFCP_EnsureContrast = true;
233 input int              MTFCP_ContrastMinDiff = 45;
234 input int              MTFCP_ContrastShift   = 90;
235 input bool             MTFCP_Debug         = false;
238 input ENUM_DISPLAY_MODE EMA_DisplayMode = Mode_FourLines;
239 input int EMA1_Period = 10;
240 input int EMA2_Period = 20;
241 input int EMA3_Period = 60;
242 input int EMA4_Period = 240;
243 input double EMA_Mode3_GapFilter    = 0.001;
244 input color  EMA_Mode3_BullishColor = clrSeaGreen;
245 input color  EMA_Mode3_BearishColor = clrIndianRed;
246 input color  EMA_Mode3_NeutralColor = clrGray;
249 #define PFX          "DrawPanel_"
250 #define BTN_FA       PFX+"Btn_FillA"
251 #define BTN_FB       PFX+"Btn_FillB"
252 #define BTN_FC       PFX+"Btn_FillC"
253 #define BTN_FD       PFX+"Btn_FillD"
254 #define BTN_HA       PFX+"Btn_HollowA"
255 #define BTN_HB       PFX+"Btn_HollowB"
256 #define BTN_PATH     PFX+"Btn_Path"
257 #define BTN_LINE     PFX+"Btn_Line"
261 #define BTN_HLINE    PFX+"Btn_HLine"
262 #define BTN_DASH     PFX+"Btn_Dash"
263 #define BTN_PATH2    PFX+"Btn_Path2"
264 #define BTN_LINE2    PFX+"Btn_Line2"
265 #define BTN_MEASURE  PFX+"Btn_Measure"
266 #define MEASURE_PREVIEW_NAME PFX+"MeasurePreview"
267 #define BTN_MASTER_DRAW PFX+"Btn_MasterDraw"
268 #define PREVIEW_NAME PFX+"Preview"
269 #define PATH_PREVIEW_NAME PFX+"PathPreview"
270 #define LINE_PREVIEW_NAME PFX+"LinePreview"
273 #define LABEL_PREVIEW_NAME PFX+"LabelPreview"
274 #define TOOL_COUNT 2
275 #define TOOL_COUNT_ITEMS 12
276 #define IND_COUNT 16
277 #define IND_GRID_COUNT 14
280 #define BTN_MASTER_LABELS PFX+"Btn_MasterLabels"
283 #define LABEL_COUNT      18
284 #define LABEL_GRID_COUNT 16
285 #define LABEL_MAX_CHARS  20
286 #define HUB_LABELS_FILE    "RM_HubLabels.txt"
287 #define HUB_LABELS_BACKUP  "RM_HubLabels_backup.txt"
288 #define HUB_LABELS_VERSION 116
289 #define GV_HUB_LABELS_VERSION "RM_HubLabelsVer"
290 string LabelList[LABEL_COUNT];
323 LabelList[i] = HubLabelDefault(i);
349 LabelList[slot - 1] = text;
362 GlobalVariableSet(GV_HUB_LABELS_VERSION, HUB_LABELS_VERSION);
369 GlobalVariableSet(GV_HUB_LABELS_VERSION, HUB_LABELS_VERSION);
391 #define BTN_MASTER_INDICATOR PFX+"Btn_MasterIndicator"
396 #define BTN_MASTER_THEME PFX+"Btn_MasterTheme"
397 #define BTN_THEME_ORIG   PFX+"Btn_Theme_Orig"
398 #define THEME_COUNT      10
399 #define THEME_GRID_COUNT 7
400 #define THEME_KEEP       ((color)0x02000000)
401 #define THEME_ORIG_NAME  PFX+"ThemeOrig"
404 #define BTN_THEME_CUSTOM PFX+"Btn_Theme_Custom"
405 #define BTN_THEME_CSAVE  PFX+"Btn_Theme_CSave"
406 #define BTN_THEME_CRESET PFX+"Btn_Theme_CReset"
407 #define THEME_CUSTOM_IDX 99
408 #define GV_CUSTOM_SET    (PFX + "CustThm_Set")
409 #define GV_CUSTOM_FL     (PFX + "CustThm_Fl")
427 #define THEME_CONTRAST_MIN_DIFF 45
458 input color  HubBgColor     = C'22,25,35';
459 input color  HubBorderColor = C'50,54,68';
461 enum EHubDesign { HUB_DESIGN_CLASSIC = 0, HUB_DESIGN_MONO = 1 };
462 input EHubDesign HubDesign = HUB_DESIGN_MONO;
469 #define CLR_SUBTOGGLE_ACTIVE HubClrActive()
470 #define CLR_INACTIVE_GRAY HubClrInactive()
481 #define HUB_BG_NAME    PFX+"HubBg"
494 #define PANEL_ZORDER_BG      1000000
495 #define PANEL_ZORDER_FG      1000001
496 #define PANEL_ZORDER_FG_TOP  1000002
501 #define POC_PFX          "POC_"
502 #define POC_LINE_POC     POC_PFX+"POC"
503 #define POC_LINE_LVN     POC_PFX+"LVN"
504 #define POC_LINE_EXH     POC_PFX+"Exhaustion"
505 #define POC_LBL_POC      POC_PFX+"POC_Label"
506 #define POC_LBL_LVN      POC_PFX+"LVN_Label"
507 #define POC_LBL_EXH      POC_PFX+"Exhaustion_Label"
508 #define POC_TRACK_VLINE  POC_PFX+"TrackLine"
509 #define POC_TRACK_LABEL  POC_PFX+"TrackLabel"
510 #define BTN_POC          PFX+"Btn_POC"
512 enum POC_STATE_ENUM { POC_IDLE, POC_WAIT_FIRST_CLICK, POC_WAIT_SECOND_CLICK };
521 #define WMAP_PFX "WMAP_"
522 #define BTN_WMAP PFX+"Btn_WMAP"
527 #define SOB_PFX "SOB_"
528 #define BTN_SOB  PFX+"Btn_SOB"
533 #define NYE_PFX "NYE_"
534 #define BTN_NYE  PFX+"Btn_NYE"
539 #define MTFCP_PFX "MTFCP_"
540 #define BTN_MTFCP PFX+"Btn_MTFCP"
550 #define BTN_EMA10    PFX+"Btn_EMA10"
551 #define BTN_EMA20    PFX+"Btn_EMA20"
552 #define BTN_EMA60    PFX+"Btn_EMA60"
553 #define BTN_EMA240   PFX+"Btn_EMA240"
587 if(name == LABEL_PREVIEW_NAME || name == HUB_BG_NAME || StringFind(name,PFX+"BTN_")==0) return(true);
588 if(StringFind(name, "Btn_") >= 0) return(true);
600 ObjectDelete(0, BTN_MASTER_DRAW);
601 ObjectDelete(0, BTN_MASTER_LABELS);
602 ObjectDelete(0, BTN_MASTER_INDICATOR);
603 ObjectDelete(0, BTN_MASTER_THEME);
606 ObjectDelete(0, BTN_THEME_ORIG);
607 ObjectDelete(0, BTN_THEME_CUSTOM); ObjectDelete(0, BTN_THEME_CSAVE); ObjectDelete(0, BTN_THEME_CRESET);
609 string toolNames[TOOL_COUNT_ITEMS] = {BTN_FA, BTN_FB, BTN_FC, BTN_FD, BTN_HA, BTN_HB, BTN_PATH, BTN_LINE, BTN_PATH2, BTN_LINE2, BTN_HLINE, BTN_DASH};
612 ObjectDelete(0, BTN_MEASURE);
617 string indicatorBtns[IND_COUNT] = {BTN_POC, BTN_WMAP, BTN_SOB, BTN_NYE, BTN_MTFCP,
618 BTN_EMA10, BTN_EMA20, BTN_EMA60, BTN_EMA240, PFX+"BTN_HLDAILY", PFX+"BTN_HLWEEKLY", PFX+"BTN_HLMONTHLY", PFX+"BTN_FIBRMULT", PFX+"BTN_FIBMEASURE", PFX+"BTN_SESSLVL", PFX+"BTN_SW"};
653 enum DRAW_MODE { MODE_NONE, MODE_FILL_A, MODE_FILL_B, MODE_FILL_C, MODE_FILL_D, MODE_HOLLOW_A, MODE_HOLLOW_B, MODE_PATH, MODE_LINE, MODE_MEASURE, MODE_HLINE, MODE_DASH, MODE_PATH2, MODE_LINE2 };
656 enum CLICK_STATE { CLICK_IDLE, CLICK_WAIT_FIRST, CLICK_WAIT_SECOND };
663 bool     gShiftHeld = false;
714 #define HUB_AUTO_MINIMIZE_IDLE_SECONDS 60
738 #include "Position.mqh"
740 #include "Levels.mqh"
741 #include "Migration.mqh"
742 #include "PointerPreview.mqh"
743 int OnInit()
932 void OnDeinit(const int reason)
934 ObjectDelete(0,PFX+"Btn_Grip"); ObjectDelete(0,PFX+"Btn_Reset");
937 ObjectDelete(0, BTN_FA);
938 ObjectDelete(0, BTN_FB);
939 ObjectDelete(0, BTN_FC);
940 ObjectDelete(0, BTN_FD);
941 ObjectDelete(0, BTN_HA);
942 ObjectDelete(0, BTN_HB);
943 ObjectDelete(0, BTN_PATH);
944 ObjectDelete(0, BTN_LINE);
945 ObjectDelete(0, BTN_HLINE);
946 ObjectDelete(0, BTN_DASH);
947 ObjectDelete(0, BTN_PATH2);
948 ObjectDelete(0, BTN_LINE2);
949 ObjectDelete(0, BTN_MEASURE);
951 ObjectDelete(0, BTN_MASTER_DRAW);
955 ObjectDelete(0, BTN_MASTER_LABELS);
959 ObjectDelete(0, BTN_MASTER_INDICATOR);
962 ObjectDelete(0, BTN_MASTER_THEME);
965 ObjectDelete(0, BTN_THEME_ORIG);
966 ObjectDelete(0, BTN_THEME_CUSTOM); ObjectDelete(0, BTN_THEME_CSAVE); ObjectDelete(0, BTN_THEME_CRESET);
972 ObjectDelete(0, BTN_POC);
978 ObjectDelete(0, BTN_WMAP);
983 ObjectDelete(0, BTN_SOB);
987 ObjectDelete(0, BTN_NYE);
991 ObjectDelete(0, BTN_MTFCP);
996 ObjectDelete(0, BTN_EMA10);
997 ObjectDelete(0, BTN_EMA20);
998 ObjectDelete(0, BTN_EMA60);
999 ObjectDelete(0, BTN_EMA240);
1002 int OnCalculate(const int rates_total, const int prev_calculated, const datetime &time[],
1093 void OnTimer()
1230 GlobalVariableSet(gvName, (double)(int)value);
1244 GlobalVariableSet(gvName, (double)value);
1258 GlobalVariableSet(gvName, value ? 1.0 : 0.0);
1298 GlobalVariableSet(gvName, active ? 1.0 : 0.0);
1313 HubSetBg(BTN_POC, active ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
1430 ObjectCreate(0, lineName, OBJ_TREND, 0, startTime, price, TimeCurrent() + PeriodSeconds() * 20, price);
1444 ObjectCreate(0, lblName, OBJ_LABEL, 0, 0, 0);
1479 ObjectCreate(0, POC_TRACK_VLINE, OBJ_VLINE, 0, t, 0);
1495 ObjectCreate(0, POC_TRACK_LABEL, OBJ_LABEL, 0, 0, 0);
1522 GlobalVariableSet(gvName, visible ? 1.0 : 0.0);
1527 HubSetBg(BTN_WMAP, wmapVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
1571 #define WMAP_MAX_EXTRA_STEPS 40
1698 ObjectCreate(0, name, OBJ_HLINE, 0, 0, price);
1715 ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
1786 GlobalVariableSet(gvName, visible ? 1.0 : 0.0);
1791 HubSetBg(BTN_SOB, sobVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
1914 ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, high, t2, low);
1928 ObjectCreate(0, name, OBJ_TEXT, 0, tMid, topPrice);
1940 ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
1953 ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
1977 GlobalVariableSet(gvName, visible ? 1.0 : 0.0);
1982 HubSetBg(BTN_NYE, nyeVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2043 ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, high, t2, low);
2056 ObjectCreate(0, name, OBJ_TREND, 0, t1, price, t2, price);
2069 ObjectCreate(0, name, OBJ_TEXT, 0, t, price);
2093 GlobalVariableSet(gvName, visible ? 1.0 : 0.0);
2098 HubSetBg(BTN_MTFCP, mtfcpVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2251 ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
2388 ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
2419 ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
2478 HubSetBg(BTN_EMA10, gShowEMA10  ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2479 HubSetBg(BTN_EMA20, gShowEMA20  ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2480 HubSetBg(BTN_EMA60, gShowEMA60  ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2481 HubSetBg(BTN_EMA240, gShowEMA240 ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2731 CreateOneButton(BTN_FA, "Shade 1", gColorA);
2732 CreateOneButton(BTN_FB, "Shade 2", gColorB);
2733 CreateOneButton(BTN_FC, "Shade 3", gColorC);
2734 CreateOneButton(BTN_FD, "Shade 4", gColorD);
2735 CreateOneButton(BTN_HA, "Rectangle 1", gColorA);
2736 CreateOneButton(BTN_HB, "Rectangle 2", gColorB);
2737 CreateOneButton(BTN_PATH, "Path", gPathColor);
2738 CreateOneButton(BTN_LINE, "Line", gLineColor);
2739 CreateOneButton(BTN_PATH2, "Path 2", gPath2Color);
2740 CreateOneButton(BTN_LINE2, "Line 2", gLine2Color);
2741 CreateOneButton(BTN_HLINE, "Horizontal Line", gHRayColor);
2742 ObjectSetInteger(0, BTN_HLINE, OBJPROP_FONTSIZE, 6);
2744 CreateOneButton(BTN_DASH, "Dash Line", gDashColor);
2748 CreateOneButton(BTN_MEASURE, "RANGE", CLR_INACTIVE_GRAY);
2752 CreateOneButton(BTN_POC, "POC", pocActive ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2753 CreateOneButton(BTN_WMAP, "WMAP", wmapVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2756 CreateOneButton(BTN_SOB, "SOB", sobVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2757 CreateOneButton(BTN_NYE, "NY-EDGE", nyeVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2760 CreateOneButton(BTN_MTFCP, "MTFCP", mtfcpVisible ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2761 CreateOneButton(BTN_EMA10, "EMA10", gShowEMA10 ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2762 CreateOneButton(BTN_EMA20, "EMA20", gShowEMA20 ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2763 CreateOneButton(BTN_EMA60, "EMA60", gShowEMA60 ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2764 CreateOneButton(BTN_EMA240, "EMA240", gShowEMA240 ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
2766 if(ObjectFind(0, BTN_MASTER_DRAW) < 0)
2768 ObjectCreate(0, BTN_MASTER_DRAW, OBJ_BUTTON, 0, 0, 0);
2769 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_CORNER, CORNER_LEFT_UPPER);
2770 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_XSIZE, g_effMasterBtnWidth);
2771 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_YSIZE, hubHeight);
2772 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_FONTSIZE, 7);
2773 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_COLOR, clrWhite);
2774 HubSetBg(BTN_MASTER_DRAW, HubClrMaster());
2775 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_SELECTABLE, false);
2776 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_HIDDEN, true);
2777 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_ZORDER, PANEL_ZORDER_FG);
2780 if(ObjectFind(0, BTN_MASTER_LABELS) < 0)
2782 ObjectCreate(0, BTN_MASTER_LABELS, OBJ_BUTTON, 0, 0, 0);
2783 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_CORNER, CORNER_LEFT_UPPER);
2784 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_XSIZE, g_effMasterBtnWidth);
2785 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_YSIZE, hubHeight);
2786 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_FONTSIZE, 7);
2787 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_COLOR, clrWhite);
2788 HubSetBg(BTN_MASTER_LABELS, HubClrMaster());
2789 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_SELECTABLE, false);
2790 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_HIDDEN, true);
2791 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_ZORDER, PANEL_ZORDER_FG);
2794 if(ObjectFind(0, BTN_MASTER_INDICATOR) < 0)
2796 ObjectCreate(0, BTN_MASTER_INDICATOR, OBJ_BUTTON, 0, 0, 0);
2797 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_CORNER, CORNER_LEFT_UPPER);
2798 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_XSIZE, g_effMasterBtnWidth);
2799 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_YSIZE, hubHeight);
2800 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_FONTSIZE, 7);
2801 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_COLOR, clrWhite);
2802 HubSetBg(BTN_MASTER_INDICATOR, HubClrMaster());
2803 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_SELECTABLE, false);
2804 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_HIDDEN, true);
2805 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_ZORDER, PANEL_ZORDER_FG);
2816 string names[TOOL_COUNT_ITEMS] = {BTN_FA, BTN_FB, BTN_FC, BTN_FD, BTN_HA, BTN_HB, BTN_PATH, BTN_LINE, BTN_PATH2, BTN_LINE2, BTN_HLINE, BTN_DASH};
2822 ObjectSetInteger(0, BTN_MEASURE, OBJPROP_TIMEFRAMES, tf);
2823 ObjectSetString(0, BTN_MASTER_DRAW, OBJPROP_TEXT, gDrawMinimized ? "Draw +" : "Draw −");
2824 HubSetBg(BTN_MASTER_DRAW, gDrawMinimized ? CLR_INACTIVE_GRAY : HubClrMaster());
2837 void CreateOneButton(string name, string text, color bg)
2841 ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
2885 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_XDISTANCE, xStart);
2886 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_YDISTANCE, hubTop);
2887 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_XSIZE, g_effMasterBtnWidth);
2888 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_XDISTANCE, xStart + 1 * (g_effMasterBtnWidth + g_effBtnGap));
2889 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_YDISTANCE, hubTop);
2890 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_XSIZE, g_effMasterBtnWidth);
2891 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_XDISTANCE, xStart + 2 * (g_effMasterBtnWidth + g_effBtnGap));
2892 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_YDISTANCE, hubTop);
2893 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_XSIZE, g_effMasterBtnWidth);
2895 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_XDISTANCE, xStart + 3 * (g_effMasterBtnWidth + g_effBtnGap));
2896 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_YDISTANCE, hubTop);
2897 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_XSIZE, g_effMasterBtnWidth);
2920 ObjectSetInteger(0, BTN_MEASURE, OBJPROP_XDISTANCE, xStart);
2921 ObjectSetInteger(0, BTN_MEASURE, OBJPROP_YDISTANCE, gridRow1YTools);
2922 ObjectSetInteger(0, BTN_MEASURE, OBJPROP_XSIZE, measureBtnWidth);
2926 string toolNames[TOOL_COUNT_ITEMS] = {BTN_FA, BTN_FB, BTN_FC, BTN_FD, BTN_HA, BTN_HB, BTN_PATH, BTN_LINE, BTN_PATH2, BTN_LINE2, BTN_HLINE, BTN_DASH};
2961 string indicatorBtns[IND_COUNT] = {BTN_POC, BTN_WMAP, BTN_SOB, BTN_NYE, BTN_MTFCP,
2962 BTN_EMA10, BTN_EMA20, BTN_EMA60, BTN_EMA240, PFX+"BTN_HLDAILY", PFX+"BTN_HLWEEKLY", PFX+"BTN_HLMONTHLY", PFX+"BTN_FIBRMULT", PFX+"BTN_FIBMEASURE", PFX+"BTN_SESSLVL", PFX+"BTN_SW"};
3134 string t[TOOL_COUNT_ITEMS] = {BTN_FA, BTN_FB, BTN_FC, BTN_FD, BTN_HA, BTN_HB, BTN_PATH, BTN_LINE, BTN_PATH2, BTN_LINE2, BTN_HLINE, BTN_DASH};
3138 a[n++] = BTN_MEASURE; a[n++] = BTN_MASTER_DRAW; a[n++] = BTN_MASTER_LABELS; a[n++] = BTN_MASTER_INDICATOR; a[n++] = BTN_MASTER_THEME;
3140 a[n++] = BTN_THEME_CUSTOM; a[n++] = BTN_THEME_CSAVE; a[n++] = BTN_THEME_CRESET;
3142 a[n++] = BTN_POC; a[n++] = BTN_WMAP; a[n++] = BTN_SOB; a[n++] = BTN_NYE; a[n++] = BTN_MTFCP;
3143 a[n++] = BTN_EMA10; a[n++] = BTN_EMA20; a[n++] = BTN_EMA60; a[n++] = BTN_EMA240;
3165 if(n==BTN_MASTER_DRAW) txt="Draw −";
3166 if(n==BTN_MASTER_LABELS) txt="Label −";
3167 if(n==BTN_MASTER_INDICATOR) txt="Ind −";
3168 if(n==BTN_MASTER_THEME) txt="Theme −";
3169 int pt=(n==BTN_HLINE || n==BTN_THEME_CUSTOM) ? 6 : 7;
3205 ObjectCreate(0, sh, OBJ_RECTANGLE_LABEL, 0, 0, 0);
3245 string grip=PFX+"Btn_Grip", reset=PFX+"Btn_Reset";
3247 if(ObjectFind(0,grip)<0) ObjectCreate(0,grip,OBJ_RECTANGLE_LABEL,0,0,0);
3254 CreateOneButton(reset,"R",HubBgNow());
3293 ObjectCreate(0, HUB_BG_NAME, OBJ_RECTANGLE_LABEL, 0, 0, 0);
3343 all[0] = BTN_FA; all[1] = BTN_FB; all[2] = BTN_FC; all[3] = BTN_FD;
3344 all[4] = BTN_HA; all[5] = BTN_HB; all[6] = BTN_PATH; all[7] = BTN_LINE; all[8] = BTN_PATH2; all[9] = BTN_LINE2; all[10] = BTN_HLINE; all[11] = BTN_DASH;
3369 HubSetBg(BTN_MEASURE, (mode == MODE_MEASURE) ? CLR_SUBTOGGLE_ACTIVE : CLR_INACTIVE_GRAY);
3492 return(PFX + "LblBtn_" + IntegerToString(idx));
3502 ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
3506 ObjectSetString(0, name, OBJPROP_TEXT, LabelList[i]);
3523 long tf = (gLabelsMinimized || LabelList[i] == "") ? OBJ_NO_PERIODS : OBJ_ALL_PERIODS;
3526 ObjectSetString(0, BTN_MASTER_LABELS, OBJPROP_TEXT, gLabelsMinimized ? "Label +" : "Label −");
3527 HubSetBg(BTN_MASTER_LABELS, gLabelsMinimized ? CLR_INACTIVE_GRAY : HubClrMaster());
3541 string indicatorBtnsAll[IND_COUNT] = {BTN_POC, BTN_WMAP, BTN_SOB, BTN_NYE, BTN_MTFCP,
3542 BTN_EMA10, BTN_EMA20, BTN_EMA60, BTN_EMA240, PFX+"BTN_HLDAILY", PFX+"BTN_HLWEEKLY", PFX+"BTN_HLMONTHLY", PFX+"BTN_FIBRMULT", PFX+"BTN_FIBMEASURE", PFX+"BTN_SESSLVL", PFX+"BTN_SW"};
3545 ObjectSetString(0, BTN_MASTER_INDICATOR, OBJPROP_TEXT, gIndicatorsMinimized ? "Ind +" : "Ind −");
3546 HubSetBg(BTN_MASTER_INDICATOR, gIndicatorsMinimized ? CLR_INACTIVE_GRAY : HubClrMaster());
3706 if(!ObjectCreate(0, THEME_ORIG_NAME, OBJ_LABEL, 0, 0, 0))
3759 GlobalVariableSet(PFX + "CustThm_c" + IntegerToString(i), (double)(long)c[i]);
3761 GlobalVariableSet(GV_CUSTOM_FL, (double)fl);
3762 GlobalVariableSet(GV_CUSTOM_SET, 1.0);
3771 GlobalVariableSet(GV_CUSTOM_SET, 0.0);
3892 return(PFX + "Btn_Theme_" + IntegerToString(i + 1));
3900 void Theme_CreateOneButton(string name, string text, int fontSize, string tip)
3903 ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
3918 if(ObjectFind(0, BTN_MASTER_THEME) < 0)
3920 ObjectCreate(0, BTN_MASTER_THEME, OBJ_BUTTON, 0, 0, 0);
3921 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_CORNER, CORNER_LEFT_UPPER);
3922 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_XSIZE, g_effMasterBtnWidth);
3923 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_YSIZE, hubHeight);
3924 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_FONTSIZE, 7);
3925 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_COLOR, clrWhite);
3926 HubSetBg(BTN_MASTER_THEME, HubClrMaster());
3927 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_SELECTABLE, false);
3928 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_HIDDEN, true);
3929 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_ZORDER, PANEL_ZORDER_FG);
3932 Theme_CreateOneButton(Theme_BtnName(i), IntegerToString(i + 1), 8, "Theme " + IntegerToString(i + 1));
3933 ObjectDelete(0, BTN_THEME_ORIG);
3934 Theme_CreateOneButton(BTN_THEME_CUSTOM, "Custom", 6, "Custom theme (your saved chart colours, same on all charts)");
3935 Theme_CreateOneButton(BTN_THEME_CSAVE,  "S", 7, "SAVE the current chart colours as Custom (set colours first with F8)");
3936 Theme_CreateOneButton(BTN_THEME_CRESET, "R", 7, "RESET: clear the saved Custom theme");
3959 if(ObjectFind(0, BTN_THEME_CUSTOM) >= 0)
3966 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_BORDER_COLOR, needB ? (color)(HubMono() ? C'122,122,122' : C'200,200,200') : cbg);
3967 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_BGCOLOR, cbg);
3968 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_COLOR, (Theme_Lum(cbg) > 140) ? clrBlack : clrWhite);
3970 string sbtn[2]; sbtn[0] = BTN_THEME_CSAVE; sbtn[1] = BTN_THEME_CRESET;
3985 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_TIMEFRAMES, tf);
3986 ObjectSetInteger(0, BTN_THEME_CSAVE,  OBJPROP_TIMEFRAMES, tf);
3987 ObjectSetInteger(0, BTN_THEME_CRESET, OBJPROP_TIMEFRAMES, tf);
3988 ObjectSetString(0, BTN_MASTER_THEME, OBJPROP_TEXT, gThemeMinimized ? "Theme +" : "Theme −");
3989 HubSetBg(BTN_MASTER_THEME, gThemeMinimized ? CLR_INACTIVE_GRAY : HubClrMaster());
4017 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_XDISTANCE, slotX);
4018 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_YDISTANCE, row1Y);
4019 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_XSIZE, cW);
4020 ObjectSetInteger(0, BTN_THEME_CUSTOM, OBJPROP_YSIZE, hubHeight);
4021 ObjectSetInteger(0, BTN_THEME_CSAVE, OBJPROP_XDISTANCE, slotX + cW + mg);
4022 ObjectSetInteger(0, BTN_THEME_CSAVE, OBJPROP_YDISTANCE, row1Y);
4023 ObjectSetInteger(0, BTN_THEME_CSAVE, OBJPROP_XSIZE, sW);
4024 ObjectSetInteger(0, BTN_THEME_CSAVE, OBJPROP_YSIZE, hubHeight);
4025 ObjectSetInteger(0, BTN_THEME_CRESET, OBJPROP_XDISTANCE, slotX + cW + mg + sW + mg);
4026 ObjectSetInteger(0, BTN_THEME_CRESET, OBJPROP_YDISTANCE, row1Y);
4027 ObjectSetInteger(0, BTN_THEME_CRESET, OBJPROP_XSIZE, rW);
4028 ObjectSetInteger(0, BTN_THEME_CRESET, OBJPROP_YSIZE, hubHeight);
4036 if(LabelList[i] == armedLabel)
4056 ObjectCreate(0, name, OBJ_TEXT, 0, t, p);
4065 void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
4068 if(id==CHARTEVENT_MOUSE_MOVE && PreviewActive() && pocState==POC_IDLE){
4069 gShiftHeld=((int)StringToInteger(sparam)&4)!=0;
4074 if(id==CHARTEVENT_OBJECT_CLICK && armedLabel!="" && sparam==LABEL_PREVIEW_NAME){
4082 if(id==CHARTEVENT_OBJECT_CLICK && g_fiboWaitingP2 &&
4084 MigratedEvent(CHARTEVENT_CLICK,(int)lparam,(int)dparam,"");
4087 if(id==CHARTEVENT_KEYDOWN && lparam==27 && armedLabel!=""){DisarmLabel();return;}
4088 if(id==CHARTEVENT_OBJECT_CLICK && sparam==PFX+"Btn_Reset"){
4097 if(id == CHARTEVENT_OBJECT_CLICK && StringFind(sparam, PFX) == 0)
4104 if(id == CHARTEVENT_OBJECT_CREATE && !IsHubPanelOwnedObject(sparam))
4107 if(id == CHARTEVENT_MOUSE_MOVE)
4110 gShiftHeld = (keyFlags & 4) != 0;
4116 if(id == CHARTEVENT_MOUSE_MOVE && (pocState == POC_WAIT_FIRST_CLICK || pocState == POC_WAIT_SECOND_CLICK))
4136 if(id == CHARTEVENT_OBJECT_DRAG)
4142 if(id == CHARTEVENT_CLICK)
4154 if(id == CHARTEVENT_CLICK && (pocState == POC_WAIT_FIRST_CLICK || pocState == POC_WAIT_SECOND_CLICK))
4184 if(id == CHARTEVENT_CHART_CHANGE) { viewPending=true; viewChangedAt=GetTickCount(); return; }
4186 if(id == CHARTEVENT_OBJECT_CLICK && (StringFind(sparam, PFX + "Path_") == 0 || StringFind(sparam, PFX + "Path2_") == 0))
4195 if(id == CHARTEVENT_OBJECT_CLICK && StringFind(sparam, PFX + "Range_") == 0)
4201 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_MASTER_DRAW)
4203 ObjectSetInteger(0, BTN_MASTER_DRAW, OBJPROP_STATE, false);
4228 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_MASTER_LABELS)
4230 ObjectSetInteger(0, BTN_MASTER_LABELS, OBJPROP_STATE, false);
4246 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_MASTER_INDICATOR)
4248 ObjectSetInteger(0, BTN_MASTER_INDICATOR, OBJPROP_STATE, false);
4265 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_MASTER_THEME)
4267 ObjectSetInteger(0, BTN_MASTER_THEME, OBJPROP_STATE, false);
4284 if(id == CHARTEVENT_OBJECT_CLICK && StringFind(sparam, PFX + "Btn_Theme_") == 0)
4289 if(sparam == BTN_THEME_CUSTOM)        { Theme_ApplyCustom();       return; }
4290 else if(sparam == BTN_THEME_CSAVE)    { Theme_CustomSaveCurrent(); return; }
4291 else if(sparam == BTN_THEME_CRESET)   { Theme_CustomReset();       return; }
4294 int themeNum = (int)StringToInteger(StringSubstr(sparam, StringLen(PFX + "Btn_Theme_")));
4303 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_POC)
4305 ObjectSetInteger(0, BTN_POC, OBJPROP_STATE, false);
4331 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_WMAP)
4333 ObjectSetInteger(0, BTN_WMAP, OBJPROP_STATE, false);
4347 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_SOB)
4349 ObjectSetInteger(0, BTN_SOB, OBJPROP_STATE, false);
4366 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_NYE)
4368 ObjectSetInteger(0, BTN_NYE, OBJPROP_STATE, false);
4385 if(id == CHARTEVENT_OBJECT_CLICK && sparam == BTN_MTFCP)
4387 ObjectSetInteger(0, BTN_MTFCP, OBJPROP_STATE, false);
4412 if(id == CHARTEVENT_OBJECT_CLICK && (sparam == BTN_EMA10 || sparam == BTN_EMA20 || sparam == BTN_EMA60 || sparam == BTN_EMA240))
4417 if(sparam == BTN_EMA10)  { gShowEMA10  = !gShowEMA10;  SavePersistedBool("ShowEMA10_v3",  gShowEMA10); }
4418 if(sparam == BTN_EMA20)  { gShowEMA20  = !gShowEMA20;  SavePersistedBool("ShowEMA20_v3",  gShowEMA20); }
4419 if(sparam == BTN_EMA60)  { gShowEMA60  = !gShowEMA60;  SavePersistedBool("ShowEMA60_v3",  gShowEMA60); }
4420 if(sparam == BTN_EMA240) { gShowEMA240 = !gShowEMA240; SavePersistedBool("ShowEMA240_v3", gShowEMA240); }
4430 if(id == CHARTEVENT_OBJECT_CLICK && sparam == LabelButtonName(i))
4436 if(armedLabel == LabelList[i])
4443 armedLabel = LabelList[i];
4452 if(id == CHARTEVENT_OBJECT_CLICK && (sparam == BTN_FA || sparam == BTN_FB || sparam == BTN_FC || sparam == BTN_FD || sparam == BTN_HA || sparam == BTN_HB || sparam == BTN_PATH || sparam == BTN_LINE || sparam == BTN_PATH2 || sparam == BTN_LINE2 || sparam == BTN_HLINE || sparam == BTN_DASH || sparam == BTN_MEASURE))
4459 if(sparam == BTN_FA)   clicked = MODE_FILL_A;
4460 if(sparam == BTN_FB)   clicked = MODE_FILL_B;
4461 if(sparam == BTN_FC)   clicked = MODE_FILL_C;
4462 if(sparam == BTN_FD)   clicked = MODE_FILL_D;
4463 if(sparam == BTN_HA)   clicked = MODE_HOLLOW_A;
4464 if(sparam == BTN_HB)   clicked = MODE_HOLLOW_B;
4465 if(sparam == BTN_PATH) clicked = MODE_PATH;
4466 if(sparam == BTN_LINE) clicked = MODE_LINE;
4467 if(sparam == BTN_PATH2) clicked = MODE_PATH2;
4468 if(sparam == BTN_LINE2) clicked = MODE_LINE2;
4469 if(sparam == BTN_HLINE) clicked = MODE_HLINE;
4470 if(sparam == BTN_DASH)  clicked = MODE_DASH;
4471 if(sparam == BTN_MEASURE) clicked = MODE_MEASURE;
4498 if(id == CHARTEVENT_OBJECT_CHANGE && StringFind(sparam, PFX + "Lbl_") == 0)
4515 if(id == CHARTEVENT_OBJECT_CHANGE && StringFind(sparam, PFX) == 0 && sparam != PREVIEW_NAME && sparam != PATH_PREVIEW_NAME && sparam != LINE_PREVIEW_NAME)
4652 if(id == CHARTEVENT_MOUSE_MOVE && (drawMode == MODE_PATH || drawMode == MODE_PATH2) && pathHasPoint)
4665 if(id == CHARTEVENT_MOUSE_MOVE && (drawMode == MODE_LINE || drawMode == MODE_LINE2 || drawMode == MODE_DASH) && clickState == CLICK_WAIT_SECOND)
4674 if(gShiftHeld)
4687 if(id == CHARTEVENT_MOUSE_MOVE && drawMode == MODE_MEASURE && clickState == CLICK_WAIT_SECOND)
4696 if(gShiftHeld)
4708 if(id == CHARTEVENT_MOUSE_MOVE && clickState == CLICK_WAIT_SECOND && drawMode != MODE_LINE && drawMode != MODE_LINE2 && drawMode != MODE_DASH && drawMode != MODE_MEASURE)
4721 if(id == CHARTEVENT_CLICK && (drawMode == MODE_PATH || drawMode == MODE_PATH2))
4732 if(id == CHARTEVENT_CLICK)
4785 if(gShiftHeld)
4796 if(gShiftHeld)
4829 ObjectCreate(0, PREVIEW_NAME, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
4892 ObjectCreate(0, name, OBJ_RECTANGLE, 0, t1, p1, t2, p2);
4941 ObjectCreate(0, PATH_PREVIEW_NAME, OBJ_TREND, 0, t1, p1, t2, p2);
4960 ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2);
5000 ObjectCreate(0, LINE_PREVIEW_NAME, OBJ_TREND, 0, t1, p1, t2, p2);
5022 ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t1 + ps, p1);
5041 ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2);
5059 ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2);
5076 ObjectCreate(0, name, OBJ_TREND, 0, t1, p1, t2, p2);
5106 #define MEAS_LEVEL_COUNT 7
5121 if(ObjectFind(0,n)<0) ObjectCreate(0,n,OBJ_TREND,0,t1,priceLevel,t2,priceLevel);
5138 if(ObjectFind(0,n)<0) ObjectCreate(0,n,OBJ_TEXT,0,0,0);
5153 if(ObjectFind(0,n)<0) ObjectCreate(0,n,OBJ_RECTANGLE,0,t1,priceA,t2,priceB);
```

## Levels.mqh

```text
1 #define KEYTIME_INTENSITY_MIN 5
2 #define KEYTIME_INTENSITY_MAX 80
3 input int InpKeyTimeIntensity=30;
4 #define LN_FIBOCURSOR "RMH124_CURSOR"
5 #define CLR_BTN_DEFAULT CLR_INACTIVE_GRAY
6 #define CLR_TOOLS_ACTIVE CLR_SUBTOGGLE_ACTIVE
8 void SetStatus(string msg,color c){ ObjectSetString(0,BTN_MASTER_INDICATOR,OBJPROP_TOOLTIP,msg); }
11 if(ObjectFind(0,n)<0) ObjectCreate(0,n,OBJ_HLINE,0,0,price);
57 if(ObjectFind(0,n)<0) ObjectCreate(0,n,OBJ_TEXT,0,0,0);
95 #define FIBO_ARM_MS     10000
106 #define FIBO_RMULT_PREVIEW   "RMH124LN_FIBO_RMULT_PREVIEW"
107 #define FIBO_MEASURE_PREVIEW "RMH124LN_FIBO_MEASURE_PREVIEW"
148 #define HL_LN_D1HIGH  "RMH124LN_DHIGH"
149 #define HL_LN_D1LOW   "RMH124LN_DLOW"
150 #define HL_LN_W1HIGH  "RMH124LN_WHIGH"
151 #define HL_LN_W1LOW   "RMH124LN_WLOW"
152 #define HL_LN_MN1HIGH "RMH124LN_MHIGH"
153 #define HL_LN_MN1LOW  "RMH124LN_MLOW"
156 #define HL_LN_D1CLOSE  "RMH124LN_DCLOSE"
161 #define HL_LN_D1OPEN   "RMH124LN_DOPEN"
164 #define HL_LBL_D1HIGH  "RMH124LB_DHIGH"
165 #define HL_LBL_D1LOW   "RMH124LB_DLOW"
166 #define HL_LBL_W1HIGH  "RMH124LB_WHIGH"
167 #define HL_LBL_W1LOW   "RMH124LB_WLOW"
168 #define HL_LBL_MN1HIGH "RMH124LB_MHIGH"
169 #define HL_LBL_MN1LOW  "RMH124LB_MLOW"
170 #define HL_LBL_D1CLOSE "RMH124LB_DCLOSE"
171 #define HL_LBL_D1OPEN  "RMH124LB_DOPEN"
173 #define FIBO_RMULT_OBJ "RMH124LN_FIBO_RMULT"
177 #define FIBO_MEASURE_OBJ "RMH124LN_FIBO_MEASURE"
291 if(ObjectFind(0,P+"BTN_FIBRMULT")>=0)  ObjectSetInteger(0,P+"BTN_FIBRMULT", OBJPROP_BGCOLOR, CLR_BTN_DEFAULT);
292 if(ObjectFind(0,P+"BTN_FIBMEASURE")>=0) ObjectSetInteger(0,P+"BTN_FIBMEASURE",OBJPROP_BGCOLOR, CLR_BTN_DEFAULT);
316 if(ObjectFind(0,P+"BTN_FIBRMULT")>=0) ObjectSetInteger(0,P+"BTN_FIBRMULT",OBJPROP_BGCOLOR,CLR_TOOLS_ACTIVE);
322 if(ObjectFind(0,P+"BTN_FIBMEASURE")>=0) ObjectSetInteger(0,P+"BTN_FIBMEASURE",OBJPROP_BGCOLOR,CLR_TOOLS_ACTIVE);
332 ObjectCreate(0, objName, OBJ_FIBO, 0, t1, p1, t2, p2);
426 ObjectCreate(0, objName, OBJ_FIBO, 0, t1, p1, t2, p2);
464 #define  SW_HISTORY_DAYS 30
466 #define  SW_BOX_PREFIX   "RMH124RC_SW_"
467 #define  SW_LBL_PREFIX   "RMH124LB_SW_"
474 #define  KEYTIME_MODE_FULL     0
475 #define  KEYTIME_MODE_COMPACT  1
476 #define  KEYTIME_MODE_WINDOW   2
489 #define KEYTIME_LINE_COUNT 16
624 #include "RM_News.mqh"
661 if(ObjectFind(0,lineName)<0) ObjectCreate(0,lineName,OBJ_VLINE,0,t1,0);
676 if(ObjectFind(0,lblName)<0) ObjectCreate(0,lblName,OBJ_TEXT,0,t1,priceTop);
860 GlobalVariableSet(GV_SW_ON, g_swOn ? 1.0 : 0.0);
861 GlobalVariableSet(GV_SW_MODE, (double)g_swMode);
895 #define  SL_MODE_COMPACT   0
896 #define  SL_MODE_EXPANDED  1
897 #define  SL_EXP_BLEND_PCT  30
898 #define  SL_HL_TF          PERIOD_M15
904 #define  SESSLVL_HISTORY_DAYS 30
905 #define  SESSLVL_BOX_PREFIX   "RMH124RC_SL_"
906 #define  SESSLVL_LBL_PREFIX   "RMH124LB_SL_"
1088 if(ObjectFind(0,boxName)<0) ObjectCreate(0,boxName,OBJ_RECTANGLE,0,t1,priceBot,t2,priceTop);
1101 if(ObjectFind(0,lblName)<0) ObjectCreate(0,lblName,OBJ_TEXT,0,tMid,priceTop);
1133 if(ObjectFind(0,boxName)<0) ObjectCreate(0,boxName,OBJ_RECTANGLE,0,t1,lo,t2,hi);
1146 if(ObjectFind(0,lblName)<0) ObjectCreate(0,lblName,OBJ_TEXT,0,tMid,hi);
1239 GlobalVariableSet(GV_SESSLVL_ON, g_sessLvlOn ? 1.0 : 0.0);
1240 GlobalVariableSet(GV_SESSLVL_MODE, (double)g_slMode);
```

## Migration.mqh

```text
1 string migratedNames[7]={PFX+"BTN_HLDAILY", PFX+"BTN_HLWEEKLY", PFX+"BTN_HLMONTHLY", PFX+"BTN_FIBRMULT", PFX+"BTN_FIBMEASURE", PFX+"BTN_SESSLVL", PFX+"BTN_SW"};
8 for(int i=0;i<7;i++) CreateOneButton(migratedNames[i],titles[i],CLR_INACTIVE_GRAY);
74 if(id==CHARTEVENT_OBJECT_CLICK){
114 if(id==CHARTEVENT_MOUSE_MOVE) return true;
115 if(id!=CHARTEVENT_CLICK && id!=CHARTEVENT_KEYDOWN) return false;
116 if(!CanOwnTools() || (id==CHARTEVENT_KEYDOWN && mx==27)){CancelFiboArm();return false;}
117 if(id == CHARTEVENT_CLICK && (g_fiboArmedRR || g_fiboArmedMeasure) && !IsOnPanel(mx,my))
```

## PointerPreview.mqh

```text
57 hintReady=ObjectCreate(0,LN_FIBOCURSOR,OBJ_LABEL,0,0,0) || ObjectFind(0,LN_FIBOCURSOR)>=0;
75 if(!ObjectCreate(0,n,OBJ_TEXT,0,t,p) && ObjectFind(0,n)<0) return;
```

## Position.mqh

```text
8 GlobalVariableSet(PosKey(panel)+"X",x);
9 GlobalVariableSet(PosKey(panel)+"Y",y);
50 ObjectCreate(0,n,OBJ_RECTANGLE_LABEL,0,0,0);
77 if(id==CHARTEVENT_OBJECT_CLICK || id==CHARTEVENT_CLICK){
82 if(id==CHARTEVENT_KEYDOWN && lp==27 && dragKey!=""){EndMove(false);return true;}
83 if(id!=CHARTEVENT_MOUSE_MOVE) return false;
113 string grip=PFX+"Btn_Grip";
```

## RM_News.mqh

```text
17 #define NEWS_URL          "https:
18 #define NEWS_FILE         "RM_News_USD.txt"
19 #define NEWS_PFX          "RMH124NW_"
20 #define NEWS_MAX          150
21 #define NEWS_REFRESH_SEC  3600
22 #define NEWS_RETRY_SEC    900
23 #define NEWS_CHECK_SEC    20
24 #define NEWS_GROUP_MAX    24
280 if(ObjectFind(0, ln) < 0) ObjectCreate(0, ln, OBJ_VLINE, 0, g_ngT[k], 0);
290 if(ObjectFind(0, tm) < 0) ObjectCreate(0, tm, OBJ_TEXT, 0, g_ngT[k], pTime);
303 if(ObjectFind(0, nm) < 0) ObjectCreate(0, nm, OBJ_TEXT, 0, g_ngT[k], pName);
```

## RM_SessionTime.mqh

```text
23 #define RM_SESSIONTIME_MQH
32 input int InpServerUtcOffsetMin = 180;
35 #define ST_GV_OFFSET_KEY "RM_SrvUtcOffsetSec"
36 #define ST_GV_TICK_KEY   "RM_SrvUtcOffsetTick"
66 #define ST_MKT_NY      0
67 #define ST_MKT_LONDON  1
68 #define ST_MKT_BERLIN  2
69 #define ST_MKT_TOKYO   3
70 #define ST_MKT_SYDNEY  4
71 #define ST_MKT_UTC     5
74 #define ST_SYDNEY_FINAL_HOUR_LOCAL 16
259 GlobalVariableSet(ST_GV_OFFSET_KEY, (double)rmDiagRounded);
260 GlobalVariableSet(ST_GV_TICK_KEY,   (double)tc);
```
