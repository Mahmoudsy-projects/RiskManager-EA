# Trader OS

[MT4 installer 1.48](Releases/TraderOS-1.48.zip) · [Source](TraderOS/MT4/1.48) · [راهنمای فارسی](TraderOS/MT4/1.48/GUIDE-FA.md)

Copy MQL4 and templates into the MT4 data folder. Attach TraderOS_v1.48 to a regular chart and choose **Trading** or **Backtest**. The default prompt waits for your selection on terminal restart, so trade management stays paused until you choose. Set AskOnAttach to false to start the configured workspace directly. Trading can manage real orders when permitted.

The optional TraderOS-Trading-1.48 template loads Trading, Executive Hub and Technical Hub together on a clean chart. It replaces the chart layout. Avoid duplicate managers. Test on a demo account first.

## Component archive


A risk-management and trade-discipline toolkit for MetaTrader. It is **not** a trading strategy and generates no buy/sell signals; the trader makes every trade decision.

| Component | Platform | Version | Folder |
|---|---|---|---|
| RiskManager EA | MT4 | v132 | `Compact/EA132/` |
| Strategy list data | MT4 | v107 | `MT4/MQL4_Files/` |
| Executive Hub (indicator) | MT4 | v1.44 | `Compact/Hub144/` |
| RiskManager EA | MT5 | v75.19 | `MT5/RiskManager_EA_MT5/` |
| Executive Hub (indicator) | MT5 | v1.17 | `MT5/ExecutiveHub_MT5/` |

## MT4 Compact

MT4 EA 132 adds in-chart rules, trade management and journal categories, strategy-specific setups, CSV and HTML export guidance, and cleanup of obsolete Auto Trail previews. Executive Hub 1.44 adds a three-range Volume Profile with nearest closed-bar selection, moving average modes and session-based SOB controls. MTF candles are now in [Technical Hub](https://github.com/Mahmoudsy-projects/TECHNICAL-HUB).

[راهنمای اکسپرت](Compact/EA132/Guide-FA.md) · [راهنمای هاب](Compact/Hub144/README-FA.md)

Both builds compiled without warnings. Use a demo account for validation. Full trade execution regression remains unverified.

## Earlier milestones
The Key Time WINDOW changes are in MT4 EA **v112** and MT5 EA **v75.19**. MT5 compilation and terminal validation remain pending.

### MT4 high-DPI update

Risk Manager **v112** and Executive Hub **v1.23** now fit their controls and text to the terminal DPI and chart size. The Hub also checks the visible Risk Manager panel when reserving space. The existing version numbers and trading settings are unchanged.

Both MT4 builds compiled with **0 errors and 0 warnings**. Geometry checks covered 100%, 125%, 150% and 200% scaling. These checks do not verify rendering on every monitor. For a demo test, compile both components from this branch in separate folders, disable AutoTrading and leave Allow live trading unchecked.

2026-11-22: MT4 EA **v111** (Half Close BY TRADE / ACTIVE CHART updates) was **compiled, tested, and in daily use**, as explicitly confirmed by Mahmoud on 2026-11-22. MT4 Hub **1.23**, MT5 EA **v75.17** and MT5 Hub **1.17** were compiled and tested by Mahmoud on 2026-11-19 (confirmed by the author; see `New-Graphic-Design/CHANGELOG.md`).

## Install (MT4)
1. Copy Compact/EA132 to MQL4/Experts/RM Compact 132 with its headers and icon. Copy the three WAV files from Sounds to the terminal Sounds folder if missing, then compile RiskManager_EA_v132.mq4.
2. Copy Compact/Hub144 to MQL4/Indicators/RM Compact 144 and compile ExecutiveHub_v1.44.mq4.
3. For fresh installs only, copy MT4/MQL4_Files/RM_StrategySetups.txt into MQL4/Files if absent. Preserve existing data.

## Install (MT5, hedging account)
1. Copy `MT5/RiskManager_EA_MT5/` (all files, incl. `Sounds/`) to `MQL5/Experts/RiskManager_EA_MT5/` and compile `RM_RiskManager_Main.mq5` in MetaEditor.
2. Copy `MT5/ExecutiveHub_MT5/` to `MQL5/Indicators/ExecutiveHub_MT5/` and compile `RM_Hub_Main.mq5`.
3. Strategy list, context checklist and journal files are created automatically in `MQL5/Files/`.
4. Note: v75.15 renamed 22 shared inputs with an `In_` prefix, so old `.set` files must be re-saved.

## Docs
- `docs/changelogs/` — one changelog per version (Persian).
- Persian user guides: [Archived MT4 Compact v124 / Hub 1.31](docs/guide/MT4-Compact-v124-Hub1.31-FA.pdf) and [MT5 v75.19 / Hub 1.17](docs/guide/RiskManager_Workstation_UserGuide_FA_MT5_v75.19_Hub1.17.pdf). Older PDFs are kept for history.
- `docs/reports/` — delivery reports.

## Tags
`mt4-v107`, `hub-v1.20`, `mt4-v108`, `hub-v1.21`, `hub-v1.22`, `mt4-v109`, `mt5-v75.16`, `mt5-v75.15`, `hub-mt5-v1.16`, `mt4-v110`, `hub-v1.23`, `mt5-v75.17`, `hub-mt5-v1.17` (tags are created via GitHub Releases)

Personal data (trade journals/CSV, logs, account numbers, personal `.set` files) must never be committed; see `.gitignore`.

## Trade dashboard (MT4 v109 / MT5 v75.16, no DLL)
The EA writes `RM_Dashboard.html` and `RM_Dashboard_Data.js` into `MQL4\Files` / `MQL5\Files` (data refreshed on every CSV export). Open the HTML in Chrome (double-click or bookmark). A reference copy of the page is in `Dashboard/`. No DLL imports are needed.
