# Roles: six toolkits compared

The same screen built with Android Views, Jetpack Compose, UIKit, SwiftUI, Flutter and React Native, then read by TalkBack and VoiceOver. How to run it: [README](README.md).

Everything the screen readers said: **[TalkBack table](../../results/roles/2026-12-26/talkback.md)** · **[VoiceOver table](../../results/roles/2026-12-26/voiceover.md)**. Both are made from the raw walks by `summarize.py`.

## What stands out

**On Android (TalkBack 17.0, and 17.2 where it differs)**

- **On 17.0, the "off" state is exposed but not always spoken.** For an unchecked checkbox, only Views says “not checked. Email updates. Check box”. Compose, Flutter and React Native all say “Email updates. Check box”. For an unselected radio button, Views and Compose say it; Flutter and React Native say only “Small. Radio button”. On 17.2 all four say “not checked. Email updates. Check box”, and Flutter and React Native say “not checked. Small. Radio button”.
- **Why:** in the saved properties, the Views widgets carry a state description ("not checked"). The other toolkits set only the checked flag to false, and TalkBack 17.0 did not speak that on arrival for a checkbox or a radio button. TalkBack 17.2 does, with the same apps on the same emulator. Flutter tracks it as a regression: [flutter/flutter#191818](https://github.com/flutter/flutter/issues/191818).
- **A link on its own has no common form.** Android has no link role for a whole control; links are marked inside text. Flutter's `Semantics(link: true)` is read as “Terms of use. Button”, and with a `linkUrl` as “Terms of use”. Compose's link is read as “Terms of use”, with a usage hint that says it opens a link.
- **Toggle buttons:** a Views `ToggleButton` says “OFF. Bold. Switch”. Compose's `toggleable` with the Button role says “Bold. Button”. Flutter's `ToggleButtons` says “Bold. Check box”. React Native says “off. Bold. Switch”. On 17.2 Compose and Flutter add the state: “not checked. Bold. Button” and “not checked. Bold. Check box”.
- **Sliders:** Compose reads the value as “0.6. Slider. Out of list” and the name as a second stop. React Native reads “60. Brightness. Slider”, where the others say 60%.

**On iOS (VoiceOver, iOS 27.2)**

- **All four speak the "off" state** (“Email updates Switch button off”, “Email updates checkbox, unchecked”). UIKit and SwiftUI have no checkbox, so both use a toggle.
- **UIKit's own toggle button says nothing extra when off:** “Bold Button”. When on it says “selected Show password Button”.
- **React Native adds its own words** (“Small radio button, unchecked”) and leaves some out: its tabs are “selected Home” with no "Tab", its dropdown “Colour collapsed, Red” with no role.

**On both**

- **Flutter headings need `headingLevel`.** A line marked with the older `Semantics(header: true)` is read as plain text: “Header flag”. So is the title of Flutter's own `AppBar`: “App bar title”. A line marked `headingLevel: 1` is read as “Heading level one. Heading” by TalkBack and “Heading level one Heading” by VoiceOver. Flutter replaced the flag on purpose; its `AppBar` still uses it, tracked as [flutter/flutter#198123](https://github.com/flutter/flutter/issues/198123). The probe screen is [`heading_probe.dart`](flutter-app/lib/heading_probe.dart), walked as the `flutter-heading` app.
- **The same code sounds different on each platform.** Flutter's link is a "Button" on Android and “Terms of use Link” on iOS. Its unselected radio is “Small. Radio button” on Android and “Small Button Not selected” on iOS.

## The 16 rows, and how each app builds them

Same labels, same order, in a plain scrolling column: a heading, 14 controls and an end marker. The Views app has 12 of the controls. Each app uses the stock control where its toolkit has one. Where it has none, the cell says "custom" and names the properties set. A custom control here is one reasonable way to build it, not the only one.

| # | Control (label) | Android Views | Jetpack Compose | UIKit | SwiftUI | Flutter | React Native |
|---|---|---|---|---|---|---|---|
| 1 | Heading (Roles check) | `setAccessibilityHeading` | `semantics { heading() }` | `.header` trait | `.isHeader` trait | `Semantics(headingLevel:)` | role `header` |
| 2 | Button (Continue) | `Button` | `Button` | `UIButton` | `Button` | `ElevatedButton` | `Button` |
| 3 | Checkbox, unchecked (Email updates) | `CheckBox` | `toggleable(role = Checkbox)` row | custom: `.toggleButton` trait, value "0" or "1" | `Toggle` + checkbox style | `CheckboxListTile` | custom: role `checkbox`, `checked: false` |
| 4 | Radio group (Small, **Medium**, Large) | `RadioGroup` | `selectable(role = RadioButton)` rows | `UISegmentedControl` | segmented `Picker` | `RadioListTile` | custom: role `radio`, `checked` |
| 5 | Switch, on (Wi-Fi) | `Switch` | `toggleable(role = Switch)` row | `UISwitch` | `Toggle` | `SwitchListTile` | `Switch` |
| 6 | Toggle button, off (Bold) | `ToggleButton`, named by a content description | custom: `toggleable(role = Button)` | `UIButton`, `changesSelectionAsPrimaryAction` | `Toggle` + button style | `ToggleButtons` | custom: role `togglebutton` |
| 7 | Dropdown (Colour: Red) | `Spinner` + `labelFor` | `ExposedDropdownMenuBox` | pop-up `UIButton` | menu `Picker` | `DropdownButtonFormField` | custom: role `combobox` |
| 8 | Link inside text (privacy policy) | `URLSpan` | `LinkAnnotation.Url` | `.link` attribute in `UITextView` | Markdown link | `TextSpan` + recognizer | nested `Text`, role `link` |
| 9 | Link on its own (Terms of use) | custom: role description "Link" | `LinkAnnotation.Url` | custom: `.link` trait | `Link` | custom: `Semantics(link:)` | custom: role `link` |
| 10 | Button marked selected (Standard shipping) | `setSelected(true)` | `semantics { selected }` | `isSelected` | `.isSelected` trait | `Semantics(selected:)` | `selected: true` |
| 11 | Custom radio, selected (Express shipping) | role + state description | role `RadioButton`, `selected = true` | `.button` + `.selected` | `.isButton` + `.isSelected` | `checked: true` + exclusive group; on iOS also `selected`, as Flutter's own radio | role `radio`, `selected: true` |
| 12 | Custom radio, not selected (Pickup) | class name `RadioButton`, not checked | role `RadioButton`, `selected = false` | `.button` | `.isButton` | `checked: false` + exclusive group; on iOS also the "Not selected" hint | role `radio`, `selected: false` |
| 13 | Tabs (**Home**, Search) | not built | `PrimaryTabRow` | `UITabBar` | `TabView` | `TabBar` | custom: role `tab` |
| 14 | Slider at 60% (Brightness) | `SeekBar` | `Slider` + content description | `UISlider` | `Slider` | `Slider` in `MergeSemantics` | custom: role `adjustable`, value 60, visible text hidden from the screen reader |
| 15 | Password toggle, on (Show password) | not built | `IconToggleButton` | toggle `UIButton` | `Toggle` + button style | `IconButton(isSelected:)` | custom: role `togglebutton` |
| 16 | End marker (End of list) | text | text | text | text | text | text |

Extra rows: Views also has the toggle button in its on state (Italic). UIKit also has a switch that is off (Bluetooth) and two more custom checkboxes (Text updates, Newsletter).

The Views app uses only the widgets that come with Android. Tabs and a password toggle exist in Google's Material library, which this app doesn't use. Stable Material 3 for Compose (1.4) has no text toggle button, so row 6 there is custom.

## What changed between the two runs

The apps were run on 2026-12-18 and again on 2026-12-26. Five controls were rebuilt in between, to follow each toolkit's own way more closely. Every other line was spoken the same in both runs.

| Control | 2026-12-18 | 2026-12-26 |
|---|---|---|
| UIKit checkbox | toggle trait, no value: no state spoken | toggle trait with a value: “Email updates Switch button off” |
| Flutter custom radios | `checked` only: iOS didn't say "selected" | follow Flutter's own radio: “selected Express shipping Button” |
| Flutter toggle button | custom `Semantics(toggled:)` | stock `ToggleButtons`: “Bold. Check box” on Android |
| Views toggle button | same text on and off: no state spoken | default ON and OFF text: “OFF. Bold. Switch” |
| React Native slider | visible text was a second stop | one stop |

## Limits

- One emulator, one Simulator, two walks per app eight days apart, default screen-reader settings.
- React Native's custom radio button exposes `selected`, not `checked`. When it isn't selected, both TalkBack versions say only “Pickup. Radio button”.
- Versions: TalkBack 17.0 and 17.2, Android 17, iOS 27.2, Xcode 27.3, Compose BOM 2026.09.00, Flutter 3.50.3, React Native 0.89.1. Each result file records its own. Compose BOM 2026.12.00 needs a newer compile SDK than this app uses, so it wasn't tried.
- Builds: Flutter and Compose debug, React Native release, SwiftUI `swiftc -O`.
- An earlier run (2026-12-17) used a first version of these apps and is kept in [`results/roles/2026-12-17/`](../../results/roles/2026-12-17/).
