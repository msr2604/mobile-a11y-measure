# Roles check: what screen readers say

**Question:** a blind user needs to hear what a control is (its role) and how it is set (its state). Do TalkBack and VoiceOver say both, and does it depend on the toolkit the app was built with?

<p align="center"><img src="../../docs/images/roles.svg" width="720" alt="What TalkBack 17.0 and 17.2 say on reaching an unchecked checkbox and an unselected radio button in Android Views, Jetpack Compose, Flutter and React Native. On 17.0 only Views says not checked for the checkbox. On 17.2 all four do."></p>

One screen of common controls was built six times: in Android Views, Jetpack Compose, UIKit, SwiftUI, Flutter and React Native. Each build was walked with the screen reader, one swipe per control, and every word was saved. A second check ticks the checkbox and reads what the app exposes.

## Result

**TalkBack**, full tables: [17.0](../../results/roles/2026-12-26/talkback.md) · [17.2](../../results/roles/2026-12-28/talkback.md)

| Control | Views | Compose | Flutter | React Native |
|---|---|---|---|---|
| Checkbox, unchecked, on 17.0 | “not checked. Email updates. Check box” | “Email updates. Check box” | “Email updates. Check box” | “Email updates. Check box” |
| The same on 17.2 | “not checked. Email updates. Check box” | “not checked. Email updates. Check box” | “not checked. Email updates. Check box” | “not checked. Email updates. Check box” |
| Radio, not selected, on 17.0 | “not selected. Small. Radio button” | “Not selected. Small. Radio button. 1 of 3. In list. 3 items” | “Small. Radio button” | “Small. Radio button” |
| The same on 17.2 | “not selected. Small. Radio button” | “Not selected. Small. Radio button. 1 of 3. In list. 3 items” | “not checked. Small. Radio button” | “not checked. Small. Radio button” |
| Link on its own, on both | “Terms of use. Link” | “Terms of use” | “Terms of use. Button” | “Terms of use. Link” |

