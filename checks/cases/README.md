# 🧪 Cases check: 15 sample controls, checked three ways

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

`summarize.py` also checks that each control really exposes what `cases.json` says, and stops if one doesn't.

On a real iPhone: `IOS_DEVICE=<iPhone name or UDID> TEAM=<Apple team ID> checks/cases/ios.sh <run-folder>`. It writes `iphone-*` files. A free Personal Team also needs a unique `BUNDLE_PREFIX`, such as `com.yourname.`, and room for two apps on the phone.

On a real Android phone: `ANDROID_SERIAL=<serial> checks/cases/android.sh <run-folder>`. A phone can't be sent gestures, so the script moves TalkBack's focus through the accessibility API and saves the speech as `android-talkback-focus.json`. Set TalkBack's Log output level to Verbose first (TalkBack settings → Advanced settings → Developer settings), and keep the phone awake.

| Way of testing | Android | iOS |
|---|---|---|
| Listening | TalkBack, through [mweb-talkover](https://github.com/msr2604/mweb-talkover) | VoiceOver, through a UI test |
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
- "By listening" is one person's judgement. The speech is printed beside it.
- The correct custom checkbox (case 11) sets the checked flag but not the state text that Android's own checkbox adds, so TalkBack 17.0 doesn't say "not checked" for it. Compose, Flutter and React Native checkboxes behave the same way ([roles](../roles/)). TalkBack 17.2 on a real Pixel does say "not checked" for it.
- The Android slider in case 15 also reports "60" where Android's own slider says "60%", and sends no event when dragged.
- One emulator (Android 17, TalkBack 17.0) and one Simulator (iOS 27.2). The 2026-12-23 and 2026-12-26 runs gave the same speech, properties and automated results on both.
- The iOS side was also run on a real iPhone 16e (iOS 27.2.1) on 2026-12-28. Speech, properties and automated results were the same as on the Simulator ([files](../../results/cases/2026-12-28/)).
- On a real Pixel 10 Pro XL (Android 17, TalkBack 17.2) on 2026-12-28, the exposed properties, the events at each change and Google's check were the same as on the emulator. TalkBack's speech was the same in two runs, with three differences from the emulator's TalkBack 17.0: the unticked custom checkboxes (cases 10, 11 and 12) said "not checked", Android's own checkbox said "checked" twice when ticked, and after case 15 refused to go up TalkBack read the first title again.
- The phone and the emulator differ in more than the TalkBack version, and on the phone the focus was moved through the accessibility API. TalkBack 17.2 wasn't run on the emulator.
- On iOS the properties are read by the app itself, and speech at the moment of change wasn't tested.
