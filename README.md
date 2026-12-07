# 📏 mobile-a11y-measure

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24919426.svg)](https://doi.org/10.5281/zenodo.24919426) [![CI](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml/badge.svg)](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml)

**Repeatable measurements of Android and iOS screens, for applying WCAG 2.2 to mobile apps.**

WCAG gives sizes in **CSS pixels**: 24 × 24 for tap targets, 320 wide for reflow. Apps use **dp** (Android) and **points** (iOS). This repo measures how they compare on the Android emulator and the iOS Simulator, with raw data and screenshots anyone can rerun. Input for the W3C draft [Guidance on Applying WCAG 2.2 to Mobile Applications](https://w3c.github.io/matf/).

## ✅ What we found so far

| Question | Answer |
|---|---|
| How big is a CSS pixel on Android? | **1 CSS px = 1 dp** in Chrome |
| How big is a CSS pixel on iOS? | **1 CSS px = 1 point** in Safari |
| Can a phone show a 320 CSS px wide page (reflow)? | **Yes.** Android's largest *Display size* gives exactly **320 CSS px** |
| Does Android *font size* change web text in Chrome? | **No**, not in this run (16 px stayed 16 px at font scale 2.0) |
| Does iOS *Dynamic Type* change web text in Safari? | **Only for text using the system font**: 14 → 17 → 23 → 53 px. `16px` stays 16 px. |

Method, caveats and how to rerun: [checks/units/](checks/units/). Data: [units-summary.csv](results/units/2026-12-06/units-summary.csv).

| Android, default | Android, largest Display size | iOS, Dynamic Type xxxL | iOS, Dynamic Type AX5 |
|---|---|---|---|
| <img src="docs/images/android-default.png" width="180" alt="Android Chrome: viewport 411 CSS px wide, devicePixelRatio 2.625"> | <img src="docs/images/android-displaymax.png" width="180" alt="Android Chrome at largest Display size: viewport 320 CSS px wide, devicePixelRatio 3.375"> | <img src="docs/images/ios-extra-extra-extra-large.png" width="180" alt="iOS Safari at Dynamic Type xxxL: system body text 23 px"> | <img src="docs/images/ios-accessibility-extra-extra-extra-large.png" width="180" alt="iOS Safari at Dynamic Type AX5: system body text 53 px"> |
| 411 CSS px wide | **320 CSS px wide** | body text 23 px | body text 53 px |

## ⚙️ How it works

```mermaid
flowchart LR
    S[Script<br/>adb / simctl] -->|1. change a setting| D[Emulator or<br/>Simulator]
    S -->|2. open the test page| D
    D -->|3. page sends what it measured| V[Local server<br/>tools/serve.py]
    V --> R[(results/check/date<br/>raw logs + screenshots)]
    S -->|4. save what the OS reports| R
    R -->|5. tools/summarize.py| T[summary table .csv]
```

Each check has its own folder in `checks/` with a README. Shared helpers are in `tools/`, and each run saves to `results/<check>/<date>/`.

## 📝 Cite and license

> Raut, M. (2026). *mobile-a11y-measure: repeatable Android and iOS measurements for applying WCAG 2.2 to mobile apps* (Version 0.1.2) [Software and data]. Zenodo. https://doi.org/10.5281/zenodo.24919426

For BibTeX, use GitHub's **"Cite this repository"** button. Code is [MIT](LICENSE); results and images are [CC BY 4.0](LICENSE-DATA), free to reuse with credit.