- **The state is exposed in all four, on both versions.** Each app reports checked = false. Views also adds a state description, the text "not checked". On reaching a checkbox or a radio button, TalkBack 17.0 said an unchecked or unselected state only where such a text was present. TalkBack 17.2 says it from the checked flag alone. Only TalkBack was updated between the two runs: same emulator, same apps, same swipes. Flutter tracks the 17.0 behaviour as a regression: [flutter/flutter#191818](https://github.com/flutter/flutter/issues/191818).
- **Android has no link role for a whole control.** Links are marked inside text. For a link on its own, each toolkit does something different, and the Views one here is hand-made.

**VoiceOver** ([full table](../../results/roles/2026-12-26/voiceover.md))

| Control | UIKit | SwiftUI | Flutter | React Native |
|---|---|---|---|---|
| Checkbox, unchecked | “Email updates Switch button off” | same as UIKit | same as UIKit | “Email updates checkbox, unchecked” |
| One choice of three, not chosen | “Small Button 1 of 3” | same as UIKit | “Small Button Not selected” | “Small radio button, unchecked” |
| Toggle button, off | “Bold Button” | “Bold Switch button off” | same as SwiftUI | “Bold unchecked Button” |

- **iOS has no trait for a checkbox or a radio button.** A trait is how an iOS app says what a control is. The nearest is the toggle trait, read as "Switch button". React Native adds the words "checkbox" and "radio button" itself.
- **Two of Apple's own screens don't say "checkbox" or "radio button" either** ([raw data](../../results/roles/2026-12-26/)). Settings reads its one-of-three Calendar list as “selected Gregorian”, then “Japanese”, then “Buddhist”. Calendar reads its ticked calendars as “selected Scheduled Reminders” and “selected Siri Suggestions”.

**Ticking the checkbox**, full tables: [TalkBack 17.0 and VoiceOver](../../results/roles/2026-12-26/state.md) · [TalkBack 17.2](../../results/roles/2026-12-28/state.md)

- All eight builds (four per platform) expose the right state before and after the tick.
- On Android, TalkBack said “checked” and “not checked” at the moment of change for Views, Compose and Flutter, on 17.0 and on 17.2.
- For React Native on Android, TalkBack said nothing at the change, on 17.0 (2026-12-23 and 2026-12-26) or on 17.2 (2026-12-28). In the saved event logs, React Native's custom checkbox sent only a click, where the other three also sent a "checked changed" event. That log was made without screen-reader focus on the checkbox, so it doesn't settle the cause.
- On iOS, all four apps were read with the right state after each tap.

The walks were run on 2026-12-18 and again on 2026-12-26. Every line was the same, apart from the controls rebuilt in between ([frameworks.md](frameworks.md#what-changed-between-the-two-runs)). The Android apps were walked twice more on 2026-12-28 with TalkBack 17.2, with the same speech both times.

What each control is made of, and everything that stands out: **[frameworks.md](frameworks.md)**. How this compares with other ways of testing: **[Testing name, role, state and value in mobile apps](../../docs/name-role-state-tests.md)**.

## Run it

```bash
checks/roles/android.sh results/roles/$(date -u +%F) views     # or compose, flutter, rn (and flutter-linkurl, flutter-heading)
checks/roles/ios.sh     results/roles/$(date -u +%F) uikit     # or swiftui, flutter, rn (and flutter-linkurl, flutter-heading)
python3 checks/roles/summarize.py results/roles/$(date -u +%F) # makes talkback.md, voiceover.md and state.md
```

To walk an app that is already on the Simulator, such as Apple's own, give its bundle ID and the labels to tap on the way: `checks/roles/ios-system.sh <run-folder> apple-settings-single-choice com.apple.Preferences "General|Language & Region|Calendar"`.

Add `state` to tick the checkbox instead of walking the screen, for example `checks/roles/android.sh <run-folder> compose state`. On Android it also saves the properties of every element and the events the app sends, read with [Nodes.java](../../lib/android-nodes/Nodes.java).

Each run builds the app, installs it, walks it, saves `<app>-talkback.json` or `<app>-voiceover.json`, and removes the app. It prints one line per swipe:

```text
3 ["not checked. Email updates. Check box","Double-tap to toggle"]
```

**Android needs** a Google Play emulator image, Node 22+, and [mweb-talkover](https://github.com/msr2604/mweb-talkover) 0.3.0 or newer cloned next to this repo. Each result file records the version used. Do that repo's short [emulator setup](https://github.com/msr2604/mweb-talkover/blob/main/docs/setup.md) once (it sets TalkBack's log level to Verbose).
**To repeat the 17.2 runs**, update only TalkBack on the emulator. These runs used TalkBack 17.2.0.1032531236 on an arm64 Android 17 emulator (build CE2A.260420.051.A2). Play offered that emulator no update, so the app was copied from a phone that had it:

1. Start the emulator with `-read-only -no-snapshot-load -no-snapshot-save`, so everything below is gone when it closes.
2. On your own arm64 phone with 17.2: `adb -s <phone> shell pm path com.google.android.marvin.talkback` lists the app's files.
3. `adb -s <phone> pull <path>` for `base.apk` and for the `arm64_v8a` split.
4. `adb -s <emulator> install-multiple -r base.apk split_config.arm64_v8a.apk`
5. `adb -s <emulator> shell dumpsys package com.google.android.marvin.talkback | grep versionName` shows what will be tested.

The app is Google's, so it is not included here.

**iOS needs** Xcode 27 or newer; the walk uses Apple's VoiceOver automation inside a UI test.
The Flutter and React Native apps also need those toolkits installed. See [what you need](../../README.md#what-you-need).

## Limits

- One emulator (Android 17, TalkBack 17.0 and 17.2) and one Simulator (iOS 27.2), default screen-reader settings. Versions between 17.0 and 17.2 weren't tried, so the release that changed the speech isn't known.
- The Flutter and Compose apps are debug builds; the React Native app is a release build.
- The speech is read from TalkBack's log and from Apple's automation, not recorded audio.
- A screen reader's wording differs by platform, so compare within one table, not across the two.
- In the two walks of Apple's apps, VoiceOver's automation returned at most 64 characters per stop, so long lines there are cut short.
- State changes were tested on the checkbox only. On iOS the tap was made with VoiceOver off, so speech at the moment of change wasn't tested there.
- An earlier version of the UIKit app was also walked on a real iPhone 16e on 2026-12-17 and spoke the same as the Simulator that day.
