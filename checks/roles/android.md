# Roles: Android TalkBack (full results)

2026-12-10, Android 17 emulator, TalkBack 17.0, default verbosity. Raw: [`results/roles/2026-12-10/`](../../results/roles/2026-12-10/).

```bash
checks/roles/build.sh && adb install -r checks/roles/build/roles.apk
TALKOVER=~/Projects/mweb-talkover node checks/roles/android-walk.mjs results/roles/<date>/android-talkback.json
```

Needs a Google Play emulator image, TalkBack log output level set to Verbose. `ANDROID_SERIAL` picks the emulator.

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

**Notes**

- `ToggleButton` shows its on/off text as its state. With the same text for both, the state is never spoken (checked in both states, confirmed with uiautomator).
- Faking the class name as `RadioButton` gives the role but not the unselected state. The real `RadioButton` says "not selected".
- The heading text "Roles check" is also the app name, so the first item can't be told apart from the window title by text alone.
- TalkBack verbosity settings were left at their defaults and not recorded.
- One emulator, one TalkBack version. Announcements can differ by device maker and TalkBack version.
- `android-probe.mjs` (heading navigation, double-tap) captured no speech for the double-taps, so state changes were checked by hand: `adb shell input tap`, confirmed with uiautomator, then `KEEP_STATE=1` walk (`android-talkback-toggle-on.json`).
