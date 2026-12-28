# Results

One folder per check, one dated folder per run: `results/<check>/<date>/`.

## What a run folder holds

- **Raw results:** `*.jsonl`, `*.json`, `*.tsv`, `*.txt` and screenshots, as the scripts saved them.
- **What it ran on:** `android-device.json`, `ios-device.json` (Simulator) or `iphone-device.json` (a real iPhone), with the device, OS, tool versions and time. A script writes it last, once the results are in place. Runs before 2026-12-26 don't have this file; some keep the same facts inside their result files, and the rest are as the check's README states.
- **Summaries:** `units-summary.csv`, `contrast.md`, `boxes.md`, `cases.md`, `speech.md`, `talkback.md`, `voiceover.md` and `state.md`. Each check's `summarize.py` makes them from the raw files. Don't edit them by hand. A run that covers one device only, or a real phone, may have none.

File names are lower case. Most Android files start with `android-`, Simulator files with `ios-` and real-iPhone files with `iphone-`. An Android run says in `android-device.json` whether it was an emulator or a phone. `android-talkback-focus.json` is a TalkBack walk made without gestures. A name ending in `-2` is a second walk of the same thing. When two devices were tested on one day, the second folder's name says which (`cases/2026-12-28-emulator`). In the roles check a file starts with the app instead (`compose-talkback.json`, `swiftui-voiceover.json`), and in the boxes check with the setting (`default-app.png`).

`tools/check_results.py` checks these rules. `tools/rebuild.sh` makes every summary again and fails if one changes.

## Good to know

- The docs quote the **newest** run for each platform and device.
- Folder names are UTC dates. Two early folders are a day behind: `units/2026-12-06` was run early on 2026-12-07 UTC, and `reflow/2026-12-17` just after midnight on 2026-12-18 UTC.
- Older runs are kept as they were. Five were made with earlier versions of the scripts or apps and are not rebuilt: `units/2026-12-06` (see its [NOTES.md](units/2026-12-06/NOTES.md)), `contrast/2026-12-07`, `roles/2026-12-10`, `roles/2026-12-17`, and `roles/2026-12-23`, whose `state.md` was written by hand.
- The speech in the walks is read from the screen reader's log or automation interface. No audio is kept.
- In `contrast/2026-12-18/web-reports.jsonl`, the row `ios-dark-ic` reports `moreContrast: false`, though Increase Contrast was on. The colors in that row are the Increase Contrast ones.

Results and images are under [CC BY 4.0](../LICENSE-DATA).
