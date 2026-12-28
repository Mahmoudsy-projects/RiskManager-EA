# MT4 baseline inventory · 7ab1e94

EA v112 and Hub 1.23. Both use 1-second timers. EA OnTick owns trading and risk. OnTimer maintains UI, key time, news and timers. Hub OnCalculate updates overlays. Both receive independent OnChartEvent streams. Object names are chart-local, terminal globals can outlive detachment. Preserve existing journals, strategy/setup files, tags and terminal globals. Never restore a snapshot over live data.

The Session time headers differ. Reports call SessionLevel_TagForTime for CSV. Key Time uses RM_News, a common cache and EA-only WebRequest. Drawing R/R is a separate two-point Fibo tool unrelated to trading RR. Hide Objects, history, markers, BE reference, screenshots and journal/tagging stay in the EA.

## MT4/RiskManager_EA/RiskManager_EA_v112.mq4

Includes

    RM_Config.mqh, RM_Common.mqh, RM_SessionTime.mqh, RM_Theme.mqh, RM_Dashboard.mqh, RM_Snapshot.mqh, RM_TradeExecution.mqh, RM_RiskCalc.mqh, RM_DrawdownEngine.mqh, RM_CooldownEngine.mqh, RM_Trailing.mqh, RM_AutoActions.mqh, RM_DashboardExport.mqh, RM_Reports.mqh, RM_Tools.mqh

Functions

    GVKeyAccount, PatternBDiag, SC, OnInit, OnDeinit, RM_OnTimerImpl, DimForButton, ResolveFiboLineColor, GetFiboToolGrayColor, GetFiboRRColor, GetFiboMeasureColor, GetSessionLevelBoxColor, GetPreviewLabelColor, RM_OnTickImpl, RM_OnChartEventImpl, CalcNetResultR, GetDailyR, GetWeeklyR, GetMonthlyR, CalcNetResultRB, GetDailyRB, GetWeeklyRB, GetMonthlyRB, CaptureOpenTickets, TicketInList, RM_CfgKey, RM_CfgVerKey, RM_CfgPublish, RM_CfgApply, RM_CfgInVals, RM_CfgAutoPublishChanged, RM_LoadSharedSettings, RM_CfgSyncIfChanged, RM_DayStartSrv, RM_WeekStartSrv, RM_MonthStartSrv, RM_PeriodStartBalance, BuildAccountScopedKeys, HalfExemptKey, IsHalfExempt, AddHalfExempt, RemoveHalfExemptLocal, RemoveHalfExempt, GetFloatingPLPercent, EmergencyCloseAll, IsBreakEvenActive, CycleRR, RRGlowColors, BestFitMonoFont, SetStatus, SetStatus2, PadR, PadL, RectC, Rect, Btn, RM_PerfRecord, RM_PfBegin, RM_PfMark, RM_PfDump, OnTick, OnTimer, OnChartEvent

State and inputs

    g_effRiskPerTrade, g_effMaxTotalRisk, g_effMaxDailyRisk, g_effMaxWeeklyDD, g_effMaxMonthlyDD, g_step, g_mode, g_entryPrice, g_slPrice, g_tpPrice, g_isBuy, g_minimized, g_dashboardMode, g_fullCloseMenuOpen, g_halfCloseMenuOpen, g_beFlashEnd, g_halfFlashEnd, g_fullFlashEnd, g_exportFlashEnd, g_statusBoxTop, g_actionMsgUntil, g_halfRiskActive, g_riskStep, g_scaleInOn, g_scaleInRoot, g_scCandRoot, g_scCandCap, g_scCandBuy, g_scCandEntry, g_scaleInPickerOpen, g_riskReward, g_dayStart, g_perfDrawerOpen, g_perfWasOpenBeforeSubmenu, g_closeMenuAnchorX, g_closeMenuAnchorY, g_closeMenuAnchorW, g_halfCloseMenuAnchorX, g_halfCloseMenuAnchorY, g_halfCloseMenuAnchorW, g_reportsDrawerOpen, g_reportsPeriod, g_mktStopCount, g_mktCooldownEnd, g_lastStopCloseTime, g_behCount, g_behCooldownEnd, g_lastEntryTime, g_trailCount, g_panelLastRebuild, g_dailyLockEnd, g_weeklyLockEnd, g_monthlyLockEnd, g_weekStart, g_monthStart, g_eaStartupTime, g_lastDDCheckMs, g_lastDDCheckTime, g_dayStartBalance, g_weekStartBalance, g_monthStartBalance, g_priorDayResultCode, g_floatingDDTriggered, GV_DAILY_END, GV_WEEKLY_END, GV_MONTHLY_END, GV_DAY_START, GV_DAY_START_BAL, GV_WEEK_START, GV_WEEK_START_BAL, GV_MONTH_START, GV_MONTH_START_BAL, GV_PRIOR_DAY_RESULT, GV_AUTOCLOSE_DAY, GV_RISK_STEP, g_halfExemptTickets, g_halfExemptCount, g_layoutScale, GV_MKT_COUNT, GV_MKT_END, GV_BEH_COUNT, GV_BEH_END, GV_LAST_ENTRY, GV_LAST_STOP_CLOSE, GV_BEHERR_TOTAL, g_cfgVerSeen, g_cfgNames, g_cfgPrevIn, g_cfgPrevValid, GV_DASH_MODE, g_pfName, g_pfUs, g_pfMaxUs, g_pfN, g_pfWindowStart, g_pfLastSlowLog, g_pfmName, g_pfmUs, g_pfmN, g_pfmLast, g_pfmLastLog

