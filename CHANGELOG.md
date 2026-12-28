# MT4 Compact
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
