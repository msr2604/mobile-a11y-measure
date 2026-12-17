# 📏 mobile-a11y-measure

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24919426.svg)](https://doi.org/10.5281/zenodo.24919426) [![CI](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml/badge.svg)](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml)

**Repeatable measurements of Android and iOS screens, for applying WCAG 2.2 to mobile apps.**

WCAG gives sizes in **CSS pixels**: 24 × 24 for tap targets, 320 wide for reflow. Apps use **dp** (Android) and **points** (iOS). This repo measures how they compare on the Android emulator and the iOS Simulator, with raw data and screenshots anyone can rerun. Input for the W3C draft [Guidance on Applying WCAG 2.2 to Mobile Applications](https://w3c.github.io/matf/).

## ✅ What we found so far

Every result below comes from **one Android emulator and the iOS Simulator (one device per check), each setting run once**. "Measured" means a script read the value; "inferred" means it follows from measured values but wasn't read directly. Sizes are **logical units, not millimetres**: how big a dp or point is on a real screen varies by phone.

| Question | Answer | How we know | Check |
|---|---|---|---|
| How many CSS px is 1 dp in Android Chrome? | **1 CSS px = 1 dp** | Measured (Chrome 145, API 37 emulator) | [units](checks/units/) |
| How many CSS px is 1 point in iOS Safari? | **1 CSS px = 1 point** | Inferred from `devicePixelRatio` 3 and the @3x screen (iOS 27.2 Simulator) | [units](checks/units/) |
| Can an Android phone show a 320 CSS px wide view (reflow)? | **Yes.** The largest *Display size* gives exactly **320 dp**; landscape leaves 296 dp height after the status bar | Measured (API 37 emulator, one screen size) | [reflow](checks/reflow/) |
| Does Android *Font size* change web text in Chrome? | **No**, not in this run (16 px stayed 16 px at font scale 2.0) | Measured, Chrome only (not WebView) | [units](checks/units/) |
| Does iOS *Dynamic Type* change web text in Safari? | **Only text using the system font**: 14 → 17 → 23 → 53 px. `16px` stays 16 px | Measured (iOS 27.2 Simulator) | [units](checks/units/) |
| How big does sp text get at each Android *Font size* step? | Non-linear above 1.0: at 2.0, 12 sp → 24 dp (2×) but 57 sp → 62 dp (1.09×) | Measured with `TextView.getTextSize()` (Views only) | [fontscale](checks/fontscale/) |
| Do iOS default colors pass WCAG contrast on white? | **Often not.** Blue 3.52, red 3.57, gray 3.26, secondary label 3.44 (need 4.5 for text) | Measured through Safari's `-apple-system-*` colors, not native `UIColor` | [contrast](checks/contrast/) |
| Does TalkBack say role and state for standard and custom controls? | Standard widgets: yes. Some common workarounds lose the role or the state (e.g. a `ToggleButton` with the same on/off text never says its state) | Measured from TalkBack 17.0 speech output | [roles](checks/roles/) |
| What does VoiceOver say for iOS custom controls? | A custom checkbox with the toggle-button trait is read as "Switch button" and says no state when unchecked; custom radios say no state when not selected | Measured with Apple's VoiceOver automation (iOS 27.2 Simulator, Xcode 27.3) | [roles](checks/roles/) |

| Android, default | Android, largest Display size | iOS, Dynamic Type xxxL | iOS, Dynamic Type AX5 |
|---|---|---|---|
| <img src="docs/images/android-default.png" width="180" alt="Android Chrome: viewport 411 CSS px wide, devicePixelRatio 2.625"> | <img src="docs/images/android-displaymax.png" width="180" alt="Android Chrome at largest Display size: viewport 320 CSS px wide, devicePixelRatio 3.375"> | <img src="docs/images/ios-extra-extra-extra-large.png" width="180" alt="iOS Safari at Dynamic Type xxxL: system body text 23 px"> | <img src="docs/images/ios-accessibility-extra-extra-extra-large.png" width="180" alt="iOS Safari at Dynamic Type AX5: system body text 53 px"> |
| 411 CSS px wide | **320 CSS px wide** | body text 23 px | body text 53 px |

## ⚙️ How it works

```mermaid
flowchart LR
    S[Script<br/>adb / simctl] -->|1. change a setting<br/>and check it applied| D[Emulator or<br/>Simulator]
    S -->|2. open a test page<br/>or a small test app| D
    D -->|3a. page sends what it measured| V[Local server<br/>tools/serve.py]
    D -->|3b. app logs to logcat| S
    D -->|3c. TalkBack speech, via talkover| S
    V --> R[(results/check/date<br/>raw logs + screenshots)]
    S -->|4. save what the OS reports| R
```

Web checks (units, contrast) use a test page; Android checks (fontscale, reflow, roles) use a tiny app built without Gradle. The roles check reads TalkBack's speech with [talkover](https://github.com/msr2604/mweb-talkover), and VoiceOver's with a small Xcode UI test.

Each check has its own folder in `checks/` with a README. Shared helpers are in `tools/`, and each run saves to `results/<check>/<date>/`.

## 📝 Cite and license

> Raut, M. (2026). *mobile-a11y-measure: repeatable Android and iOS measurements for applying WCAG 2.2 to mobile apps* (Version 0.2.0) [Software and data]. Zenodo. https://doi.org/10.5281/zenodo.24919426

For BibTeX, use GitHub's **"Cite this repository"** button. Code is [MIT](LICENSE); results and images are [CC BY 4.0](LICENSE-DATA), free to reuse with credit.
