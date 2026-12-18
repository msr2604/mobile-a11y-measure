# Roles: native vs Flutter (TalkBack)

2026-12-17, Android 17 emulator, TalkBack 17.0, Flutter 3.50.3. Same screen, labels and order as the native app ([android.md](android.md)). Raw: [`flutter-talkback.json`](../../results/roles/2026-12-17/flutter-talkback.json). App: [`flutter-app/`](flutter-app/).

```bash
checks/roles/flutter-app/build.sh apk
adb install -r checks/roles/build/flutter-app/build/app/outputs/flutter-apk/app-debug.apk
PKG=measure.roles.rolesflutter TALKOVER=~/Projects/mweb-talkover node checks/roles/android-walk.mjs results/roles/<date>/flutter-talkback.json 30
```

| Item | Native Android | Flutter |
|---|---|---|
| Heading | "Roles check. Heading" | same |
| Checkbox, unchecked (`CheckboxListTile`) | "**not checked**. Email updates. Check box" | "Email updates. Check box" ⚠️ no state |
| Radio, not selected (`RadioListTile`) | "**not selected**. Small. Radio button" | "Small. Radio button" ⚠️ no state |
| Radio, selected | "selected. Medium. Radio button" | "checked. Medium. Radio button" |
| Switch, on (`SwitchListTile`) | "ON. Wi-Fi. Switch" | "checked. on. Wi-Fi. Switch" |
| Toggle with fixed name, off | "Bold. Switch" ⚠️ no state | "off. Bold. Switch" (`Semantics(toggled:)`) |
| Dropdown (`DropdownButtonFormField`) | "Drop down list. Red for Colour" | "collapsed. Colour Red. Button" |
| Link inside text (`TextSpan` + recognizer) | "Read the privacy policy." + link hint | 3 stops: "Read the" / "privacy policy. **Button**" / "Period" |
| Custom link (`Semantics(link: true)`) | "Terms of use. Link" | "Terms of use. **Button**" ⚠️ |
| Button marked selected (`Semantics(selected:)` around `ElevatedButton`) | "selected. Standard shipping. Button" | "Standard shipping. Button" ⚠️ no state |
| Custom radio, selected (`checked` + `inMutuallyExclusiveGroup`) | "Selected. Express shipping. Radio button" | "checked. Express shipping. Radio button" |
| Custom radio, not selected | "Pickup. Radio button" ⚠️ | "Pickup. Radio button" ⚠️ same gap |
| Tabs (`TabBar`) | n/a | "selected. Home Tab 1 of 2" |
| Slider (`Semantics(label:)` around `Slider`) | n/a | "Brightness" then "60%. Slider" (2 stops) |
| Password button (`IconButton(isSelected: true)`) | n/a | "selected. Show password. Button" |

**What stands out**

- Flutter's own checkbox and radio widgets don't say the "off" state on Android. Native ones do.
- Flutter's link flag is read as "Button", for a standalone link and for a link inside text. The native app says "Link".
- Flutter splits a sentence with a link into separate stops, and reads the full stop as "Period".
- Some gaps here may come from how the screen was built (`Semantics` wrapped around a widget), not from Flutter itself: the selected button and the two-stop slider.

**Scope:** one emulator, one TalkBack version, default verbosity, Flutter debug build. iOS VoiceOver and React Native: not yet measured.
