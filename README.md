# 📏 mobile-a11y-measure

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24919426.svg)](https://doi.org/10.5281/zenodo.24919426) [![CI](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml/badge.svg)](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml)

**Small, repeatable measurements of how Android and iOS really behave for accessibility.**

WCAG gives sizes in CSS pixels. Phones use dp and points. Screen readers say whatever the toolkit hands them. This repo measures those things on an Android emulator and an iOS Simulator, and keeps the scripts, the test apps and the raw results together so anyone can run them again.

It is for people who build, test or write guidance for accessible mobile apps.

<p align="center"><img src="docs/images/roles.svg" width="720" alt="What TalkBack says for an unchecked checkbox, an unselected radio button and a link in Android Views, Jetpack Compose, Flutter and React Native. Only Views says not checked."></p>

## ✅ What was found

| | Question | Short answer | Check |
|---|---|---|---|
| 📐 | How big is 1 dp or 1 pt on the web? | **1 CSS px**, in Android Chrome and iOS Safari | [units](checks/units/) |
| 🟥 | On a real phone, is a 44 pt or 44 dp box as big as a 44 CSS px box? | **Yes**, on an iPhone 16e and a Pixel 10 Pro XL. But 44 is 7.0 to 8.9 mm, depending on phone and zoom | [boxes](checks/boxes/) |
| ↔️ | Can a phone screen be only 320 px wide? | **Yes**, at the largest Display size (Android) or Display Zoom (iPhone) | [reflow](checks/reflow/) |
| 🔠 | Does the system text size change web text? | iOS: **only text in the system font**. Android Chrome: **no** | [units](checks/units/) |
| 🔠 | Does Android's 200% font size double all text? | **No.** 12 sp doubles to 24 dp, but 57 sp only reaches 62 dp | [fontscale](checks/fontscale/) |
| 🎨 | Do iOS system colors pass 4.5 to 1 on white? | **Not by default**: blue 3.52, red 3.57, gray 3.26 | [contrast](checks/contrast/) |
| 🗣️ | Do Compose, Flutter and React Native sound like native? | **No.** On Android, none of the three says "not checked" for an empty checkbox | [roles](checks/roles/) |
| 🧪 | Which way of testing finds a broken control? | **It depends.** For 10 planted faults, automated checks reported errors on 2 | [cases](checks/cases/) |

> [!NOTE]
> **Tested on:** an Android 17 emulator (Chrome 145, TalkBack 17.0), an iPhone 17 Simulator (iOS 27.2), and for a few checks a real iPhone 16e and Pixel 10 Pro XL. Each setting was run once. Other devices and versions can differ, and nothing here says whether an app passes WCAG.

## 🚀 Try it

**No phone or emulator needed.** Rebuild every table and chart from the saved results:

```bash
git clone https://github.com/msr2604/mobile-a11y-measure && cd mobile-a11y-measure
python3 tools/figures.py
```

**With an Android emulator running**, the quickest real check takes about a minute:

```bash
checks/fontscale/android.sh results/fontscale/$(date -u +%F)
```

Every check runs the same way: `checks/<check>/<platform>.sh <new-results-folder>`. The script checks each setting took, saves the results, then puts the device back and removes its test app.

## 🧰 What you need

| To run | You need |
|---|---|
| Charts and tables from saved results | Python 3.9+ |
| Android checks (units, fontscale, reflow) | macOS or Linux, a JDK, the Android SDK (platform 36 and build-tools), a running emulator |
| iOS checks (units, contrast) | macOS, Xcode, a booted Simulator |
| Boxes on a real phone ([boxes](checks/boxes/)) | iPhone: macOS, Xcode, a paired iPhone on the same Wi-Fi, an Apple team. Android: a phone with USB debugging, plus the Android tools above |
| Screen-reader walks ([roles](checks/roles/)) | Android: Node 20+ and [mweb-talkover](https://github.com/msr2604/mweb-talkover). iOS: Xcode 27+ |
| The Flutter and React Native test apps | Flutter; Node and CocoaPods. Compose brings its own Gradle and needs SDK platform 37 |

## ⚙️ How it works

```mermaid
flowchart LR
    accTitle: How a check runs
    accDescr: A script changes a setting on the emulator or Simulator, opens a test page or app, and saves what it reports to a results folder. Summaries and charts are made from those files.
    S["🧪 Script<br/>checks/units/android.sh"] -->|"1 set a setting,<br/>read it back"| D["📱 Emulator or<br/>Simulator"]
    S -->|"2 open"| T["Test page<br/>or small app"]
    T -->|"3 reports what<br/>it measured"| R[("💾 results/units/<br/>2026-12-18/")]
    R -->|"summarize.py<br/>figures.py"| F["📊 Tables<br/>and charts"]
```

More in [docs/how-it-works.md](docs/how-it-works.md): the rules every script follows, where things are, and how to add a check.

## 📝 Cite and license

> Raut, M. (2026). *mobile-a11y-measure: repeatable Android and iOS measurements for applying WCAG 2.2 to mobile apps* [Software and data]. Zenodo. https://doi.org/10.5281/zenodo.24919426

GitHub's **"Cite this repository"** button gives BibTeX. Code is [MIT](LICENSE); results and images are [CC BY 4.0](LICENSE-DATA).
