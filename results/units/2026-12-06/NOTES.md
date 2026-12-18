# Notes on the 2026-12-06 units run

- Made with the first version of the scripts (fixed waits). Its `android-native.jsonl` has extra `density` and `widthDp` fields.
- On iOS a few pages loaded late, so the xS and L screenshots were blank and not kept. The L value comes from one manual re-run, labelled `ios-large-solo`.
- `ios-native.jsonl` was written afterwards from the simulator's device info and screenshot size.
- The first AX5 report shows body 17 px, sent before Dynamic Type applied; the summary uses the last report (53 px).
- `web-reports.jsonl` keeps every report, retries included. `units-summary.csv` uses the last report per setting with a real viewport.
- Since then the scripts wait for a *new* report, retry once, read each setting back before measuring, and start a fresh native log per run. The iOS part was rerun with them on 2026-12-18 (same values); the Android part hasn't been rerun yet.
