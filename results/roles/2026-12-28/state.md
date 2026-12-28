# Ticking a checkbox: what each app exposes and what is said

**Android** (TalkBack 17.2.0.1032531236, Android 17 (CE2A.260420.051.A2), sdk_gphone64_arm64 (emulator)). The checkbox starts unticked and is double-tapped twice.

| App | Exposed before | Said on arrival | Said when ticked | Said when unticked |
|---|---|---|---|---|
| Android Views | checked = false, state "not checked" | “not checked. Email updates. Check box” | “checked” | “not checked” |
| Jetpack Compose | checked = false | “not checked. Email updates. Check box” | “checked” | “not checked” |
| Flutter | checked = false | “not checked. Email updates. Check box” | “checked” | “not checked” |
| React Native | checked = false | “not checked. Email updates. Check box” | nothing | nothing |
