# Fifteen sample controls: what was said in this run

Android: Pixel 10 Pro XL (phone), Android 17 (CP4A.261205.008.B3), TalkBack 17.2.0.1032531236. The walk: focus moved and controls activated through the accessibility API, not by gestures.

iOS: iPhone 16e (iPhone), iOS 27.2.1.

| Case | Control | Built as | TalkBack, on arriving | TalkBack, when used | TalkBack, coming back | VoiceOver, on arriving | VoiceOver, read after use |
|---|---|---|---|---|---|---|---|
| 1 | Icon button named "Delete" | correct | “Delete. Button” | – | – | “Delete Button” | – |
| 2 | Icon button with no name | planted fault | “Button” | – | – | “Button” | – |
| 3 | Icon button with no name, only a usage hint | planted fault | “Button” | – | – | “Deletes the message Button” | – |
| 4 | Mute button whose picture changes but whose name doesn't | planted fault | “Mute. Button” | nothing | “Mute. Button” | “Mute Button” | “Mute Button” |
| 5 | Tappable text with no role | planted fault | “Sign out” | – | – | “Sign out” | – |
| 6 | Tappable text with "button" typed into its name | planted fault | “Sign out, button” | – | – | “Sign out, button” | – |
| 7 | The platform's own checkbox or switch | correct | “not checked. Email updates. Check box” | “checked” / “checked” | “checked. Email updates. Check box” | “Email updates Switch button off” | “Email updates Switch button on” |
| 8 | Custom checkbox that only draws its tick | planted fault | “Email updates. Check box” | nothing | “Email updates. Check box” | “Email updates Switch button” | “Email updates Switch button” |
| 9 | Custom checkbox with its state typed into its name | planted fault | “Email updates, not checked. Check box” | “Email updates, checked” | “Email updates, checked. Check box” | “Email updates, not checked Switch button” | “Email updates, checked Switch button” |
| 10 | Custom checkbox whose exposed state never changes | planted fault | “not checked. Email updates. Check box” | nothing | “not checked. Email updates. Check box” | “Email updates Switch button off” | “Email updates Switch button off” |
| 11 | Custom checkbox that sets the checked flag and reports changes | correct | “not checked. Email updates. Check box” | “checked” | “checked. Email updates. Check box” | “Email updates Switch button off” | “Email updates Switch button on” |
| 12 | The same checkbox, but with no "checked changed" event | open case | “not checked. Email updates. Check box” | nothing | “checked. Email updates. Check box” | “Email updates Switch button off” | “Email updates Switch button on” |
| 13 | The platform's own slider | correct | “60%. Brightness. Slider” | “65%” | – | “Brightness 60% adjustable” | – |
| 14 | Custom slider that exposes no value | planted fault | “Brightness. Slider” | nothing | – | “Brightness adjustable” | – |
| 15 | Custom slider that ignores the screen reader's adjust action | planted fault | “60. Brightness. Slider” | “Case 1” | – | “Brightness 60% adjustable” | – |

"When used" is the press or tick for cases 4 and 7 to 12, and one step up for the sliders, cases 13 to 15. On iOS those controls were tapped with VoiceOver off and then read; the sliders' step was checked in the exposed properties, not in speech. Usage hints are left out.
