# Roles: native vs Flutter vs React Native vs Compose and SwiftUI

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
| Button marked selected (`Semantics(selected:)` around `ElevatedButton`) | "selected. Standard shipping. Button" | "Standard shipping. Button" ⚠️ no state (fixed by `MergeSemantics`, below) | "selected. Standard shipping. Button" |
| Custom radio, selected (`checked` + `inMutuallyExclusiveGroup`) | "Selected. Express shipping. Radio button" | "checked. Express shipping. Radio button" | "selected. Express shipping. Radio button" (`selected: true`) |
| Custom radio, not selected | "Pickup. Radio button" ⚠️ | "Pickup. Radio button" ⚠️ same gap | same ⚠️ |
| Tabs (`TabBar`) | n/a | "selected. Home Tab 1 of 2" | "selected. Home. Tab" (no position) |
| Slider (`Semantics(label:)` around `Slider`) | n/a | "Brightness" then "60%. Slider" (2 stops; fixed by `MergeSemantics`) | "60. Brightness. Slider" ⚠️ "60", not "60%" |
| Password button (`IconButton(isSelected: true)`) | n/a | "selected. Show password. Button" | "checked. on. Show password. Switch" (`togglebutton`) |

## VoiceOver

Same day, iPhone 17 Simulator, iOS 27.2, Xcode 27.3. Raw: [`flutter-voiceover.json`](../../results/roles/2026-12-17/flutter-voiceover.json), [`rn-voiceover.json`](../../results/roles/2026-12-17/rn-voiceover.json). Native: [ios.md](ios.md).

```bash
checks/roles/flutter-app/build.sh ios-sim
APP=checks/roles/build/flutter-app/build/ios/iphonesimulator/Runner.app checks/roles/ios-walk.sh "iPhone 17" results/roles/<date>/flutter-voiceover.json
# React Native: checks/roles/rn-app/build.sh ios-sim, then the same with APP=checks/roles/build/rn-app/build/ios/Build/Products/Release-iphonesimulator/RolesRN.app
```

| Item | Native iOS | Flutter | React Native |
|---|---|---|---|
| Heading | "Controls Heading" | "Rolesflutter Roles check" ⚠️ no "Heading" (first focus) | "RolesRN Roles check Heading" |
| Checkbox, unchecked | custom: "Email updates Switch button" ⚠️ no state | "Email updates Switch button **off**" | "Email updates **checkbox, unchecked**" |
| Radio | custom: "selected … Button" / "… Button" ⚠️ | "selected Medium Button" / "Small Button **Not selected**" | "Medium radio button, checked" / "Small radio button, unchecked" |
| Switch, on | "Wi-Fi Switch button on" | same | same |
| Toggle with fixed name, off | n/a | "Bold **dimmed** Switch button off" ⚠️ (fixed by `enabled: true`, below) | "Bold unchecked Button" |
| Dropdown | n/a | "Colour Red Button" | "Colour collapsed, Red" ⚠️ no role |
| Link inside text | "Read the privacy policy Link" | 3 stops: "Read the" / "privacy policy Link" / "." | "Read the privacy policy. One link found…", then "privacy policy Link" |
| Custom link | "Terms of use Link" | same | same |
| Button marked selected | "selected Standard shipping Button" | "Standard shipping Button" ⚠️ no state (fixed below) | same as native |
| Custom radio, selected | n/a | "Express shipping Button" ⚠️ no state | "selected Express shipping radio button" |
| Tabs | segmented: "selected Medium Button 2 of 3" | "selected Home Tab 1 of 2" | "selected Home" ⚠️ no "Tab" |
| Slider | "Brightness 60% adjustable" | "Brightness" then "60% adjustable" (2 stops) | same as native |
| Password button, on | "selected Show password Switch button" | "selected Show password Button" | "Show password checked Button" |

React Native's "checkbox" and "radio button" on iOS are words it adds itself: iOS has no checkbox or radio trait.

## Flutter, fixed variant

Some Flutter gaps could have come from how the screen was built. `FIXED=true checks/roles/flutter-app/build.sh apk|ios-sim` adds `enabled: true` to the custom toggle, `MergeSemantics` around the wrapped button and slider, and a `linkUrl` on the custom link. Raw: [`flutter-fixed-talkback.json`](../../results/roles/2026-12-17/flutter-fixed-talkback.json), [`flutter-fixed-voiceover.json`](../../results/roles/2026-12-17/flutter-fixed-voiceover.json).

| Item | First build | Fixed build |
|---|---|---|
| Toggle, iOS | "Bold **dimmed** Switch button off" | "Bold Switch button off" ✓ |
| Button marked selected, both | no state | "selected Standard shipping Button" ✓ |
| Slider, both | 2 stops | 1 stop: "60%, Brightness. Slider" / "Brightness 60% adjustable" ✓ |
| Custom link + `linkUrl`, Android | "Terms of use. Button" | "Terms of use." ⚠️ no role at all |
| Custom link + `linkUrl`, iOS | "Terms of use Link" | same |