Objects and data

    RM_Config.mqh, RM_Common.mqh, RM_SessionTime.mqh, RM_Theme.mqh, RM9_, RM9_CUR, RM9_ENT, RM9_SL, RM9_TP, RM9_ORDTYPE, RM9_FIBOCURSOR, RM_Dashboard.mqh, RM_Snapshot.mqh, RM_TradeExecution.mqh, RM_RiskCalc.mqh, RM_DrawdownEngine.mqh, RM_CooldownEngine.mqh, RM_Trailing.mqh, RM_AutoActions.mqh, RM_DashboardExport.mqh, RM_Reports.mqh, RM_Tools.mqh, , RM_InstTag(), , RM_SnapshotAutoSync, BTN_HALF, BTN_FULL, BTN_MIN, BTN_DASH_TRADING, BTN_DASH_UTILITY, BTN_DASH_REPORTS, BTN_MARKET, BTN_PENDING, BTN_SCALEIN, BTN_BE, BTN_TRAIL, BTN_RR, BTN_RISKTOGGLE, BTN_REP_DAILY, BTN_REP_WEEKLY, BTN_REP_MONTHLY, BTN_HLDAILY, BTN_HLWEEKLY, BTN_HLMONTHLY, BTN_HIDEOBJ, BTN_BEREF, BTN_HISTORY, BTN_SW, BTN_SESSLVL, BTN_MARKERS, BTN_FIBRMULT, BTN_FIBMEASURE, BTN_EXPORTCSV, BTN_TAGTRADES, RM_CFG_A, RM_DailyEnd, RM_WeeklyEnd, RM_MonthlyEnd, RM_DayStart, RM_DayStartBal, RM_WeekStart, RM_WeekStartBal, RM_MonthStart, RM_MonthStartBal, RM_PriorDayResult, RM_AutoCloseDay, RM_RiskStep, RM_MktCount, RM_BehCount, RM_LastStopClose, RM_BehErrTotal, RM_MktEnd, RM_BehEnd, RM_LastEntry, RM_HALFEXEMPT_A, RM_DashMode_

## MT4/RiskManager_EA/RM_AutoActions.mqh

Functions

    AutoHalfPreviewLineName, AutoHalfPreviewLabelName, AutoTrailPreviewLineName, AutoTrailPreviewLabelName, BEPreviewLineName, BEPreviewLabelName, AutoHalfDoneKey, IsAutoHalfDone, AddAutoHalfDoneLocal, AddAutoHalfDone, RemoveAutoHalfDone, CheckAutoTrailingTrigger, CheckAutoHalfCloseTrigger, PreviewHLine, UpdateAutoTriggerPreviewLines, CheckAutoBE

State and inputs

    g_autoHalfDoneTickets, g_autoHalfDoneCount, g_lastHalfCloseRemainderTicket

Objects and data

    RM9LN_AHPRE_, RM9LB_AHPRE_, RM9LN_ATPRE_, RM9LB_ATPRE_, RM9LN_BEPRE_, RM9LB_BEPRE_, RM_AUTOHALF_A, , RM_InstTag(), , , RM_TfName(ahOwner), 

## MT4/RiskManager_EA/RM_Common.mqh

Functions

    HLine, HLineLabel, GetBasketAveragePrice, BELineName, BasketAvgLineName

Objects and data

    RM9LN_BE_, RM9LN_BEAVG_

## MT4/RiskManager_EA/RM_Config.mqh

State and inputs

    In_MaxTotalRisk, In_InpEnableFloatingDD, In_InpMaxFloatingDDPercent, In_MaxDailyNetLossAllowed, In_EnableDailyDD, In_DailyDDLockHours, In_MaxWeeklyNetLossAllowed, In_EnableWeeklyDD, In_WeeklyDDHours, In_MaxMonthlyNetLossAllowed, In_EnableMonthlyDD, In_MonthlyDDDays, In_EnableMarketCD, In_MarketCDCount, In_MarketCDHours, In_MarketCDResetHours, In_EnableBehaviorCD, In_BehaviorCDCount, In_BehaviorCDHours, In_EnableEntryInterval, In_MinEntryIntervalMinutes, In_MaxSLWidenMultiplier, InpKeyTimeIntensity, InpEnableFloatingDD, InpMaxFloatingDDPercent

## MT4/RiskManager_EA/RM_CooldownEngine.mqh

