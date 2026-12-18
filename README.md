# 📏 mobile-a11y-measure

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24919426.svg)](https://doi.org/10.5281/zenodo.24919426) [![CI](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml/badge.svg)](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml)

**Repeatable measurements of Android and iOS screens, for applying WCAG 2.2 to mobile apps.**

WCAG gives sizes in **CSS pixels** (24 × 24 tap targets, 320 px reflow). Apps use **dp** and **points**. This repo measures how they line up on the Android emulator and iOS Simulator, and what screen readers really say, in native, Flutter and React Native apps. The goal: replace guesses about mobile accessibility with numbers anyone can rerun.

<p align="center"><img src="docs/images/units.svg" width="560" alt="Android Chrome at default, font size 2.0 and largest Display size: 1 CSS px is 1 dp every time; only Display size shrinks the viewport to 320 px"></p>

## ✅ Findings

| | Question | Answer | Check |
|---|---|---|---|
| 📐 | 1 dp in Android Chrome? | **1 CSS px** (measured) | [units](checks/units/) |
| 📐 | 1 point in iOS Safari? | **1 CSS px** (real iPhone 16e: 390 CSS px = Apple's 390 pt) | [units](checks/units/) |
| ↔️ | Can phones show a 320 px wide view? | **Yes**: Android largest Display size = 320 dp (landscape 296 dp high); iPhone Larger Text Display Zoom = 320 CSS px in Safari (landscape 256 high) | [reflow](checks/reflow/) |
| 🔠 | Does Android Font size reach web text? | **No** in Chrome: 16 px stays 16 px at 2.0 | [units](checks/units/) |
| 🔠 | Does iOS Dynamic Type reach web text? | **Only the system font**: 14 → 17 → 23 → 53 px | [units](checks/units/) |
| 🔠 | How big does sp text get? | **Non-linear**: at 2.0, 12 sp → 24 dp but 57 sp → 62 dp | [fontscale](checks/fontscale/) |
| 🎨 | Do iOS system colors pass 4.5:1 on white? | **Often not**: blue 3.52, red 3.57, gray 3.26 | [contrast](checks/contrast/) |
| 🗣️ | Do screen readers say role and state? | Standard controls yes; common custom ones lose the state (both platforms) | [roles](checks/roles/) |
| 🧩 | Do Flutter, React Native and Compose sound like native? | **No**, and the same code differs by platform: Flutter links are "Button" on Android but "Link" on iOS; none of the three says "not checked" on Android. SwiftUI matches UIKit | [roles](checks/roles/frameworks.md) |

> [!NOTE]
> **Scope:** one Android emulator and one iOS Simulator, each setting run once; VoiceOver and the iOS units also confirmed on a real iPhone 16e. Logical units, not millimetres. Measurements, not conformance advice.

## ⚙️ How it works

```mermaid
flowchart LR
    S["Script<br/>checks/X/*.sh"] -->|"1 set + verify a setting"| D["Emulator /<br/>Simulator"]
    S -->|"2 open"| T["test page<br/>or tiny app"]
    T -->|"page reports"| V["tools/serve.py"]
    T -->|"app logs (logcat)"| S
    D -->|"TalkBack speech (talkover)<br/>VoiceOver speech (UI test)"| S
    V & S --> R[("results/check/date")]
```

Every script resets the device when it exits. Details, the shared `lib/` helpers and how to add a check: [docs/how-it-works.md](docs/how-it-works.md).

```text
checks/<check>/   README, scripts, test page or app      lib/    shared shell + Node helpers
results/<check>/<date>/   raw data + screenshots         tools/  server, contrast, figures
```

## 📝 Cite and license

> Raut, M. (2026). *mobile-a11y-measure: repeatable Android and iOS measurements for applying WCAG 2.2 to mobile apps* [Software and data]. Zenodo. https://doi.org/10.5281/zenodo.24919426

BibTeX: GitHub's **"Cite this repository"** button. Code [MIT](LICENSE); results and images [CC BY 4.0](LICENSE-DATA).
