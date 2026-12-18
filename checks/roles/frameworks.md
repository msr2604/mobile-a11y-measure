# 🧩 Roles: six toolkits compared

The same 16 controls built with Android Views, Jetpack Compose, UIKit, SwiftUI, Flutter and React Native, then read by TalkBack and VoiceOver. How to run it: [README](README.md).

Everything the screen readers said: **[TalkBack table](../../results/roles/2026-12-18/talkback.md)** · **[VoiceOver table](../../results/roles/2026-12-18/voiceover.md)**. Both are made from the raw walks by `summarize.py`.

## What stands out

**On Android (TalkBack 17.0)**

- 🔇 **The "off" state goes missing.** For an unchecked checkbox, only Views says “not checked. Email updates. Check box”. Compose, Flutter and React Native all say “Email updates. Check box”. For an unselected radio button, Views and Compose say it; Flutter and React Native say only “Small. Radio button”.
- 🧐 **Why (from reading the toolkits' source code):** the Views widgets attach a state description ("not checked"). The other toolkits only set the checked flag to false, and this TalkBack version does not speak that. Flutter tracks it as a regression: [flutter/flutter#191818](https://github.com/flutter/flutter/issues/191818).
- 🔗 **Flutter's link is a button.** `Semantics(link: true)` is read as “Terms of use. Button”. With a `linkUrl` added it is read as “Terms of use”, with no role at all. Compose's own link also has no “Link” word; TalkBack gives a hint instead.
- 🔘 **Toggle buttons:** a Views `ToggleButton` with the same text on and off never says its state (“Bold. Switch”, “Italic. Switch”). Compose says “Bold. Button”. Flutter and React Native say “off. Bold. Switch”.
- 🎚️ **Sliders:** Compose reads the value as “0.6. Slider. Out of list” and the name as a second stop. React Native reads “60. Brightness. Slider”, then its visible text as a second stop.

**On iOS (VoiceOver, iOS 27.2)**

- ✅ **SwiftUI, Flutter and React Native speak the "off" state** (“Email updates Switch button off”, “Email updates checkbox, unchecked”). UIKit has no checkbox, and the usual custom one says only “Email updates Switch button”.
- 🔘 **UIKit's own toggle button says no state when off:** “Bold Button”. When on it says “selected Show password Button”.
- 📻 **Flutter's custom radio loses "selected":** “Express shipping Button”, where the other three say “selected Express shipping Button” or similar.
- 🏷️ **React Native adds its own words** (“Small radio button, unchecked”) and leaves some out: its tabs are “selected Home” with no "Tab", its dropdown “Colour collapsed, Red” with no role.

**On both**

- 🪧 **Flutter headings need `headingLevel`.** A line marked with the older `Semantics(header: true)` is read as plain text: “Header flag”. So is the title of Flutter's own `AppBar`: “App bar title”. A line marked `headingLevel: 1` is read as “Heading level one. Heading” by TalkBack and “Heading level one Heading” by VoiceOver. Flutter replaced the flag on purpose; its `AppBar` still uses it, tracked as [flutter/flutter#198123](https://github.com/flutter/flutter/issues/198123). The probe screen is [`heading_probe.dart`](flutter-app/lib/heading_probe.dart), walked as the `flutter-heading` app.
- 🔀 **The same code sounds different on each platform.** Flutter's link is a "Button" on Android and “Terms of use Link” on iOS. Its unselected radio is silent on Android and “Small Button Not selected” on iOS.

## The 16 controls, and how each app builds them

Same labels, same order, in a plain scrolling column. Each app uses the stock control where its toolkit has one, and the usual workaround where it doesn't.

| # | Control (label) | Android Views | Jetpack Compose | UIKit | SwiftUI | Flutter | React Native |
|---|---|---|---|---|---|---|---|
| 1 | Heading (Roles check) | `setAccessibilityHeading` | `semantics { heading() }` | `.header` trait | `.isHeader` trait | `Semantics(headingLevel:)` | role `header` |
| 2 | Button (Continue) | `Button` | `Button` | `UIButton` | `Button` | `ElevatedButton` | `Button` |
| 3 | Checkbox, unchecked (Email updates) | `CheckBox` | `toggleable(role = Checkbox)` row | custom: `.toggleButton` trait | `Toggle` + checkbox style | `CheckboxListTile` | custom: role `checkbox`, `checked: false` |
| 4 | Radio group (Small, **Medium**, Large) | `RadioGroup` | `selectable(role = RadioButton)` rows | `UISegmentedControl` | segmented `Picker` | `RadioListTile` | custom: role `radio`, `checked` |
| 5 | Switch, on (Wi-Fi) | `Switch` | `toggleable(role = Switch)` row | `UISwitch` | `Toggle` | `SwitchListTile` | `Switch` |
| 6 | Toggle button, off (Bold) | `ToggleButton`, same text on and off | `toggleable(role = Button)` | `UIButton`, `changesSelectionAsPrimaryAction` | `Toggle` + button style | custom: `Semantics(toggled:)` | custom: role `togglebutton` |
| 7 | Dropdown (Colour: Red) | `Spinner` + `labelFor` | `ExposedDropdownMenuBox` | pop-up `UIButton` | menu `Picker` | `DropdownButtonFormField` | custom: role `combobox` |
| 8 | Link inside text (privacy policy) | `URLSpan` | `LinkAnnotation.Url` | `.link` attribute in `UITextView` | Markdown link | `TextSpan` + recognizer | nested `Text`, role `link` |
| 9 | Link on its own (Terms of use) | custom: role description "Link" | `LinkAnnotation.Url` | custom: `.link` trait | `Link` | custom: `Semantics(link:)` | custom: role `link` |
| 10 | Button marked selected (Standard shipping) | `setSelected(true)` | `semantics { selected }` | `isSelected` | `.isSelected` trait | `Semantics(selected:)` | `selected: true` |
| 11 | Custom radio, selected (Express shipping) | role + state description | role `RadioButton`, `selected = true` | `.button` + `.selected` | `.isButton` + `.isSelected` | `checked: true` + exclusive group | role `radio`, `selected: true` |
| 12 | Custom radio, not selected (Pickup) | class name `RadioButton`, not checked | role `RadioButton`, `selected = false` | `.button` | `.isButton` | `checked: false` + exclusive group | role `radio`, `selected: false` |
| 13 | Tabs (**Home**, Search) | none | `PrimaryTabRow` | `UITabBar` | `TabView` | `TabBar` | custom: role `tab` |
| 14 | Slider at 60% (Brightness) | `SeekBar` | `Slider` + content description | `UISlider` | `Slider` | `Slider` in `MergeSemantics` | custom: role `adjustable`, value 60 |
| 15 | Password toggle, on (Show password) | none | `IconToggleButton` | toggle `UIButton` | `Toggle` + button style | `IconButton(isSelected:)` | custom: role `togglebutton` |
| 16 | End marker (End of list) | text | text | text | text | text | text |

Extra rows: Views also has the toggle button in its on state (Italic). UIKit also has a switch that is off (Bluetooth) and two more custom checkboxes (Text updates, Newsletter).

## Limits

- One emulator, one Simulator, one walk per app, default screen-reader settings.
- Versions: TalkBack 17.0, Android 17, iOS 27.2, Xcode 27.3, Compose BOM 2026.09.00, Flutter 3.50.3, React Native 0.89.1. Each result file records its own.
- Builds: Flutter and Compose debug, React Native release, SwiftUI `swiftc -O`.
- Where a toolkit has no stock control, the workaround used here is one common choice, not the only one. The table above names each.
- An earlier run (2026-12-17) used a first version of these apps and is kept in [`results/roles/2026-12-17/`](../../results/roles/2026-12-17/).
