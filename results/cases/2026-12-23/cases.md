# Fifteen sample controls, checked three ways

Android: emulator, Android 17, TalkBack 17.0.0.889642762. iOS: iPhone 17 (Simulator), iOS 27.2.

| Case | Control | Expected | TalkBack says | VoiceOver says | By listening (Android / iOS) | Google's checks | Apple's audit |
|---|---|---|---|---|---|---|---|
| 1 | Icon button named "Delete" | pass | “Delete. Button” | “Delete Button” | pass / pass | no result | no result |
| 2 | Icon button with no name | fail | “Button” | “Button” | caught / caught | error | error |
| 3 | Icon button with no name, only a usage hint | fail | “Button” | “Deletes the message Button” | caught / missed | error | error |
| 4 | Mute button whose picture changes but whose name doesn't | fail | “Mute. Button” | “Mute Button” | after use / after use | no result | no result |
| 5 | Tappable text with no role | fail | “Sign out” | “Sign out” | caught / caught | no result | no result |
| 6 | Tappable text with "button" typed into its name | fail | “Sign out, button” | “Sign out, button” | missed / missed | warning | no result |
| 7 | The platform's own checkbox or switch | pass | “not checked. Email updates. Check box” | “Email updates Switch button off” | pass / pass | no result | no result |
| 8 | Custom checkbox that only draws its tick | fail | “Email updates. Check box” | “Email updates Switch button” | after use / caught | no result | no result |
| 9 | Custom checkbox with its state typed into its name | fail | “Email updates, not checked. Check box” | “Email updates, not checked Switch button” | missed / missed | warning | no result |
| 10 | Custom checkbox whose exposed state never changes | fail | “Email updates. Check box” | “Email updates Switch button off” | after use / after use | no result | no result |
| 11 | Custom checkbox that exposes its state and reports changes | pass | “Email updates. Check box” | “Email updates Switch button off” | pass / pass | no result | no result |
| 12 | Custom checkbox with the right state, but no "checked changed" event | ruling | “Email updates. Check box” | “Email updates Switch button off” | ruling / not tested | no result | no result |
| 13 | The platform's own slider | pass | “60%. Brightness. Slider” | “Brightness 60% adjustable” | pass / pass | no result | no result |
| 14 | Custom slider that exposes no value | fail | “Brightness. Slider” | “Brightness adjustable” | caught / caught | no result | no result |
| 15 | Custom slider that ignores the screen reader's adjust action | fail | “60. Brightness. Slider” | “Brightness 60% adjustable” | after use / not tested | no result | no result |

## When the control is used

On Android the control was double-tapped with TalkBack on. On iOS it was tapped with VoiceOver off, then read, so speech at the moment of change wasn't tested there.

| Case | TalkBack, at the change | TalkBack, coming back | VoiceOver, read afterwards |
|---|---|---|---|
| 4 | nothing | “Mute. Button” | “Mute Button” |
| 7 | “checked” | “checked. Email updates. Check box” | “Email updates Switch button on” |
| 8 | nothing | “Email updates. Check box” | “Email updates Switch button” |
| 9 | “Email updates, checked” | “Email updates, checked. Check box” | “Email updates, checked Switch button” |
| 10 | nothing | “Email updates. Check box” | “Email updates Switch button off” |
| 11 | “checked” | “checked. Email updates. Check box” | “Email updates Switch button on” |
| 12 | nothing | “checked. Email updates. Check box” | “Email updates Switch button on” |

For the sliders, TalkBack's own adjust gesture (swipe up) was used. On iOS the same action was called in code, so there is no speech to report.

| Case | TalkBack, after the adjust gesture | Exposed value changed on Android | Exposed value changed on iOS |
|---|---|---|---|
| 13 | “65%” | yes | yes |
| 14 | nothing | no | no |
| 15 | nothing | no | no |

## Totals for the 10 planted faults

| Method | Android | iOS |
|---|---|---|
| Listening: heard on arrival | 4 | 4 |
| Listening: heard only after using the control | 4 | 2 |
| Listening: not heard | 2 | 3 |
| Listening: not tested | 0 | 1 |
| Automated: error | 2 | 2 |
| Automated: warning only | 2 | 0 |
| Automated: no result | 6 | 8 |

"By listening" is my judgement of what a careful tester could tell from the speech, usage hints aside. The speech is next to it so you can judge for yourself. The automated checks ran once, before any control was used.
