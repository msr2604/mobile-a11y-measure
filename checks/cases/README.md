# Cases check: 15 sample controls, checked three ways

**Question:** if a control has one known fault, which way of testing finds it: listening to a screen reader, reading the properties the app exposes, or running an automated check?

Results and how to read them: **[Testing name, role, state and value in mobile apps](../../docs/name-role-state-tests.md)** · [full table](../../results/cases/2026-12-26/cases.md)

## The samples

The Android and iOS apps show the same 15 controls in the same order. [`cases.json`](cases.json) lists each one, how it was built and why.

| Controls | Built as |
|---|---|
| 1, 7, 11, 13 | correct |
| 2 to 6, 8 to 10, 14, 15 | one planted fault each |
| 12 | an open case on Android: the state is right, but no "checked changed" event is sent |

Cases 11 and 12 differ only on Android.

## Run it

```bash
checks/cases/android.sh results/cases/$(date -u +%F)
checks/cases/ios.sh     results/cases/$(date -u +%F)
python3 checks/cases/summarize.py results/cases/$(date -u +%F)   # makes cases.md
```

`summarize.py` also checks that each control exposes what `cases.json` says, and stops if one doesn't. With `--check` it does only that, for any run, including one made on real phones.

On a real iPhone: `IOS_DEVICE=<iPhone name or UDID> TEAM=<Apple team ID> checks/cases/ios.sh <run-folder>`. It writes `iphone-*` files. A free Personal Team also needs a unique `BUNDLE_PREFIX`, such as `com.yourname.`, and room for two apps on the phone.

On a real Android phone: `ANDROID_SERIAL=<serial> checks/cases/android.sh <run-folder>`. The gesture driver used on the emulator works through the emulator's console, and a swipe sent to a phone with `adb shell input` is taken by TalkBack as a finger exploring the screen. So on a phone the script walks without gestures: it moves TalkBack's focus, activates the changing controls and steps the sliders through the accessibility API, and saves the speech as `android-talkback-focus.json`. Set TalkBack's Log output level to Verbose first (TalkBack settings → Advanced settings → Developer settings), and unlock the phone. `WALK=focus` does the same walk on an emulator.

| Way of testing | Android | iOS |
|---|---|---|
| Listening | TalkBack's speech, read from its log by [mweb-talkover](https://github.com/msr2604/mweb-talkover) | VoiceOver's speech, returned to a UI test by Apple's automation |
| Exposed properties | [`Nodes.java`](../../lib/android-nodes/Nodes.java), from outside the app | the app reads its own controls |
| Automated | Google's Accessibility Test Framework 4.1.1, inside the app | Apple's `performAccessibilityAudit` |

You need the same tools as for the [roles check](../roles/README.md#run-it).

## Good to know

- Inspecting without source code: `adb shell uiautomator dump` lists each Android control's class, name and checked flag, but not its state text, role description, heading flag or slider value. The run saves it as `android-uiautomator.xml`. [`Nodes.java`](../../lib/android-nodes/Nodes.java) prints those too.
- iOS adds the button role by itself to a label with a tap gesture. The "no role" cases handle touches directly, so that they have no role.
- iOS gives its own named pictures an accessibility label. The icon cases draw their picture, so that the "no name" case has no name.
- Google's check also warned that several checkboxes share a name. That comes from the test screen, so the table leaves it out.

## Limits

- The faults are planted, in Android Views and UIKit only. The numbers show what each way of testing can miss, not how often apps have these faults.
- "By listening" is one person's judgement of speech read from a log, not heard. The speech is printed beside it.
- The correct custom checkbox (case 11) sets the checked flag but not the state text that Android's own checkbox adds. TalkBack 17.0 doesn't say "not checked" for it. Compose, Flutter and React Native checkboxes behave the same way on 17.0 ([roles](../roles/)).
- The Android slider in case 15 also reports "60" where Android's own slider says "60%".
- On iOS the properties are read by the app itself, and speech at the moment of change wasn't tested.

**Devices and runs**

- Emulator and Simulator: Android 17 with TalkBack 17.0, and iOS 27.2. The 2026-12-23 and 2026-12-26 runs gave the same speech, properties and automated results on both.
- Real iPhone 16e (iOS 27.2.1), 2026-12-28: speech, properties and automated results were the same as on the Simulator ([files](../../results/cases/2026-12-28/)).
- Real Pixel 10 Pro XL (Android 17, TalkBack 17.2), 2026-12-28: the exposed properties, each control's own events and Google's check were the same as on the emulator. Two walks gave the same speech as each other (`android-talkback-focus.json` and `-2.json`).
- That speech differs from the emulator's in three places. Unticked checkboxes that set only the checked flag (cases 10, 11 and 12) said "not checked". Android's own checkbox said "checked" twice when ticked. After case 15 refused to go up, TalkBack read the first title again.
- The cause of those differences isn't isolated. The phone has a newer TalkBack and a newer Android build, and its walk used no gestures. The last two differences happen at steps where the script, not TalkBack, activated the control, so they may come from the method. TalkBack 17.2 wasn't run on the emulator, and TalkBack's settings on the phone weren't recorded.
- On TalkBack 17.2 the listening totals would change: case 8, which exposes no state, can be told apart on arrival, because the correct checkboxes say "not checked" and it doesn't. The published table is for 17.0.
