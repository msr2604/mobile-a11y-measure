# mobile-a11y-measure

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24919426.svg)](https://doi.org/10.5281/zenodo.24919426) [![CI](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml/badge.svg)](https://github.com/msr2604/mobile-a11y-measure/actions/workflows/ci.yml)

Repeatable measurements of how Android and iOS behave for accessibility: sizes, text scaling, contrast, and what screen readers say.

Accessibility rules are mostly written in web terms: CSS pixels, and names, roles and states from HTML and ARIA. Apps are built in dp, points and platform properties, and a screen reader turns those properties into speech by its own rules. These checks measure how the two line up. The scripts, the test apps and the raw results are kept together, so anyone can run them again.

It is for people who build or test mobile apps, maintain a UI toolkit, or write guidance for either.

## Results

| Question | Short answer | Check |
|---|---|---|
| How big is 1 dp or 1 pt on the web? | **1 CSS px**, in Android Chrome and iOS Safari | [units](checks/units/) |
| On a real phone, is a 44 pt or 44 dp box as big as a 44 CSS px box? | **Yes**, on an iPhone 16e and a Pixel 10 Pro XL. But 44 is 7.0 to 8.9 mm, depending on phone and zoom (worked out from each phone's published pixel density) | [boxes](checks/boxes/) |
| Can a phone screen be only 320 CSS px wide? | **Yes**, at the largest Display size (Android) or Display Zoom (iPhone) | [reflow](checks/reflow/) |
| Does the system text size change web text? | iOS Safari: **only text that uses Apple's text styles**. Android Chrome 145: **no** | [units](checks/units/) |
| Does Android's largest Font size double all text? | **No.** 12 sp (Android's text unit) doubles to 24 dp, but 57 sp only reaches 62 dp | [fontscale](checks/fontscale/) |
| Does the end of iPhone's text size slider give the largest text? | **No.** Body text reaches 135% there, and 312% with Larger Accessibility Sizes on | [fontscale](checks/fontscale/) |
| Do iOS system colors reach 4.5 to 1 on white, the contrast WCAG asks of text? | **Most don't** by default: blue 3.52, red 3.57, gray 3.26. Indigo does (5.09) | [contrast](checks/contrast/) |
| Does the same control sound the same in every toolkit? | **No, and it changes with the screen reader's version.** All four Android toolkits expose an unchecked checkbox's state. On reaching it, TalkBack 17.0 said "not checked" only for Android Views; TalkBack 17.2 says it for all four. A React Native checkbox is still silent when ticked, on both | [roles](checks/roles/) |
| Which way of testing finds a faulty control? | **No single one.** Of 10 planted faults, automated checks flagged 2 as errors, and reading the screen reader's speech alone missed 2 on Android and 3 on iOS | [cases](checks/cases/) |

<p align="center"><img src="docs/images/roles.svg" width="720" alt="What TalkBack 17.0 and 17.2 say on reaching an unchecked checkbox and an unselected radio button in Android Views, Jetpack Compose, Flutter and React Native. On 17.0 only Views says not checked for the checkbox. On 17.2 all four do."></p>

> [!NOTE]
> **Tested on:** an Android 17 emulator (Chrome 145, TalkBack 17.0 and 17.2) and an iPhone 17 Simulator (iOS 27.2). Some checks were repeated on a real iPhone 16e (iOS 27.2.1) and a real Pixel 10 Pro XL (Android 17, TalkBack 17.2). Other devices and versions can differ. See [Limits](#limits).

## Run it

With no phone or emulator, make every table and chart again from the saved results:

```bash
git clone https://github.com/msr2604/mobile-a11y-measure && cd mobile-a11y-measure
tools/rebuild.sh
```

With an Android emulator running, the quickest real check takes about a minute:

```bash
checks/fontscale/android.sh results/fontscale/$(date -u +%F)
```

Every check runs the same way: `checks/<check>/<platform>.sh <new-results-folder>`. The roles check takes an app name too, and the boxes check needs a real phone. A script checks that each setting took, saves the results and what it ran on, then puts display settings back to defaults and removes its test app.

## What you can reuse

- Six like-for-like sample apps: one screen of common controls in Android Views, Jetpack Compose, UIKit, SwiftUI, Flutter and React Native ([checks/roles](checks/roles/)).
- 15 sample controls for Android and iOS: 10 with one planted fault, 4 correct and 1 open case, with the properties each should expose listed in [`cases.json`](checks/cases/cases.json) ([checks/cases](checks/cases/)).
- [`Nodes.java`](lib/android-nodes/Nodes.java), which prints what every control on an Android screen exposes, for any app, without its source code.
- Shell helpers for driving an emulator or Simulator and resetting it afterwards ([lib](lib/)).
- All raw results, under CC BY 4.0 ([results](results/)).

## What you need

| To run | You need |
|---|---|
| Charts and tables from saved results | Python 3.9+ |
| Android checks (units, fontscale, reflow) | macOS or Linux, a JDK, the Android SDK (platform 36 and build-tools), a running emulator. On Linux set `ANDROID_HOME` |
| iOS checks (units, contrast, fontscale) | macOS, Xcode, a booted Simulator |
| Boxes on a real phone ([boxes](checks/boxes/)) | iPhone: macOS, Xcode, a paired iPhone on the same Wi-Fi, an Apple team. Android: a phone with USB debugging, plus the Android tools above |
| Screen-reader walks ([roles](checks/roles/), [cases](checks/cases/)) | Android: Node 22+ and [mweb-talkover](https://github.com/msr2604/mweb-talkover) 0.3.0 or newer. iOS: Xcode 27+ |
| The Flutter and React Native test apps | Flutter; Node and CocoaPods. The Compose and cases apps bring their own Gradle and need SDK platform 37 and a network connection for the first build |

## How it works

Each check has one script per platform. It installs a small test page or app, changes a setting or walks the screen with the screen reader, saves what was reported, and resets display settings. Tables and charts are made from the saved files.

[docs/how-it-works.md](docs/how-it-works.md) has the rules every script follows, where things are, and how to add a check. [Where name, role, state and value live on Android and iOS](docs/name-role-state-map.md) maps the web terms to each platform's properties.

## Limits

- Few devices. Most results come from one Android 17 emulator and one iOS 27.2 Simulator. Where a check was repeated on a real phone, its README says what matched and what didn't.
- Screen-reader results belong to the version tested. On the same emulator, with the same apps, TalkBack 17.2 spoke unchecked states that 17.0 left out ([roles](checks/roles/)).
- Few runs. Most checks were run on two or more days, and each README says what matched. The boxes check and the iPhone text sizes were run once.
- Speech is read, not heard. It comes from TalkBack's log and Apple's VoiceOver automation, not from recorded audio.
- Small sample apps. They show what a toolkit does with one control, not how often real apps get it wrong.
- No pass or fail. Nothing here says whether an app meets WCAG.

Each check's README lists its own limits. Earlier work is in [docs/related-work.md](docs/related-work.md).

## Contributing

Results from other devices and versions are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) says what to include.

## Cite and license

> Raut, M. (2026). *mobile-a11y-measure: repeatable measurements of Android and iOS accessibility behaviour* [Software and data]. Zenodo. https://doi.org/10.5281/zenodo.24919426

GitHub's **"Cite this repository"** button gives BibTeX. The DOI leads to the latest release; newer runs may be on the main branch. To cite one finding, name the check and the run date, for example "roles, 2026-12-26". Code is [MIT](LICENSE); results and images are [CC BY 4.0](LICENSE-DATA).
