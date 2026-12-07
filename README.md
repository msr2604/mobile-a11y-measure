# 📏 mobile-a11y-measure

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24919426.svg)](https://doi.org/10.5281/zenodo.24919426) [![CI](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml/badge.svg)](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml)

**Repeatable measurements of Android and iOS screens, for applying WCAG 2.2 to mobile apps.**

WCAG gives sizes in web units. A tap target must be 24 × 24 **CSS pixels**, and reflow is tested at **320 CSS pixels** wide. Mobile apps use their own units: **dp/sp** on Android and **points** on iOS. How do they compare?

This repo answers that kind of question with measurements, not guesses. Each check runs on the Android emulator and the iOS Simulator, saves raw data and screenshots, and builds a small table from them. Anyone can rerun it and compare.

## ✅ What we found so far

| Question | Answer | Where |
|---|---|---|
| How big is a CSS pixel on Android? | **1 CSS px = 1 dp** in Chrome. `devicePixelRatio` equals the screen density (2.625 at 420 dpi, 3.375 at 540 dpi). | [units check](checks/units/) |
| How big is a CSS pixel on iOS? | **1 CSS px = 1 point** in Safari (`devicePixelRatio` 3 on a @3x iPhone). | [units check](checks/units/) |
| Can a phone show a 320 CSS px wide page (WCAG reflow)? | **Yes.** On Android, the largest *Display size* setting gives a viewport exactly **320 CSS px** wide. | [units check](checks/units/) |
| Does Android *font size* change web text in Chrome? | **Not in this run.** At font scale 2.0, page text stayed 16 px. Chrome's own text-scaling setting wasn't checked. | [units check](checks/units/) |
| Does iOS *Dynamic Type* change web text in Safari? | **Only for text that asks for it.** `16px` stays 16 px. Text set to the system body font follows Dynamic Type: 14 → 17 → 23 → 53 px. | [units check](checks/units/) |

The full table is in [results/units/2026-12-06/units-summary.csv](results/units/2026-12-06/units-summary.csv).

## 👀 See it

The test page prints what the browser measures. The grey square is 100 CSS px wide.

| Android, default | Android, largest Display size | iOS, Dynamic Type xxxL | iOS, Dynamic Type AX5 |
|---|---|---|---|
| <img src="docs/images/android-default.png" width="180" alt="Android Chrome: viewport 411 CSS px wide, devicePixelRatio 2.625"> | <img src="docs/images/android-displaymax.png" width="180" alt="Android Chrome at largest Display size: viewport 320 CSS px wide, devicePixelRatio 3.375"> | <img src="docs/images/ios-extra-extra-extra-large.png" width="180" alt="iOS Safari at Dynamic Type xxxL: system body text 23 px"> | <img src="docs/images/ios-accessibility-extra-extra-extra-large.png" width="180" alt="iOS Safari at Dynamic Type AX5: system body text 53 px"> |
| 411 CSS px wide | **320 CSS px wide** | body text 23 px | body text 53 px |

## ⚙️ How a check works

```mermaid
flowchart LR
    S[Script<br/>adb / simctl] -->|1. change a setting| D[Emulator or<br/>Simulator]
    S -->|2. open the test page| D
    D -->|3. page sends what it measured| V[Local server<br/>tools/serve.py]
    V --> R[(results/check/date<br/>raw logs + screenshots)]
    S -->|4. save what the OS reports| R
    R -->|5. tools/summarize.py| T[summary table .csv]
```

For each setting:

1. The script changes one system setting, such as font scale.
2. It opens the test page.
3. The page measures itself and sends the numbers to the local server.
4. The script saves the screenshot and the OS values (density, screen size).
5. A summary script joins both sides into one table.

## 🗂️ What's in the repo

```text
checks/units/     the units check: test page, Android + iOS scripts, method notes
tools/            shared helpers: local server, summary builder
results/units/    one folder per run: raw logs, screenshots, summary table
docs/images/      small screenshots used in this README
```

Each check lives in its own folder under `checks/`, with its own README. New checks (font scaling in native apps, target sizes, contrast of default components) will be added the same way.

## ▶️ Run it yourself

You need: the Android SDK with an emulator (Chrome installed), and/or Xcode with an iOS Simulator. Python 3, no extra packages.

```bash
python3 tools/serve.py results/units/my-run/web-reports.jsonl
```

```bash
checks/units/android.sh results/units/my-run
```

```bash
checks/units/ios.sh "<simulator name>" results/units/my-run
```

```bash
python3 tools/summarize.py results/units/my-run
```

Start the server first and keep it running while the scripts run. Details and caveats are in [checks/units/README.md](checks/units/README.md).

## ⚠️ Limits

- Emulator and simulator only, one screen size per platform so far.
- Logical units only (CSS px, dp, pt). No physical millimetres.
- These are measurements, not conformance advice.

## 🔗 Related

- W3C Mobile Accessibility Task Force draft: [Guidance on Applying WCAG 2.2 to Mobile Applications](https://w3c.github.io/matf/)
- Discussion of these units: [w3c/matf#260](https://github.com/w3c/matf/issues/260)

## 📝 How to cite

If you use these measurements, screenshots or scripts, please cite them. For example, in a paper, an issue or a report:

> Raut, M. (2026). *mobile-a11y-measure: repeatable Android and iOS measurements for applying WCAG 2.2 to mobile apps* (Version 0.1.2) [Software and data]. Zenodo. https://doi.org/10.5281/zenodo.24919426

```bibtex
@software{raut_mobile_a11y_measure,
  author  = {Raut, Mayuresh},
  title   = {mobile-a11y-measure: repeatable Android and iOS measurements for applying WCAG 2.2 to mobile apps},
  year    = {2026},
  version = {0.1.2},
  publisher = {Zenodo},
  doi     = {10.5281/zenodo.24919426},
  url     = {https://doi.org/10.5281/zenodo.24919426}
}
```

The DOI above always points to the latest version. GitHub's **"Cite this repository"** button (from [CITATION.cff](CITATION.cff)) gives the same citation in APA and BibTeX.

## 📄 License

- **Code** (scripts, test page, tools): [MIT](LICENSE). Keep the copyright notice when you copy it.
- **Results and images** (`results/`, `docs/images/`): [CC BY 4.0](LICENSE-DATA). You can reuse them anywhere, as long as you credit this repository.
