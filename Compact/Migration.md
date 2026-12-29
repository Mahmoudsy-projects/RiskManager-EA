> Historical preview. See [EA 122 + Hub 1.29](Release-FA.md) and [verification](Verification-v122-FA.md).

# Seven-tool migration checklist
All seven are experimental. Static comparison of v112 functions against Levels.mqh passed after stripping trailing whitespace. Runtime equivalence remains open in every row.

|Tool|Compared code|Demo test|
|---|---|---|
|D H/L|UpdateDailyHL|Previous high, low, open and close|
|W H/L|UpdateWeeklyHL|Previous week boundaries|
|M H/L|UpdateMonthlyHL|Month rollover|
|R/R|CreateFiboRMultiple|Two points, preview, ratios, cancel, drag|
|Measure Move|CreateFiboMeasureMove|Two points, extension, expiry, drag|
|Session|SessionLevel_BuildWindows|Compact and expanded boxes, DST|
|Key Time|KeyTime_CalculateTime, UpdateKeyTimeWindow, BuildSessionWindows|Full, compact, window, DST, USD cache|

Use a separate demo profile with automated trading disabled. Compare v112 on one chart with Hub 1.24 on another using identical symbol, data, UTC offset and Key Time intensity. Check reload, restart, chart changes, different symbols, repeated drawing, deletion and two instances on separate charts. Legacy EA owns its original tools when both run together. Do not run two Hub versions on one chart. Hub reads the shared news cache. A paired compact EA is needed for network refresh. Independent saved switches do not overwrite old session settings. Existing drawing objects retain their original names. Roll back to Hub 1.23 and EA 112. No Phase 2 removal approved.
