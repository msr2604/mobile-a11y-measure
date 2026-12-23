# Ticking a checkbox: what each app exposes and what is said

"Email updates" checkbox, starting unchecked, ticked and unticked. Android: emulator, Android 17, TalkBack 17.0. iOS: iPhone 17 Simulator, iOS 27.2.

| App | Unchecked: exposed | Unchecked: said on arrival | Said when ticked | Said when unticked |
|---|---|---|---|---|
| Android Views | checked = false, state "not checked" | "not checked. Email updates. Check box" | "checked" | "not checked" |
| Jetpack Compose | checked = false | "Email updates. Check box" | "checked" | "not checked" |
| Flutter (Android) | checked = false | "Email updates. Check box" | "checked" | "not checked" |
| React Native (Android) | checked = false | "Email updates. Check box" | nothing (4 changes in 2 walks) | nothing |

All four expose the right value after each change. For React Native's custom checkbox the event log shows only a click event. That log was recorded without screen-reader focus on the checkbox, and React Native sends an extra event only when the checkbox has that focus, so the log can't show whether it was sent.

| App | Unchecked: exposed | Ticked: exposed | VoiceOver, unchecked | VoiceOver, ticked |
|---|---|---|---|---|
| UIKit, custom (toggle trait, no value) | no state | no state | "Email updates Switch button" | the same |
| SwiftUI | value 0 | value 1 | "Email updates Switch button off" | "… on" |
| Flutter (iOS) | value 0 | value 1 | "Email updates Switch button off" | "… on" |
| React Native (iOS) | "checkbox, unchecked" | "checkbox, checked" | "Email updates checkbox, unchecked" | "… checked" |

The UIKit checkbox does tick on screen ([screenshot](uikit-ticked.png)). On iOS the tap was made with VoiceOver off, then read with VoiceOver on, so speech at the moment of change wasn't tested there.

Also exposed on Android: Compose's slider has its name on a separate element in the same place, and Flutter's link without an address has the class `Button`.

The `*-events.txt` files list the events one adb client received after a tick and an untick. Compose's list is incomplete (no click or state event), so what it announces rests on TalkBack's speech.