Functions

    CAS_AddToGlobal, CAS_SetGlobal, RM_ClaimScope, RM_ClaimLockKey, RM_CloseClaimKey, RM_InstTag, RM_TfName, RM_ClaimEnsureLock, RM_ClaimKey, RM_ClaimCloseTicket, RM_ClaimPurgeOld, RM_ClaimHousekeeping, GetBehaviorErrorTotal, IncrementBehaviorErrorTotal, RefreshSharedCooldownState, ConsumeEmergencyClosedTicket, EmergencyKey, MarkEmergencyClosed, WasEmergencyClosed, SpreadAtCloseKey, RecordSpreadAtClose, GetSpreadAtClose, WouldViolateEntryInterval, IsCooldownLockActiveNow, RunEntryIntervalCheck, AddPendingTrack, RemovePendingTrackAt, HandleVanishedContinuationPending, CancelOrphanContinuationPendings, CheckPendingActivation, AddBehaviorStrike, CheckPrematureAction, SaveCooldownState, LoadCooldownState, TrackOpenTrades, ProcessChainMarketStop, RM_RemoveTrackedAt, CheckClosedTrades, CheckMarketCDTimeReset, IsTradingAllowed

State and inputs

    g_pendingTrackTickets, g_pendingTrackCount, g_trackedTickets, g_trackedSL, g_trackedEntry, g_trackedBuy, g_trackedCount, g_emergencyClosedTickets, g_emergencyClosedCount

Objects and data

    RM_CLAIMLOCK_, RM_CLOSECLAIM_, , RM_InstTag(), , , RM_CLAIM_KEEP_DAYS, , RM_EMERGENCY_A, RM_SPREADCLOSE_A, RM_CHAINDEFER_, RM_CHAINMKT_, , RM_TfName(GlobalVariableGet(doneKey)), , , RM_TfName(chainOwner), , , RM_TfName(miOwner), 

## MT4/RiskManager_EA/RM_Dashboard.mqh

Functions

    RM_UtilCompact, RM_InfoBoxH, RM_AlertTotalH, DisplayDpi, SCF, FitPoints, FitCell, ApplyLayoutScale, CheckPanelIntegrity, StartButtonFlash, CheckButtonFlashExpiry, IsOnPanel, UpdateFloatingDisplay, SaveDashboardModeState, LoadDashboardModeState, FmtStopCount, UpdateCooldownDisplay, UpdateSystemStatus, RM_FmtRem, UpdateUntaggedReminder, GreyOutPanel, ComputeBodyH, BuildPanel, UpdateTrailButton, UpdateHLDailyButton, UpdateHLWeeklyButton, UpdateHLMonthlyButton, UpdateHideObjButton, UpdateBERefButton, UpdateHistoryButton, KeyTimeButtonCaption, KeyTimeButtonColor, UpdateSWButton, UpdateSessLvlButton, UpdateMarkersButton, UpdateTagTradesButton, UpdateRiskDisplay, UpdatePLDisplay, UpdateReportsDisplay, UpdateHalfRiskButton, RRRatioText, RRLabelText, UpdateRRButton, UpdateScaleInButton, UpdateModeButtons, FitBtnFontHalf, SetLbl, ResetLines, LblC, LblCC, RM_Lum, RM_BtnTxt, RM_Txt, RectWin, RM_WinInset, RM_Flat, BtnBg, BtnC, Lbl

State and inputs

    g_statusSub, g_cdSegM, g_perfPctLen, g_perfRbLen, g_swOn

Objects and data

    BTN_BE, BTN_HALF, BTN_FULL, BTN_EXPORTCSV, BTN_DASH_TRADING, BTN_DASH_UTILITY, BTN_RISKTOGGLE, BTN_RR, BTN_MARKET, BTN_PENDING, BTN_TRAIL, BTN_PERF, BTN_MIN, BTN_DASH_REPORTS, BTN_SCALEIN, BTN_TOOLS, BTN_BEREF, BTN_HISTORY, BTN_HLDAILY, BTN_HLWEEKLY, BTN_HLMONTHLY, BTN_MARKERS, BTN_HIDEOBJ, BTN_FIBRMULT, BTN_FIBMEASURE, BTN_TAGTRADES, BTN_SESSLVL, BTN_SW, BTN_REPORTS, BTN_REP_DAILY, BTN_REP_WEEKLY, BTN_REP_MONTHLY

## MT4/RiskManager_EA/RM_DashboardExport.mqh

Includes

    RM_DashboardHtml.mqh

Functions

    RM_B64Val, RM_DashDecodeHtml, RM_DashHtmlIsCurrent, RM_DashPath, RM_WriteDashboardData, RM_EnsureDashboardFiles

