# MT4 Compact

## EA 125 + Hub 1.35 · Automatic minimize
Executive Hub folds to HUB + after 60 seconds of inactivity. Panel clicks, dragging and active drawing movement restart its own timer. Open tools remain enabled. EA 125 is unchanged. [Persian PDF](docs/guide/MT4-Compact-v125-Hub1.35-FA.pdf) · [Verification](Compact/Verification-v125-FA.md).

## EA 125 + Hub 1.34 · Approved UI
[Persian guide](Compact/Release-FA.md) · [PDF](docs/guide/MT4-Compact-v125-Hub1.34-FA.pdf) · [Verification](Compact/Verification-v125-FA.md). Previous archive EA 124 + Hub 1.31.

## Hub 1.34 · Rectangle previews
Shade and Rectangle share the latest-pointer timer. Move only the second corner on changed samples. Defer history slices during preview. Final click coordinates and drawing styles are unchanged.

## Hub 1.33 · Selection colors
Selected items use blue across all five categories. Category headers, inactive swatches and chart drawing colors retain their original palettes.

## EA 125 · Spread display
Header S shows Ask minus Bid. Gold USD thresholds 0.50/0.70 USD, major FX pairs 1.2/2.0 pips. These are visual presets, not broker limits. SpreadWhiteMax and SpreadOrangeMax override them per chart. Other instruments show points in gray until both limits are supplied. No trading filters.

## Hub 1.32 · Tools
Tools follows Indicators. R/R and Measure Move retain their original object IDs and drawing handlers.

## Hub 1.32 · Indicators
Static levels, key times, dynamic levels and multi-timeframe controls use non-clickable headings. Single-slot pages prioritize controls.

## EA 125 · Reports
Reports default to the Utility top and match its scaled height. Saved drag positions take priority. Width, selectors and statistics are unchanged.

## EA 124 + Hub 1.31 · local archive
The EA header now has a six-dot grip. Hub opens on its home page with all categories collapsed and identifies the draggable header in free mode. [Persian guide](Compact/Release-FA.md) · [Validation](Compact/Verification-v124-FA.md).


## 2026-12-29 · EA 123 + Hub 1.30 · approved locally
EA 123 adds DPI-aware initial clearance for the Hub toggle while respecting saved positions. Reset the EA position with R to use the new default. No trading changes. [Persian guide](Compact/Release-FA.md) and [verification](Compact/Verification-v123-FA.md).


## Hub 1.30 · local preview for EA 122
Vertical accordion with paged overflow, a manual HUB + toggle and chart-local AUTO_DOCK / FREE_FLOAT. Standalone starts at the upper right when no position exists. Removed idle collapse and outbound news refresh requests. News uses existing cache data. [Guide and validation](Compact/Hub130/Guide-FA.md) · [1.29 inventory](Compact/Hub130/Inventory.md). No EA changes.


## 2026-12-29 · EA 122 + Hub 1.29
Open Risk and Floating adapt to chart width with full, abbreviated or stacked labels. Bar height, risk calculations and trading behavior are unchanged. [Persian guide](Compact/Release-FA.md) and [verification](Compact/Verification-v122-FA.md).


## 2026-12-29 · EA 121 + Hub 1.29
- EA 118 hides tagged prompts and clears stale reference and preview objects. EA 119 suppresses new BE arrows.
- EA 120 adds scoped manual BE with per-symbol quotes, ticket revalidation and tighter-stop protection.
- EA 121 limits Manage visibility to matching open positions on the chart symbol. ALL remains cross-symbol.
- Hub 1.29 moves Session and Key Time under the tabs, beside WMAP.
- [Persian guide](Compact/Release-FA.md) and [verification](Compact/Verification-v121-FA.md).


## 2026-12-28 · EA 117 + Hub 1.28
Hide Objects keeps the Hub background, controls and drag handle visible. Hub 1.28 stays unchanged. See [Persian guide](Compact/Release-FA.md) and [verification](Compact/Verification-v117-FA.md).

