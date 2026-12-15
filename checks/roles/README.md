# Roles check (Android TalkBack)

What TalkBack says for framework widgets and for common custom workarounds, one item per swipe.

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