Objects and data

    RM_DashboardHtml.mqh, RM_Dashboard.html, RM_Dashboard_Data.js, window.RM_DASH_META={account:\, };\r\nwindow.RM_CSV_LINES=[\r\n, , RM_DASH_HTML_NAME, , RM_TradeJournal_, .csv

## MT4/RiskManager_EA/RM_DashboardHtml.mqh

State and inputs

    g_rmDashB64

## MT4/RiskManager_EA/RM_DrawdownEngine.mqh

Functions

    CalcNetResultPercent, GetDailyNetResultPercent, GetWeeklyNetResultPercent, GetMonthlyNetResultPercent, ComputePriorDayResult, PriorDayResultCodeToString, GetWeeklyDrawdown, GetWeeklyDrawdownExcludingTicket, GetMonthlyDrawdown, CheckFloatingDrawdown, CheckDrawdownLimits, SaveDrawdownState, LoadDrawdownState

## MT4/RiskManager_EA/RM_News.mqh

Functions

    RM_NewsGvStamp, RM_NewsGvTry, RM_NewsJVal, RM_NewsParseIso, RM_NewsParse, RM_NewsWriteCache, RM_NewsReadCache, RM_NewsEnsureLoaded, RM_NewsLoadFixed, RM_NewsShort, RM_NewsRemove, RM_NewsPrices, RM_NewsBuild, RM_NewsUpdateVertical, RM_NewsClaimRefresh, RM_NewsFetch, RM_NewsTick

State and inputs

    g_newsUtc, g_newsImp, g_newsTitle, g_newsCount, g_newsLoaded, g_newsFeedOk, g_newsStampSeen, g_newsNextCheck, g_newsWarned, g_ngT, g_ngImp, g_ngName, g_ngFull, g_newsGroups, g_newsLastTop

Objects and data

    RM_News_USD.txt, RM9NW_, RM_NEWS_STAMP_A, RM_NEWS_TRY_A, , RM_InstTag(), 

## MT4/RiskManager_EA/RM_Reports.mqh

Functions

    CalcTradingReportStats, ExportTradeJournalCSV

Objects and data

    RM_TradeJournal_, .csv, RM_Reports: ExportTradeJournalCSV - FileOpen failed, error 

## MT4/RiskManager_EA/RM_RiskCalc.mqh

Functions

    ApplyRiskCeilings, RiskStepDivisor, RiskStepName, GetActiveRiskPct, FmtRiskPct, SetRiskStep, CycleRiskStep, LoadRiskStepState, CheckLimits, GetTotalOpenRisk, GetTotalOpenRiskExcludingTicket, GetDailyRisk, GetDailyRiskExcludingTicket, CalcLot, PipFactor, PipFactorForSymbol, GetPipValueForSymbol, GetChainLiveOpenRiskUSD, ChainHasPendingOrder, ScaleInCapUSD, ScaleInChainIsBuy, BuildScaleInCandidates, GetEntryRiskPct

State and inputs

    g_effRiskPerTrade

## MT4/RiskManager_EA/RM_SessionTime.mqh

Functions

    ST_IsUSDST, ST_FirstSundayDay, ST_LastSundayDay31, ST_IsEUDST, ST_IsAUDST, ST_MarketStdOffsetSec, ST_MarketUtcOffsetSec, ST_MarketLocalToUtc, ST_InputRuleOffsetAtUtc, ST_NowUTC, ST_GetNYCalendarDate, ST_ServerOffsetSec, ST_ServerOffsetForUtc, ST_ComputeSessionServerTime, ST_ComputeSessionByDaysAgo, ST_ComputeSessionServerTimeMkt, ST_ComputeSessionByDaysAgoMkt, ST_IsClosedServerTime

State and inputs

    InpServerUtcOffsetMin, g_stLastTick, g_stOffsetSec, g_stHaveOffset, g_stLoadedGV, g_stAgreeVal, g_stAgreeCount

Objects and data

    RM_SrvUtcOffsetSec, RM_SrvUtcOffsetTick

## MT4/RiskManager_EA/RM_Snapshot.mqh

Functions

    SnapScope, SnapKeyEntry, SnapKeySL, SnapKeyRiskUSD, SnapKeyRiskPct, SnapKeyOpenTime, SnapKeyMagic, SnapKeyMaxFavR, SnapKeyMinFavR, SnapKeyStriked, SnapKeyWasHalfRisk, SnapKeyRiskWeight, SnapKeyRootTicket, SnapKeyIsContinuation, SnapKeyRiskBaseUSD, SnapRiskWeight, SnapRiskBase, SnapKeyBehErrCount, SnapKeyDuringLock, SnapKeyIntervalViol, SnapKeySLTampered, SnapKeyDailyPctAtOpen, SnapKeyWeeklyPctAtOpen, SnapKeyPriorDayResult, SnapKeySLLoosened, SnapKeyBehErrThisTrade, SnapKeyTimeframeAtOpen, TimeframeCodeToString, FindSnapshotIndex, IsContinuationTicket, GetRootTicket, ChainMemberCount, IsChainFullyClosed, RefreshChainRootKeys, DetachSnapshotRoot, SaveTradeSnapshot, SetSnapshotBehaviorFieldsAtActivation, MarkSnapshotTampered, IncrementSLLoosenedCount, SetSnapshotBehaviorErrorsThisTrade, RM_LoadSnapshotTicket, RM_EnsureSnapshot, RM_SyncSnapshotsFromGV, RM_RefreshChainSnapshots, SnapVerKey, RM_BumpSnapshotVersion, RM_SnapshotAutoSync, LoadTradeSnapshots, UpdateSnapshotMaxFavorableR, UpdateSnapshotMinFavorableR, IsPrematureBeforeOneR, IsAlreadyStrikedThisTrade, MarkStrikedThisTrade

State and inputs

    g_snapTickets, g_snapEntry, g_snapSL, g_snapRiskUSD, g_snapRiskPct, g_snapOpenTime, g_snapMagic, g_snapMaxFavR, g_snapMinFavR, g_snapStriked, g_snapWasHalfRisk, g_snapRiskWeight, g_snapRootTicket, g_snapIsContinuation, g_snapRiskBaseUSD, g_snapBehaviorErrorCountAtOpen, g_snapOpenedDuringCooldownLock, g_snapEntryIntervalViolation, g_snapSLTampered, g_snapDailyRiskUsedPctAtOpen, g_snapWeeklyDDUsedPctAtOpen, g_snapPriorDayResult, g_snapSLLoosenedCount, g_snapBehaviorErrorsThisTrade, g_snapTimeframeAtOpen, g_snapCount, g_snapVerSeen

Objects and data

    RM_SNAP_ENTRY_, RM_SNAP_SL_, RM_SNAP_RISKUSD_, RM_SNAP_RISKPCT_, RM_SNAP_OPENTIME_, RM_SNAP_MAGIC_, RM_SNAP_MAXFAVR_, RM_SNAP_MINFAVR_, RM_SNAP_STRIKED_, RM_SNAP_WASHALFRISK_, RM_SNAP_RISKWEIGHT_, RM_SNAP_ROOT_, RM_SNAP_ISCONT_, RM_SNAP_RISKBASE_, RM_SNAP_BEHERRCNT_, RM_SNAP_DURINGLOCK_, RM_SNAP_INTVIOL_, RM_SNAP_SLTAMPER_, RM_SNAP_DAILYPCT_, RM_SNAP_WEEKLYPCT_, RM_SNAP_PRIORDAY_, RM_SNAP_SLLOOSE_, RM_SNAP_BEHTHIS_, RM_SNAP_TFOPEN_, RM_SNAPVER

## MT4/RiskManager_EA/RM_Theme.mqh

Functions

    RM_ThemeInit

State and inputs

    g_themeId

## MT4/RiskManager_EA/RM_Tools.mqh

Includes

    RM_News.mqh

Functions

    EstimateServerTime, GetContrastColor, BERefLineName, RemoveDailyHL, RemoveWeeklyHL, RemoveMonthlyHL, ToolsLabelAnchorLeft, UpdateDailyHL, UpdateWeeklyHL, UpdateMonthlyHL, ToggleHideObjects, RemoveBERefLines, UpdateBERefLine, CancelFiboArm, ArmFiboTool, RemoveCandleTimerChart, RM_SlowStep, UpdateCandleTimerChart, CreateFiboRMultiple, CreateFiboMeasureMove, KeyTime_Id, KeyTime_GetLine, GetKeyTimeLineColor, ComputeSessionWindowServerTime, GetSessionWindowPriceRange, SessionLevel_EnsureChartShift, RemoveSessionWindows, KeyTime_CalculateTime, DrawKeyTimeLine, BuildOneKeyTimeLine, UpdateKeyTimeWindow, BuildSessionWindows, UpdateSessionWindowsVertical, SaveSessionWindowsState, LoadSessionWindowsState, SessionLevel_ComputeServerTime, SessionLevel_TagForTime, SessionLevel_RemoveWindows, GetSessionLevelPriceRange, SessionLevel_LaneForLabel, SessionLevel_GetHL, SessionLevel_ExpandedColor, SessionLevel_BuildOneBox, SessionLevel_BuildOneBoxExpanded, SessionLevel_BuildWindows, SessionLevel_UpdateVertical, SessionLevel_SaveState, SessionLevel_LoadState, History_SaveState, History_LoadState, History_Remove, History_GetColors, History_IsHollow, History_ApplyHollowStyle, History_SetHollow, History_DrawBox, History_Build, History_Refresh, IsMarkLabelShown, ToggleMarkTicketLabel, EntryExitMarkers_Track, RemoveEntryExitMarkers, EntryExitMarkers_BuildTicketLabel, EntryExitMarkers_BuildEntry, EntryExitMarkers_BuildExit, EntryExitMarkers_BuildLine, BuildEntryExitMarkers, RefreshEntryExitMarkers, SaveEntryExitMarkersState, LoadEntryExitMarkersState, EnsureScreenshotFolder, ExitScreenshot_Filename, ExitScreenshot_RelativePath, TakeExitScreenshot, GetExitScreenshotName, SanitizeTagText, SaveStrategySetupsFile, LoadStrategySetupsFile, WriteDefaultStrategySetups, EnsureStrategySetupsSeed, FindStrategyIndex, AddStrategyIfMissing, GetSetupsForStrategy, AddSetupIfMissing, RM_OpenSharedFile, RM_BumpTagVersion, SaveTradeTagsFile, LoadTradeTagsFile, FindTagIndexExact, FindTagIndex, SetTradeTag, GetTagStrategy, GetTagSetup, GetTagMentalStateRaw, GetTagMentalState, GetMentalStateOptions, CTX_SetDefaultLabels, CTX_KeyIndex, WriteDefaultContextChecklist, LoadContextChecklistFile, EnsureContextChecklistSeed, SaveContextTagsFile, LoadContextTagsFile, FindCtxTagIndexExact, FindCtxTagIndex, SetContextTag, RM_SyncTagsIfChanged, GetCtxLevelBool, GetCtxCycleBool, GetCtxTimeBool, GetCtxCandleBool, GetCtxNoneBool, GetCtxLevelStr, GetCtxCycleStr, GetCtxTimeStr, GetCtxCandleStr, GetCtxNoneStr, BuildTodayTicketList, CountUntaggedToday, CountUntaggedAddTicket, IsOnTagWindow, CloseScaleInPicker, ShortTagText, BuildScaleInPicker, OpenScaleInPicker, ScaleInPickerSelect, ScaleInPickerRefresh, CloseTagWindow, OpenTagWindow, BuildTagWindow

State and inputs

    g_fiboArmedRR, g_fiboArmedMeasure, g_fiboWaitingP2, g_fiboP1Time, g_fiboP1Price, g_fiboArmDeadline, g_fiboInstanceSeq, g_ctLastServerSync, g_ctLastLocalSync, g_ctLastEstimate, g_ctLastRedrawMs, g_hlDailyOn, g_hlWeeklyOn, g_hlMonthlyOn, g_beRefOn, g_objectsHidden, g_hiddenObjNames, g_hiddenObjTF, g_hiddenObjCount, g_rmPerfLog, g_slowStepLastPrintUs, g_ctLastTxt, g_ctLastPrice, g_ctLastTime, g_ctLastColor, g_ctBgColorCache, g_ctBgReadMs, g_ctRangeCache, g_ctRangeReadMs, g_swOn, GV_SW_ON, g_swCullTime, g_swBoxNames, g_swLblNames, g_swObjCount, g_swMode, GV_SW_MODE, g_swWindowUtc, g_swWindowServer, g_swWindowLine, g_swWindowLastCheck, g_swWindowBackground, g_swVertLastMs, g_swVertLastTop, g_slMode, GV_SESSLVL_MODE, g_slLastHLBar, g_sessLvlOn, GV_SESSLVL_ON, g_slBoxNames, g_slLblNames, g_slLane, g_slObjCount, g_slCullTime, g_slVertLastMs, g_histOn, GV_HIST_ON, g_histLastTotal, g_histDrawn, g_histHollowRoots, g_histHollowCount, g_markersOn, GV_MARKERS_ON, g_markObjNames, g_markObjCount, g_markLabelShownTickets, g_markLabelShownCount, g_stratNames, g_stratSetupsCSV, g_stratCount, g_tagTickets, g_tagStrategy, g_tagSetup, g_tagMentalState, g_tagCount, g_tagWindowOpen, g_tagStep, g_tagSelectedTicket, g_tagSelectedStrategy, g_tagSelectedMentalState, g_ctxSelLevel, g_ctxSelCycle, g_ctxSelTime, g_ctxSelCandle, g_ctxSelNone, g_tagLastObjClickMs, g_tagTodayTickets, g_tagVerSeen, g_ctxTagVerSeen, g_ctxLabels, g_ctxTagTickets, g_ctxTagLevel, g_ctxTagCycle, g_ctxTagTime, g_ctxTagCandle, g_ctxTagNone, g_ctxTagCount

Objects and data

    RM9LN_FIBO_RMULT_PREVIEW, RM9LN_FIBO_MEASURE_PREVIEW, RM9LN_DHIGH, RM9LN_DLOW, RM9LN_WHIGH, RM9LN_WLOW, RM9LN_MHIGH, RM9LN_MLOW, RM9LN_DCLOSE, RM9LN_DOPEN, RM9LB_DHIGH, RM9LB_DLOW, RM9LB_WHIGH, RM9LB_WLOW, RM9LB_MHIGH, RM9LB_MLOW, RM9LB_DCLOSE, RM9LB_DOPEN, RM9LN_FIBO_RMULT, RM9LN_FIBO_MEASURE, RM9LN_BEREF_, BTN_FIBRMULT, BTN_FIBMEASURE, RM9LN_CANDLETIMER, RM_SWOn_, RM9RC_SW_, RM9LB_SW_, RM_SWMode_, RM_News.mqh, RM_SessLvlMode_, RM_SessLvlOn_, RM9RC_SL_, RM9LB_SL_, RM9HIST_, RM_HistOn_, RM_MarkersOn_, RM9AR_ENT_, RM9AR_EXIT_, RM9TL_MARK_, RM9LB_ENT_, RM9LB_EXIT_, RM_Tools: EnsureScreenshotFolder - FolderCreate(', RM_ExitShot_, RM_StrategySetups.txt, RM_TradeTags.csv, RM_TAG_, RM_Tools: SaveStrategySetupsFile - FileOpen failed, error , RM_StratListVer, RM_Tools: WriteDefaultStrategySetups - FileOpen failed, error , RM_StrategySetups_backup.txt, RM_Tools: strategy list backup failed, error , RM_Tools: strategy list migrated to v,  (added TR-BREAKOUT only; backup in RM_StrategySetups_backup.txt),  default (old file backed up to RM_StrategySetups_backup.txt), RM_TagFileVer, RM_CtxTagFileVer, RM_Tools: SaveTradeTagsFile - FileOpen failed, error , RM_ContextChecklist.txt, RM_ContextTags.csv, RM_Tools: WriteDefaultContextChecklist - FileOpen failed, error , RM_CtxChecklistVer, RM_ContextChecklist_backup.txt, RM_Tools: context checklist backup failed, error , RM_Tools: context checklist migrated to v,  default (old file backed up to RM_ContextChecklist_backup.txt), RM_Tools: SaveContextTagsFile - FileOpen failed, error , , RM_InstTag(), , RM_SCL_, Add new: edit RM_StrategySetups.txt

## MT4/RiskManager_EA/RM_TradeExecution.mqh

Functions

    TamperStrikedKey, IsAlreadyTamperStriked, MarkTamperStriked, ProcessClick, ScaleInTurnOff, ScaleInChainInfoText, ScaleInSelectChain, ScaleInButtonClick, AutoExecute, ManualBE, ManualBE_BasketAverage, HalfCloseTicket, HalfClose, FullClose, AutoClose_AllDigits, AutoClose_ParseTime, InitAutoCloseAtHour, AutoClose_CountOpen, CheckAutoCloseAtHour, CloseChartPositions, CloseProfitablePositions, CloseLosingPositions, OpenFullCloseMenu, CloseFullCloseMenu, OpenHalfCloseMenu, CloseHalfCloseMenu, CountSymbolOpenTickets, CloseHalfSelectWindow, BuildHalfSelectWindow, OpenHalfSelectWindow, FindSLZeroIndex, AddSLZeroTicket, RemoveSLZeroTicketAt, RemoveSLZeroTicket, FindLastSLIndex, UpdateLastSL, RemoveLastSLTicket, CheckSLTampering

State and inputs

    g_slZeroTickets, g_slZeroDetectedTime, g_slZeroCount, g_lastSLTickets, g_lastSLValue, g_lastSLCount, g_tamperStrikedTickets, g_tamperStrikedCount, g_autoCloseSecOfDay, g_autoCloseAttempts, g_autoCloseAttemptDay, g_halfSelWindowOpen, g_halfSelTickets

Objects and data

    RM_TAMPERSTRIKED_A, RM_RR, BTN_BE, BTN_HALF, BTN_FULL, RM_HSEL_

## MT4/RiskManager_EA/RM_Trailing.mqh

Functions

    TrailLineName, IsTrailTracked, AddTrailTicket, FindTrailIndex, InheritTrailTicket, RemoveTrailTicketAt, RemoveTrailTicket, SyncManualTrailing, RunTrailingUpdate, EnsureTrailingReset

State and inputs

    g_trailingButtonOn, g_trailTickets, g_trailExtreme, g_trailPeriod, g_trailLastBar

Objects and data

    RM9LN_TRAIL_

## Hub/ExecutiveHub_v1.23.mq4

Includes

    RM_SessionTime.mqh

Functions

    HubLabelDefault, WriteDefaultHubLabels, LoadHubLabels, EnsureHubLabelsSeed, HubDpi, HubPx, Hub_ChartBg, Hub_ChartFg, Hub_ChartBull, Hub_ChartBear, Theme_ContrastSafe, HubMono, HubClrActive, HubClrInactive, HubClrMaster, HubBgNow, HubBorderNow, HubBtnTxt, HubSetBg, IsHubPanelOwnedObject, RaiseHubPanelToFront, OnInit, OnDeinit, OnCalculate, OnTimer, CheckHubIntegrity, LoadPersistedColor, SavePersistedColor, LoadPersistedInt, SavePersistedInt, LoadPersistedBool, SavePersistedBool, ComputeContrastGray, LoadPersistedLabelColor, LoadPOCActive, SavePOCActive, POC_CleanupLegacyObjects, SetPOCButtonActive, POC_DeleteTrackObjects, POC_DeleteLevels, POC_CalculateAndDraw, POC_DistributeCandleVolume, POC_DrawLevel, POC_CreateOrUpdateLabel, POC_PriceToY, POC_RepositionLabels, POC_UpdateTrackLine, POC_UpdateTrackLabel, LoadWMAPVisible, SaveWMAPVisible, SetWMAPButtonColor, WMAP_PriceToPixelY, WMAP_LastClosedWeekShift, WMAP_GetContrastColor, WMAP_RefreshExtras, WMAP_GetLevels, WMAP_DrawAll, WMAP_SetHLine, WMAP_SetTagLabel, WMAP_UpdateLabelPositions, ParseHHMM, LoadSOBVisible, SaveSOBVisible, SetSOBButtonColor, SOB_Recalculate, SOB_ProcessSession, SOB_ProcessOneDay, SOB_BlendTowardWhite, SOB_DrawBox, SOB_DrawBoxSizeLabel, SOB_DrawEdgeLine, SOB_DrawProjectionLine, LoadNYEVisible, SaveNYEVisible, SetNYEButtonColor, NYE_Recalculate, NYE_DrawEdge, NYE_DrawBoxOutline, NYE_DrawDottedLine, NYE_DrawEdgeLabel, LoadMTFCPVisible, SaveMTFCPVisible, SetMTFCPButtonColor, MTFCP_ContrastSafeColor, MTFCP_BullColor, MTFCP_BearColor, MTFCP_LabelColor, MTFCP_HistoricalColor, MTFCP_HighestVisibleHigh, MTFCP_LowestVisibleLow, MTFCP_TFName, MTFCP_FormatCountdown, MTFCP_RealTimeToPixelX, MTFCP_PriceToPixelY, MTFCP_OriginX, MTFCP_EnsureChartShift, MTFCP_AnchorX, MTFCP_SetRectLabel, MTFCP_DrawDashedHBar, MTFCP_DrawSlot, MTFCP_DrawLiveConnector, MTFCP_DrawTFNameLabel, MTFCP_UpdateCountdownLabel, MTFCP_DrawAll, MTFCP_UpdateLiveCandle, MTFCP_PrintDebugInfo, SetEMAButtonColors, EMA_ApplyIndexStyles, EMA_ApplyGrayscaleColors, EMA_Recalculate, CreateButtons, ApplyDrawMinimizedState, CreateOneButton, PositionButtons, GridCols, PanelContentWidth, ThemeBtnW, ComputeContentWidth, UsableChartWidth, RecomputeEffectiveSizes, HubAllButtons, HubFitButtons, HubDeleteShadows, HubSyncShadows, UpdateHubBackground, RefreshButtonColors, DimColor, HighlightActiveButton, SelectWholeGroup, DeselectPathGroup, BuildGroupSnapshot, HandleGroupDrag, LabelButtonName, CreateLabelButtons, ApplyLabelsMinimizedState, ApplyIndicatorsMinimizedState, Theme_B64Char, Theme_B64Val, Theme_Encode, Theme_Decode, Theme_ReadChart, Theme_WriteChart, Theme_EnsureOriginalStored, Theme_CustomExists, Theme_CustomLoad, Theme_CustomSaveCurrent, Theme_CustomReset, Theme_ApplyCustom, Theme_DetectActive, Theme_Apply, Theme_RecolourOnce, POC_RecolourLevels, Theme_BtnName, Theme_Lum, Theme_CreateOneButton, Theme_CreateButtons, Theme_RefreshButtons, ApplyThemeMinimizedState, Theme_PositionButtons, DisarmLabel, PlaceLabel, OnChartEvent, CancelDrawing, UpdatePreview, UpdateLabelPreview, DeleteLabelPreview, ModeColor, ModeColorRaw, ModeIsFill, ModeGroupTag, FinalizeRectangle, HandlePathClick, UpdatePathPreview, FinalizePathSegment, ApplyShiftSnap, UpdateLinePreview, FinalizeHRay, FinalizeDash, FinalizeLine2, FinalizeLine, MeasLineColor, MeasBufTopColor, MeasBufBottomColor, MeasLineName, MeasLabelName, MeasRectName, MeasLine, MeasLabel, MeasRect, RemoveMeasureTool, BuildMeasureTool, FinalizeMeasure

State and inputs

    g_effBtnWidth, g_effMasterBtnWidth, g_effBtnGap, g_effLabelBtnWidth, g_ovOn, g_ovBg, g_ovFg, g_ovBull, g_ovBear, g_lastWeekTime, g_lastClickMs, g_lastClickX, g_lastClickY, g_selectedPathPrefix, g_groupSnapNames, g_groupSnapT1, g_groupSnapP1, g_groupSnapT2, g_groupSnapP2, g_themeActive, g_hubNeedsRaise, g_wmapKUp, g_wmapKDown

Objects and data

    RM_SessionTime.mqh, RM_HubLabels.txt, RM_HubLabels_backup.txt, RM_HubLabelsVer, RM9_TITLEBAR

## Hub/RM_SessionTime.mqh

Functions

    ST_IsUSDST, ST_FirstSundayDay, ST_LastSundayDay31, ST_IsEUDST, ST_IsAUDST, ST_MarketStdOffsetSec, ST_MarketUtcOffsetSec, ST_MarketLocalToUtc, ST_InputRuleOffsetAtUtc, ST_GetNYCalendarDate, ST_ServerOffsetSec, ST_ServerOffsetForUtc, ST_ComputeSessionServerTime, ST_ComputeSessionByDaysAgo, ST_ComputeSessionServerTimeMkt, ST_ComputeSessionByDaysAgoMkt, ST_IsClosedServerTime

State and inputs

    InpServerUtcOffsetMin, g_stLastTick, g_stOffsetSec, g_stHaveOffset, g_stLoadedGV, g_stAgreeVal, g_stAgreeCount

Objects and data

    RM_SrvUtcOffsetSec, RM_SrvUtcOffsetTick
