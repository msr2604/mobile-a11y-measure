# Fifteen sample controls: what was said in this run

Android: sdk_gphone64_arm64 (emulator), Android 17 (CE2A.260420.051.A2), TalkBack 17.2.0.1032531236.

| Case | Control | Built as | TalkBack, on arriving | TalkBack, when used | TalkBack, coming back |
|---|---|---|---|---|---|
| 1 | Icon button named "Delete" | correct | “Delete. Button” | – | – |
| 2 | Icon button with no name | planted fault | “Button” | – | – |
| 3 | Icon button with no name, only a usage hint | planted fault | “Button” | – | – |
| 4 | Mute button whose picture changes but whose name doesn't | planted fault | “Mute. Button” | nothing | “Mute. Button” |
| 5 | Tappable text with no role | planted fault | “Sign out” | – | – |
| 6 | Tappable text with "button" typed into its name | planted fault | “Sign out, button” | – | – |
| 7 | The platform's own checkbox or switch | correct | “not checked. Email updates. Check box” | “checked” / “checked” | “checked. Email updates. Check box” |
| 8 | Custom checkbox that only draws its tick | planted fault | “Email updates. Check box” | nothing | “Email updates. Check box” |
| 9 | Custom checkbox with its state typed into its name | planted fault | “Email updates, not checked. Check box” | “Email updates, checked” | “Email updates, checked. Check box” |
| 10 | Custom checkbox whose exposed state never changes | planted fault | “not checked. Email updates. Check box” | nothing | “not checked. Email updates. Check box” |
| 11 | Custom checkbox that sets the checked flag and reports changes | correct | “not checked. Email updates. Check box” | “checked” | “checked. Email updates. Check box” |
| 12 | The same checkbox, but with no "checked changed" event | open case | “not checked. Email updates. Check box” | nothing | “checked. Email updates. Check box” |
| 13 | The platform's own slider | correct | “60%. Brightness. Slider” | “65%” | – |
| 14 | Custom slider that exposes no value | planted fault | “Brightness. Slider” | nothing | – |
| 15 | Custom slider that ignores the screen reader's adjust action | planted fault | “60. Brightness. Slider” | nothing | – |

"When used" is the press or tick for cases 4 and 7 to 12, and one step up for the sliders, cases 13 to 15. On iOS those controls were tapped with VoiceOver off and then read; the sliders' step was checked in the exposed properties, not in speech. Usage hints are left out.