So those three were my mistakes. The others stay.

## Jetpack Compose and SwiftUI

The native apps above use the older toolkits (Android Views, UIKit). The same screen built the usual Compose and SwiftUI way: Compose BOM 2026.09.00 (Material 3), SwiftUI on iOS 27.2. Apps: [`compose-app/`](compose-app/), [`swiftui-app/`](swiftui-app/). Raw: [`compose-talkback.json`](../../results/roles/2026-12-17/compose-talkback.json), [`swiftui-voiceover.json`](../../results/roles/2026-12-17/swiftui-voiceover.json).

```bash
checks/roles/compose-app/build.sh   # then adb install and PKG=measure.roles.compose, as above
APP=$(checks/roles/swiftui-app/build.sh) checks/roles/ios-walk.sh "iPhone 17" results/roles/<date>/swiftui-voiceover.json
```

| Item | Compose + TalkBack | SwiftUI + VoiceOver |
|---|---|---|
| Heading | "Roles check. Heading" | "Roles check Heading" |
| Checkbox, unchecked (`toggleable(role = Checkbox)` / `Toggle` + checkbox style) | "Email updates. Check box" ⚠️ no state | "Email updates Switch button off" |
| Radio, not selected (`selectable(role = RadioButton)` / segmented `Picker`) | "**Not selected**. Small. Radio button. 1 of 3" | "Small Button 1 of 3" |
| Radio, selected | "Selected. Medium. Radio button. 2 of 3" | "selected Medium Button 2 of 3" |
| Switch, on | "On. Wi-Fi. Switch" | "Wi-Fi Switch button on" |
| Toggle button, off (`toggleable(role = Button)` / `.toggleStyle(.button)`) | "Bold. Button" ⚠️ no state | "Bold Switch button off" |
| Dropdown (`ExposedDropdownMenuBox` / menu `Picker`) | "Red. Edit box. Colour. Drop down list" | "Colour, Red Button Pop up button" |
| Link inside text (`LinkAnnotation.Url` / Markdown) | "Read the privacy policy." + link hint | "Read the privacy policy Link" |
| Link on its own (`LinkAnnotation.Url` / `Link`) | "Terms of use" + link hint, no role word | "Terms of use Link" |
| Button marked selected | "Selected. Standard shipping. Button" | "selected Standard shipping Button" |
| Custom radio, selected / no state | "Selected. Express shipping. Radio button" / "Pickup. Radio button" ⚠️ | "selected Express shipping Button" / "Pickup Button" |
| Tabs (`PrimaryTabRow` / `TabView`) | "selected. Home. Tab. 1 of 2" | "Tab Bar selected Home Tab 1 of 2" |
| Slider (`semantics { contentDescription }`) | "0.6. Slider" then "Brightness" ⚠️ 2 stops, "0.6" not "60%" | "Brightness 60% adjustable" |
| Password toggle, on (`IconToggleButton` / button `Toggle`) | "checked. Show password. Check box" | "Show password Switch button on" |

**SwiftUI matches UIKit, or does better.** **Compose has the same Android off-state gap as Flutter and React Native:** an unchecked checkbox says no state, while an unselected radio does ("Not selected"). The slider name stays a separate stop even with `semantics(mergeDescendants = true)`.

## What stands out

- **Neither framework gives "the same" result as native, and the same code differs by platform.** Flutter's link is "Link" on iOS but "Button" on Android (Flutter's Android code treats a link without a URL as a button; with a URL, TalkBack says no role). Flutter's radio says "Not selected" on iOS but no off state on Android.
- **The "off" state on Android:** Flutter, React Native and Compose don't speak an unchecked checkbox; Flutter and React Native also skip the unselected radio. Native widgets add a state description ("Not checked"); the frameworks, and the hand-made native radio, set only the checked flag, and TalkBack stays silent. Flutter tracks this as [flutter/flutter#191818](https://github.com/flutter/flutter/issues/191818).
- **On iOS, both frameworks speak the off state,** which is better than hand-made native controls. React Native adds its own "checkbox" and "radio button" words.
- **React Native is closest to native overall.** Gaps: tabs without "Tab" and a dropdown without a role on iOS; the slider says "60" instead of "60%" on Android.
- **Flutter's custom radio (`checked` + `inMutuallyExclusiveGroup`) loses its state on iOS,** even in the fixed build.

**Scope:** one emulator, one Simulator, default verbosity. Flutter and Compose debug builds, React Native release build, SwiftUI built with `swiftc -O`.
