# Ticking a checkbox: what each app exposes and what is said

**Android** (TalkBack 17.0.0.889642762, Android 17 (CE2A.260420.051.A2), sdk_gphone64_arm64 (emulator)). The checkbox starts unticked and is double-tapped twice.

| App | Exposed before | Said on arrival | Said when ticked | Said when unticked |
|---|---|---|---|---|
| Android Views | checked = false, state "not checked" | “not checked. Email updates. Check box” | “checked” | “not checked” |
| Jetpack Compose | checked = false | “Email updates. Check box” | “checked” | “not checked” |
| Flutter | checked = false | “Email updates. Check box” | “checked” | “not checked” |
| React Native | checked = false | “Email updates. Check box” | nothing | nothing |

**iOS** (VoiceOver, iOS 27.2, iPhone 17 (Simulator)). The checkbox is tapped with VoiceOver off, then read with VoiceOver on, so speech at the moment of change isn't tested.

| App | Exposed before | Exposed when ticked | Read when ticked | Read when unticked |
|---|---|---|---|---|
| UIKit | 0 | 1 | “Email updates Switch button on” | “Email updates Switch button off” |
| SwiftUI | 0 | 1 | “Email updates Switch button on” | “Email updates Switch button off” |
| Flutter | 0 | 1 | “Email updates Switch button on” | “Email updates Switch button off” |
| React Native | checkbox, unchecked | checkbox, checked | “Email updates checkbox, checked” | “Email updates checkbox, unchecked” |