## 2026-12-28 · Phase 0
Baseline 7ab1e94. EA v112 and Hub 1.23 compiled in external copies with Errante MT4 MetaEditor. Both 0 errors, 0 warnings. Original sources and binaries remain in place. Build logs are next to the external copies in MT4-Compact-Builds. See Compact/Inventory.md.
Rollback for every phase uses a separate installation folder. Detach the experimental builds on demo and load the previous pair from their original folders. Never delete the terminal Files directory or global variables.
## 2026-12-28 · Phase 1 candidate · Hub 1.24
Draw now includes D/W/M H/L, drawing R/R, Measure Move, Session and Key Time. Isolated time header, drawing prefixes and chart-specific session switches. Build 0 errors and 0 warnings. See Compact/Migration.md. Phase 2 blocked pending demo verification. Reserve EA 113 for cleanup.
## 2026-12-28 · Phase 3 isolated preview · EA 114 and Hub 1.25
Phase 2 remains blocked. The legacy tool sources and original v112 installation are preserved. Compact uses two tabs, an independent status bar and report window, automatic management visibility for market positions with this magic number, native drag handles, and chart-specific position keys. Paired Hub can request the EA news-cache refresh. UI-only geometry changes in trade and tagging window builders. Both builds 0 errors and 0 warnings. Roll back to the original pair. No live release.
## 2026-12-28 · Hub preview verification
Exclude all seven new Hub buttons from the raise-on-creation trigger. Cancel only armed Fibo previews. WM Markets MT4 builds 1.24 and 1.25 both 0 errors and 0 warnings.
## 2026-12-28 · Phase 4 preview · EA 115
Direct chart ticket buttons reuse the existing context, strategy, mental state and setup workflow. Revalidate account, ticket, symbol, market type and magic before saves. No native line modification. WM Markets MT4 compile 0 errors and 0 warnings. For rollback use EA 114 with Hub 1.25.
## 2026-12-28 · Phase 5 static checks
Added reproducible source checks and a Persian demo checklist. All static checks passed. Runtime regression, screenshot review and the Phase 1 gate remain outstanding. Only EX4 copies were installed, in separate WM Markets folders.
## 2026-12-28 · EA 116 and Hub 1.26 · demo preview
Drag the blank header with the left mouse button and release to place the outlined panel. R restores default placement. Reports support the same gesture. Hub measures the whole chart and resolves overlap by moving. All seven migrated tools are in Ind. Drawing previews move the second point in place. Scroll events are coalesced, history is rendered in slices, and EA zoom no longer rebuilds an unchanged panel. Previous releases are retained.

WM Markets MetaEditor compiled both with 0 errors and 0 warnings. Static checks in Compact/verify.cjs passed, including 128 placement scenarios. Runtime latency, viewport changes, drag release, history completion, overlapping panels and high DPI remain demo checks. Load only the new pair on a fresh demo chart. Roll back to EA 115 and Hub 1.25 by detaching the new pair and loading the previous binaries. No live deployment or main merge.
## 2026-12-28 · Hub 1.27 · pointer preview test
R/R, Measure Move and Label share a latest-coordinate queue and a temporary 16 ms timer target. Final placement uses click coordinates. Label preview creation no longer triggers raising the entire panel. Esc cancels the label. No EA changes. WM Markets MT4 compile 0 errors and 0 warnings. Static checks and simulated queue tests passed. Actual timing and smoothness remain unverified. On demo replace Hub 1.26 with 1.27 and keep EA 116. Roll back by removing 1.27 and attaching 1.26.
## 2026-12-28 · Hub 1.28 · drag preview
Reuse the fast timer during header drag. Paint only changed outlines, defer routine timer work during movement, use release coordinates and skip font fitting on drop. WM Markets MetaEditor 0 errors and 0 warnings. Simulated coordinates and static checks passed. Smoothness on demo remains unverified. Keep EA 116 and revert to Hub 1.27 if needed.
## 2026-12-28 · MT4 Compact UI sign-off · EA 116 and Hub 1.28
User confirmed smooth Hub dragging after the drawing and label fixes. The WM Markets binaries matched the archived builds. Both compiler logs report zero errors and warnings. See Compact/Release-FA.md for scope and rollback. Tag mt4-compact-v116-hub-v1.28.
## 2026-12-28 · EA 117 · Hide Objects demo fix
Exclude Hub 1.28 controls, background, shadows and drag outline from the visibility snapshot. Drawings remain eligible. WM Markets compiler 0 errors and 0 warnings. Filter tests passed. Demo confirmation pending. Restore hidden objects before switching EA versions. Roll back to EA 116 with Hub 1.28.
