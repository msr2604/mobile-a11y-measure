# Cases check: 15 sample controls, checked three ways

**Question:** if a control has one known fault, which way of testing finds it: listening to a screen reader, reading the properties the app exposes, or running an automated check?

**Answer, from 10 planted faults:** no single way finds them all. Automated checks reported 2 as errors. Speech alone missed 2 on Android and 3 on iOS. Reading the exposed properties before and after use showed all 10.

- Every case, what it exposes and what was said: [emulator and Simulator, TalkBack 17.0](../../results/cases/2026-12-26/cases.md) · [the same emulator, TalkBack 17.2](../../results/cases/2026-12-28-emulator/speech.md) · [real Pixel and iPhone, TalkBack 17.2](../../results/cases/2026-12-28/speech.md)
- What this means for test steps: [Testing name, role, state and value in mobile apps](../../docs/name-role-state-tests.md)

## Three cases to open first

- **Case 15, a slider that ignores the adjust action.** It exposes its value, 60. TalkBack's swipe up on the emulator (17.0 and 17.2), the same action sent through the accessibility API on a Pixel, and the increment action on iOS all leave it at 60. Case 13, the platform's own slider, goes up. Raw: [Android](../../results/cases/2026-12-28/android-sliders.jsonl) · [iOS](../../results/cases/2026-12-28/iphone-exposed.jsonl#L28-L30)
- **Case 12, a checkbox with the right state and no change event (Android).** Its checked flag is false before the tick and true after. It sends only a click event, and TalkBack 17.0 and 17.2 say nothing at the tick. Case 11 is the same checkbox plus the "checked changed" event, and TalkBack says “checked”. Raw: [events](../../results/cases/2026-12-28/android-click-events.txt) · properties [before](../../results/cases/2026-12-28/android-nodes-before.jsonl#L29) and [after](../../results/cases/2026-12-28/android-nodes-after.jsonl#L29)
- **Case 11, a correct custom checkbox.** The exposed properties are the same on the emulator and the phone, but the words differ: VoiceOver “Email updates Switch button off”, TalkBack 17.0 “Email updates. Check box”, TalkBack 17.2 “not checked. Email updates. Check box”. Raw: TalkBack [17.0](../../results/cases/2026-12-26/android-talkback.json#L121) and [17.2](../../results/cases/2026-12-28/android-talkback-focus.json#L120) · properties on [Android](../../results/cases/2026-12-28/android-nodes-before.jsonl#L27) and [iOS](../../results/cases/2026-12-28/iphone-exposed.jsonl#L11)

A related recording from the [roles check](../roles/README.md): VoiceOver read the single-choice Calendar list in Apple's Settings app as “selected Gregorian”, “Japanese”, “Buddhist”, with no role word (iOS 27.2 Simulator, [raw file](../../results/roles/2026-12-26/apple-settings-single-choice-voiceover.json#L28-L46)).

## The 15 samples

Each sample is called a case and keeps its number in every file. The Android and iOS apps show the same 15 in the same order. [`cases.json`](cases.json) says why each was built that way.

| Case | Tests | Control | Built as |
|---|---|---|---|
| 1 | Name | Icon button named "Delete" | correct |
| 2 | Name | Icon button with no name | planted fault |
| 3 | Name | Icon button with no name, only a usage hint | planted fault |
| 4 | Name | Mute button whose picture changes but whose name doesn't | planted fault |
| 5 | Role | Tappable text with no role | planted fault |
| 6 | Role | Tappable text with "button" typed into its name | planted fault |
| 7 | State | The platform's own checkbox (Android) or switch (iOS) | correct |
| 8 | State | Custom checkbox that only draws its tick | planted fault |
| 9 | State | Custom checkbox with its state typed into its name | planted fault |
| 10 | State | Custom checkbox whose exposed state never changes | planted fault |
| 11 | State | Custom checkbox that sets the checked flag and reports changes | correct |
| 12 | State | The same checkbox with no "checked changed" event. On iOS it is the same control as 11 | open case |
| 13 | Value | The platform's own slider | correct |
| 14 | Value | Custom slider that exposes no value | planted fault |
| 15 | Value | Custom slider that ignores the screen reader's adjust action | planted fault |

## How each was checked

| Way of testing | Android | iOS | Files in a run folder |
|---|---|---|---|
| Listening | TalkBack's speech, read from its log by [mweb-talkover](https://github.com/msr2604/mweb-talkover) | VoiceOver's speech, returned to a UI test by Apple's automation | `android-talkback.json`, or `android-talkback-focus.json` for a walk without gestures; `ios-voiceover.tsv` |
| Exposed properties | [`Nodes.java`](../../lib/android-nodes/Nodes.java), a small program that reads any app's accessibility tree from outside, as a screen reader does | the sample app prints its own controls' label, value, traits and hint | `android-nodes-before.jsonl`, `-after.jsonl`, `android-sliders.jsonl`, `android-click-events.txt`; `ios-exposed.jsonl` |
| Automated | Google's Accessibility Test Framework 4.1.1, inside the app | Apple's `performAccessibilityAudit` | `android-scan.jsonl`; `ios-audit.tsv` |

A walk is one pass down the screen with the screen reader, stopping on each control. In a TalkBack file, `arrive` is what was said on reaching a control, `doubleTap` or `activate` what was said at the tick, and `back` what was said on returning. A real iPhone's files start with `iphone-`. In the event lines, `changes=8192` is "checked changed", `64` is "state description changed" and `4` is "content description changed".

## Limits

- The faults are planted, in Android Views and UIKit only. The numbers show what each way of testing can miss, not how often apps have these faults.
- "By listening" is one person's judgement of speech read from a log, not heard. The speech is printed next to each judgement in the [full table](../../results/cases/2026-12-26/cases.md).
- No run drags a slider. That cases 14 and 15 change by touch comes from their source ([Android](android-app/app/src/main/java/measure/cases/MainActivity.java), [iOS](ios-app/Cases/CasesApp.swift)), not from a result file.
- The correct custom checkbox (case 11) sets the checked flag but not the state description, a free-text state that Android's own checkbox fills with "checked" or "not checked". TalkBack 17.0 doesn't say "not checked" for it; 17.2 does. Compose, Flutter and React Native checkboxes behave the same way ([roles](../roles/)).
- The Android slider in case 15 also reports "60" where Android's own slider says "60%".
- On iOS the sample app reads its own controls, so the properties are what the app set, not what an outside tool saw. Speech at the moment of change wasn't tested on iOS.

**Devices and runs**

- Emulator and Simulator: Android 17 with TalkBack 17.0, and iOS 27.2. The 2026-12-23 and 2026-12-26 runs gave the same speech, properties and automated results on both.
- Real iPhone 16e (iOS 27.2.1), 2026-12-28: speech, properties and automated results were the same as on the Simulator.
- Real Pixel 10 Pro XL (Android 17, TalkBack 17.2), 2026-12-28: the exposed properties, each control's own events and Google's check were the same as on the emulator. Two walks gave the same speech as each other ([first](../../results/cases/2026-12-28/android-talkback-focus.json), [second](../../results/cases/2026-12-28/android-talkback-focus-2.json)).
- The same emulator with TalkBack updated to 17.2, 2026-12-28, one walk by gestures ([speech](../../results/cases/2026-12-28-emulator/speech.md)): two things changed from 17.0, and the Pixel shows the same two. Unticked checkboxes that set only the checked flag (cases 10, 11 and 12) say "not checked". Android's own checkbox says "checked" twice when ticked. Nothing else on the emulator was changed, so these come from the TalkBack version.
- One line was said only on the Pixel: when case 15 refused the increase, TalkBack read the first line of the screen, “Case 1”. The 17.2 emulator, walked by gestures, said nothing there, so it probably comes from walking without gestures.
- On TalkBack 17.2 the listening totals would change: case 8, which exposes no state, can be told apart as soon as the screen reader lands on it, because the correct checkboxes say "not checked" and it doesn't. The totals above are for 17.0.

## Run it

```bash
checks/cases/android.sh results/cases/$(date -u +%F)
checks/cases/ios.sh     results/cases/$(date -u +%F)
python3 checks/cases/summarize.py results/cases/$(date -u +%F)   # makes cases.md, or speech.md for a phone run
```

`summarize.py` also checks that each control exposes what `cases.json` says, and stops if one doesn't. With `--check` it does only that.

On real phones: `IOS_DEVICE=<name or UDID> TEAM=<Apple team ID> checks/cases/ios.sh <run-folder>` and `ANDROID_SERIAL=<serial> checks/cases/android.sh <run-folder>`. The top of each script lists what a phone needs. The gesture driver works through the emulator's console, and a swipe sent to a phone with `adb shell input` is taken by TalkBack as a finger exploring the screen. So on a phone the script moves TalkBack's focus and activates each control through the accessibility API. `WALK=focus` does the same walk on an emulator.

You need the same tools as for the [roles check](../roles/README.md#run-it), which also says how TalkBack was updated to 17.2 on the emulator.

## Good to know

- To inspect an app you didn't build, see [how to read the properties without source code](../../docs/name-role-state-map.md#how-to-read-the-properties-without-source-code). Each run saves the `uiautomator` dump as `android-uiautomator.xml`.
- iOS adds the button role by itself to a label with a tap gesture. The "no role" cases handle touches directly, so that they have no role.
- iOS gives its own named pictures an accessibility label. The icon cases draw their picture, so that the "no name" case has no name.
- Google's check also warned that several checkboxes share a name. That comes from the test screen, so the table leaves it out.
