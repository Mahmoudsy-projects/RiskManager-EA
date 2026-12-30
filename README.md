# RiskManager Workstation

A risk-management and trade-discipline toolkit for MetaTrader. It is **not** a trading strategy and generates no buy/sell signals; the trader makes every trade decision.

| Component | Platform | Version | Folder |
|---|---|---|---|
| RiskManager EA | MT4 | v125 | `Compact/EA125/` |
| Strategy list data | MT4 | v107 | `MT4/MQL4_Files/` |
| Executive Hub (indicator) | MT4 | v1.35 | `Compact/Hub135/` |
| RiskManager EA | MT5 | v75.19 | `MT5/RiskManager_EA_MT5/` |
| Executive Hub (indicator) | MT5 | v1.17 | `MT5/ExecutiveHub_MT5/` |

## MT4 Compact

EA v125 and Hub v1.35 are the user-approved UI pair. [Persian installation and rollback guide](Compact/Release-FA.md). [Verification notes](Compact/Verification-v125-FA.md). Open Risk and Floating switch to shorter captions or two lines on narrower charts. Manage follows the chart symbol. Manual Break Even supports ALL, BY TRADE and BY CHART. The vertical Hub supports AUTO_DOCK and FREE_FLOAT. Drag the six-dot EA grip to move both docked panels. Hub opens with five collapsed categories and folds to HUB + after 60 seconds of inactivity. Active tools remain enabled. [Hub guide](Compact/Hub135/Guide-FA.md). Reports match Utility height. The spread badge uses configurable thresholds. Tools contains R/R and Measure Move. Blue marks active items. Shade and Rectangle previews follow the latest pointer position. Full trade execution regression remains unverified.

### Optional Technical Hub for MT4

[Technical Hub 1.02](https://github.com/Mahmoudsy-projects/TECHNICAL-HUB) is a separate indicator for Ichimoku, Dual RSI and MACD. It can dock below Risk Manager. Both hubs collapse independently after 60 seconds of inactivity.

## Earlier milestones
The Key Time WINDOW changes are in MT4 EA **v112** and MT5 EA **v75.19**. MT5 compilation and terminal validation remain pending.

### MT4 high-DPI update

Risk Manager **v112** and Executive Hub **v1.23** now fit their controls and text to the terminal DPI and chart size. The Hub also checks the visible Risk Manager panel when reserving space. The existing version numbers and trading settings are unchanged.

Both MT4 builds compiled with **0 errors and 0 warnings**. Geometry checks covered 100%, 125%, 150% and 200% scaling. These checks do not verify rendering on every monitor. For a demo test, compile both components from this branch in separate folders, disable AutoTrading and leave Allow live trading unchecked.

2026-11-22: MT4 EA **v111** (Half Close BY TRADE / ACTIVE CHART updates) was **compiled, tested, and in daily use**, as explicitly confirmed by Mahmoud on 2026-11-22. MT4 Hub **1.23**, MT5 EA **v75.17** and MT5 Hub **1.17** were compiled and tested by Mahmoud on 2026-11-19 (confirmed by the author; see `New-Graphic-Design/CHANGELOG.md`).

## Install (MT4)
1. Copy Compact/EA125 to MQL4/Experts/RM Compact 125 and compile RiskManager_EA_v125.mq4.
2. Copy Compact/Hub135 to MQL4/Indicators/RM Compact 135 and compile ExecutiveHub_v1.35.mq4.
3. For fresh installs only, copy MT4/MQL4_Files/RM_StrategySetups.txt into MQL4/Files if absent. Preserve existing data.

## Install (MT5, hedging account)
1. Copy `MT5/RiskManager_EA_MT5/` (all files, incl. `Sounds/`) to `MQL5/Experts/RiskManager_EA_MT5/` and compile `RM_RiskManager_Main.mq5` in MetaEditor.
2. Copy `MT5/ExecutiveHub_MT5/` to `MQL5/Indicators/ExecutiveHub_MT5/` and compile `RM_Hub_Main.mq5`.
3. Strategy list, context checklist and journal files are created automatically in `MQL5/Files/`.
4. Note: v75.15 renamed 22 shared inputs with an `In_` prefix, so old `.set` files must be re-saved.

## Docs
- `docs/changelogs/` — one changelog per version (Persian).
- Persian user guides: [MT4 Compact v125 / Hub 1.35](docs/guide/MT4-Compact-v125-Hub1.35-FA.pdf) and [MT5 v75.19 / Hub 1.17](docs/guide/RiskManager_Workstation_UserGuide_FA_MT5_v75.19_Hub1.17.pdf). Older PDFs are kept for history.
- `docs/reports/` — delivery reports.

## Tags
`mt4-v107`, `hub-v1.20`, `mt4-v108`, `hub-v1.21`, `hub-v1.22`, `mt4-v109`, `mt5-v75.16`, `mt5-v75.15`, `hub-mt5-v1.16`, `mt4-v110`, `hub-v1.23`, `mt5-v75.17`, `hub-mt5-v1.17` (tags are created via GitHub Releases)

Personal data (trade journals/CSV, logs, account numbers, personal `.set` files) must never be committed; see `.gitignore`.

## Trade dashboard (MT4 v109 / MT5 v75.16, no DLL)
The EA writes `RM_Dashboard.html` and `RM_Dashboard_Data.js` into `MQL4\Files` / `MQL5\Files` (data refreshed on every CSV export). Open the HTML in Chrome (double-click or bookmark). A reference copy of the page is in `Dashboard/`. No DLL imports are needed.
