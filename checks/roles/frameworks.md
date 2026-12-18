# Roles: native vs Flutter vs React Native

## TalkBack

2026-12-17, Android 17 emulator, TalkBack 17.0, Flutter 3.50.3, React Native 0.89.1. Same screen, labels and order as the native app ([android.md](android.md)). Raw: [`flutter-talkback.json`](../../results/roles/2026-12-17/flutter-talkback.json), [`rn-talkback.json`](../../results/roles/2026-12-17/rn-talkback.json). Apps: [`flutter-app/`](flutter-app/), [`rn-app/`](rn-app/) (core components + `accessibilityRole` / `accessibilityState`).

```bash
checks/roles/flutter-app/build.sh apk
adb install -r checks/roles/build/flutter-app/build/app/outputs/flutter-apk/app-debug.apk
PKG=measure.roles.rolesflutter TALKOVER=~/Projects/mweb-talkover node checks/roles/android-walk.mjs results/roles/<date>/flutter-talkback.json 30
# React Native: checks/roles/rn-app/build.sh apk, then the same with PKG=measure.roles.rn
```

| Item | Native Android | Flutter | React Native |
|---|---|---|---|
| Heading | "Roles check. Heading" | same | same |
| Checkbox, unchecked (`CheckboxListTile`) | "**not checked**. Email updates. Check box" | "Email updates. Check box" ⚠️ no state | same ⚠️ (`checked: false`) |
| Radio, not selected (`RadioListTile`) | "**not selected**. Small. Radio button" | "Small. Radio button" ⚠️ no state | same ⚠️ |
| Radio, selected | "selected. Medium. Radio button" | "checked. Medium. Radio button" | same |
| Switch, on (`SwitchListTile`) | "ON. Wi-Fi. Switch" | "checked. on. Wi-Fi. Switch" | "ON. Wi-Fi. Switch" (core `Switch`) |
| Toggle with fixed name, off | "Bold. Switch" ⚠️ no state | "off. Bold. Switch" (`Semantics(toggled:)`) | "off. Bold. Switch" (`togglebutton`) |
| Dropdown (`DropdownButtonFormField`) | "Drop down list. Red for Colour" | "collapsed. Colour Red. Button" | "collapsed. Colour, Red. Combo Box" |
| Link inside text (`TextSpan` + recognizer) | "Read the privacy policy." + link hint | 3 stops: "Read the" / "privacy policy. **Button**" / "Period" | "Read the privacy policy." + link hint, then "privacy policy. Link" |
| Custom link (`Semantics(link: true)`) | "Terms of use. Link" | "Terms of use. **Button**" ⚠️ | "Terms of use. Link" |
| Button marked selected (`Semantics(selected:)` around `ElevatedButton`) | "selected. Standard shipping. Button" | "Standard shipping. Button" ⚠️ no state | "selected. Standard shipping. Button" |
| Custom radio, selected (`checked` + `inMutuallyExclusiveGroup`) | "Selected. Express shipping. Radio button" | "checked. Express shipping. Radio button" | "selected. Express shipping. Radio button" (`selected: true`) |
| Custom radio, not selected | "Pickup. Radio button" ⚠️ | "Pickup. Radio button" ⚠️ same gap | same ⚠️ |
| Tabs (`TabBar`) | n/a | "selected. Home Tab 1 of 2" | "selected. Home. Tab" (no position) |
| Slider (`Semantics(label:)` around `Slider`) | n/a | "Brightness" then "60%. Slider" (2 stops) | "60. Brightness. Slider" ⚠️ "60", not "60%" |
| Password button (`IconButton(isSelected: true)`) | n/a | "selected. Show password. Button" | "checked. on. Show password. Switch" (`togglebutton`) |

## VoiceOver

Same day, iPhone 17 Simulator, iOS 27.2, Xcode 27.3. Raw: [`flutter-voiceover.json`](../../results/roles/2026-12-17/flutter-voiceover.json). Native: [ios.md](ios.md).

```bash
checks/roles/flutter-app/build.sh ios-sim
APP=checks/roles/build/flutter-app/build/ios/iphonesimulator/Runner.app checks/roles/ios-walk.sh "iPhone 17" results/roles/<date>/flutter-voiceover.json
```

| Item | Native iOS | Flutter |
|---|---|---|
| Heading | "Controls Heading" | "Rolesflutter Roles check" ⚠️ no "Heading" (first focus) |
| Checkbox, unchecked (`CheckboxListTile`) | custom: "Email updates Switch button" ⚠️ no state | "Email updates Switch button **off**" |
| Radio (`RadioListTile`) | custom: "selected … Button" / "… Button" ⚠️ | "selected Medium Button" / "Small Button **Not selected**" |
| Switch, on | "Wi-Fi Switch button on" | same |
| Toggle with fixed name, off (`Semantics(toggled:)`) | n/a | "Bold **dimmed** Switch button off" ⚠️ read as disabled |
| Link inside text | "Read the privacy policy Link" | 3 stops: "Read the" / "privacy policy Link" / "." |
| Custom link (`Semantics(link: true)`) | "Terms of use Link" | same |
| Button marked selected | "selected Standard shipping Button" | "Standard shipping Button" ⚠️ no state |
| Custom radio, selected (`checked` + `inMutuallyExclusiveGroup`) | n/a | "Express shipping Button" ⚠️ no state |
| Tabs (`TabBar`) | segmented: "selected Medium Button 2 of 3" | "selected Home Tab 1 of 2" |
| Slider | "Brightness 60% adjustable" | "Brightness" then "60% adjustable" (2 stops) |
| Password button, on | "selected Show password Switch button" | "selected Show password Button" |

## What stands out

- **Same Flutter code, different results per platform.** `Semantics(link: true)` is "Link" on iOS but "Button" on Android. Flutter's radio says "Not selected" on iOS but no off state on Android.
- **Flutter's own widgets are often better than hand-made native ones on iOS:** its checkbox and radio say their off state.
- **Flutter's custom radio (`checked` + `inMutuallyExclusiveGroup`) loses its state on iOS,** and a custom toggle built with `Semantics(toggled:)` is read as "dimmed" (probably because `enabled: true` wasn't set; not tested).
- A sentence with a link becomes 3 stops on both platforms.
- Some gaps may come from how the screen was built (`Semantics` wrapped around a widget), not from Flutter itself: the selected button and the two-stop slider.

- **React Native on Android is closest to native:** links say "Link", selected states are spoken, the switch matches. Like Flutter, it doesn't speak `checked: false` on a checkbox or radio.

**Scope:** one emulator, one Simulator, default verbosity. Flutter debug build, React Native release build. React Native on iOS: not yet measured.
