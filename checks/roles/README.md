# Roles check (Android TalkBack, iOS VoiceOver)

What TalkBack and VoiceOver say for real controls and for common custom workarounds, one item per swipe.

- `android-app/`: one screen of widgets in a fixed order (no Gradle; `build.sh` uses plain SDK tools).
- `android-walk.mjs`: turns TalkBack on, opens the app and swipes right through it, saving the speech. Uses the [talkover](https://github.com/msr2604/mweb-talkover) Android backend.
- `android-probe.mjs`: follow-ups (heading navigation, double-tap). The double-tap probes captured no speech in this run, so state changes were checked by hand: toggle with `adb shell input tap`, confirm with uiautomator, then walk again with `KEEP_STATE=1` (saved as `android-talkback-toggle-on.json`).

```bash
checks/roles/build.sh
adb install -r checks/roles/build/roles.apk
TALKOVER=~/Projects/mweb-talkover node checks/roles/android-walk.mjs results/roles/<date>/android-talkback.json
```

Needs a Google Play emulator image with TalkBack's log output level set to Verbose.

## Results (2026-12-10, Android 17 emulator, TalkBack 17.0)

| Item | How it's built | TalkBack says |
|---|---|---|
| Heading | `TextView` + `setAccessibilityHeading(true)` | "Roles check. Heading" |
| Button | `Button` | "Continue. Button" |
| Checkbox | `CheckBox` | "not checked. Email updates. Check box" |
| Radio buttons | `RadioGroup` of `RadioButton` | "selected. Medium. Radio button" / "not selected. Small. Radio button" |
| Switch | `Switch`, on | "ON. Wi-Fi. Switch" |
| Toggle button | `ToggleButton`, same text on and off | "Bold. Switch" (no state, on or off) |
| Dropdown | `Spinner` + `labelFor` | "Drop down list. Red for Colour" |
| Link in text | `URLSpan` in a `TextView` | "Read the privacy policy." + hint "Double-tap to open link" (no "Link" role word) |
| Custom link | clickable `TextView` + roleDescription "Link" | "Terms of use. Link" |
| Button marked selected | `Button` + `setSelected(true)` | "selected. Standard shipping. Button" |
| Custom radio (role + state description) | roleDescription "Radio button" + stateDescription "Selected" | "Selected. Express shipping. Radio button" |
| Custom radio (class name only) | node class `RadioButton`, checkable, not checked | "Pickup. Radio button" (no "not selected") |

Notes:
- `ToggleButton` shows its on/off text as its state. With the same text for both, the state is never spoken (checked in both states, confirmed with uiautomator).
- Faking the class name as `RadioButton` gives the role but not the unselected state. The real `RadioButton` says "not selected".
- The heading text "Roles check" is also the app name, so the first item can't be told apart from the window title by text alone.
- TalkBack verbosity settings were left at their defaults and not recorded.
- One emulator, one TalkBack version. Announcements can differ by device maker and TalkBack version.

## iOS VoiceOver results (2026-12-17, iOS 27.2 Simulator, iPhone 17, Xcode 27.3)

- `ios-app/`: one UIKit screen (`Roles/RolesApp.swift`) and a UI test (`RolesUITests/`) that turns VoiceOver on and moves forward item by item, using `XCUIDevice.shared.voiceOverService` (Xcode 27+).
- `ios-walk.sh`: builds, runs the test on a Simulator and saves the speech as JSON.

```bash
checks/roles/ios-walk.sh <simulator UDID> results/roles/<date>/ios-voiceover.json
```

| Item | How it's built | VoiceOver says |
|---|---|---|
| Heading | `UILabel` + `.header` | "Controls Heading" |
| Button | `UIButton` | "Continue Button" |
| Switch | `UISwitch`, on | "Wi-Fi Switch button on" |
| Custom checkbox, unchecked | `.toggleButton` trait | "Email updates Switch button" (no state) |
| Custom checkbox, checked | `.toggleButton` + `.selected` | "selected Text updates Switch button" |
| Custom checkbox (value) | `.button` + value "checked" | "Newsletter checked Button" |
| Custom radio, selected | `.button` + `.selected` | "selected Standard shipping Button" |
| Custom radio, not selected | `.button` | "Express shipping Button" (no state) |
| Segmented control | `UISegmentedControl`, middle selected | "selected Medium Button 2 of 3" |
| Tab in the name only | `.button`, name "Home, selected, tab" | "Home, selected, tab Button" |
| Link in text | `.link` attribute in a `UITextView` | "Read the privacy policy Link" + hint "Double tap to activate embedded link" |
| Custom link | `.link` trait | "Terms of use Link" |
| Slider | `UISlider` at 0.6 | "Brightness 60% adjustable" |
| Toggle with a fixed name, on | `.button` + `.toggleButton` + `.selected`, "Show password" | "selected Show password Switch button" |
| Text field | `UITextField`, placeholder "Email" | "Email Text field" |

Hints ("Double tap to toggle setting.", "Swipe up or down with one finger to adjust the value.") come in the same utterance and are left out of the table; the raw file has them.

Notes:
- The `.toggleButton` trait is spoken as "Switch button". When it is off, no state is spoken; when on, it says "selected", not "on" or "checked". The real `UISwitch` says "on".
- The segmented control gives position ("2 of 3") and "selected", but the role is "Button", not "Tab".
- Unlike TalkBack, VoiceOver says "Link" for a link inside text.
- Apple's automation can move and read, but not double-tap, so state changes were not tested. A real off `UISwitch` was not included.
- One Simulator, one iOS version. VoiceOver on a real iPhone may differ.
