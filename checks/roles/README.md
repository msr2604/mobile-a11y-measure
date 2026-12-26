# 🗣️ Roles check: what screen readers say

**Question:** a blind user needs to hear what a control is (its role) and how it is set (its state). Do TalkBack and VoiceOver say both, and does it depend on the toolkit the app was built with?

<p align="center"><img src="../../docs/images/roles.svg" width="720" alt="What TalkBack says for an unchecked checkbox, an unselected radio button and a link in Android Views, Jetpack Compose, Flutter and React Native. Only Views says not checked."></p>

One screen of 16 common controls was built six times: **Android Views, Jetpack Compose, UIKit, SwiftUI, Flutter, React Native**. Each build was walked with the screen reader, one swipe per control, and every word was saved.

## Result

**TalkBack** ([full table](../../results/roles/2026-12-18/talkback.md))

| Control | Views | Compose | Flutter | React Native |
|---|---|---|---|---|
| Checkbox, unchecked | “not checked. Email updates. Check box” | ⚠️ no state | ⚠️ no state | ⚠️ no state |
| Radio, not selected | “not selected. Small. Radio button” | says it | ⚠️ no state | ⚠️ no state |
| Link on its own | “Terms of use. Link” | ⚠️ no “Link” | ⚠️ “Terms of use. Button” | says it |

**VoiceOver** ([full table](../../results/roles/2026-12-18/voiceover.md))

| Control | UIKit | SwiftUI | Flutter | React Native |
|---|---|---|---|---|
| Checkbox, unchecked | ⚠️ “Email updates Switch button” (custom) | “Email updates Switch button off” | same as SwiftUI | “Email updates checkbox, unchecked” |
| Toggle button, off | ⚠️ “Bold Button” | “Bold Switch button off” | same as SwiftUI | “Bold unchecked Button” |
| Custom radio, selected | “selected Express shipping Button” | same as UIKit | ⚠️ “Express shipping Button” | “selected Express shipping radio button” |

**Ticking the checkbox** ([full table](../../results/roles/2026-12-23/state.md)): what each app exposes, and what is said when the state changes.

- ⚠️ The custom UIKit checkbox ticks on screen but exposes no state, so VoiceOver says the same thing before and after.
- ⚠️ React Native on Android exposes the right state, but TalkBack said nothing when the box was ticked or unticked. Whether the app or TalkBack is the cause isn't settled.
- Compose and Flutter on Android expose "not checked", and TalkBack says it when you untick the box, but not when you move to an unticked box.
- Android Views, and SwiftUI, Flutter and React Native on iOS, expose and speak both states.

What each control is made of, and everything that stands out: **[frameworks.md](frameworks.md)**.

**Apple's own apps** ([raw data](../../results/roles/2026-12-26/)): iOS has no trait for a checkbox or a radio button. Two of Apple's apps read their own choice lists like this:

| Screen | Kind of choice | VoiceOver says |
|---|---|---|
| Settings › General › Language & Region › Calendar | one of three | “selected Gregorian”, then “Japanese”, then “Buddhist” |
| Calendar › Calendars | any number | “selected Scheduled Reminders”, “selected Siri Suggestions” |

The chosen items are marked "selected". Nothing says "radio button" or "checkbox".

Test steps for name, role, state and value: **[Testing name, role, state and value in mobile apps](../../docs/name-role-state-tests.md)**.

## Run it

```bash
checks/roles/android.sh results/roles/$(date -u +%F) views     # or compose, flutter, rn (and flutter-linkurl, flutter-heading)
checks/roles/ios.sh     results/roles/$(date -u +%F) uikit     # or swiftui, flutter, rn (and flutter-linkurl, flutter-heading)
python3 checks/roles/summarize.py results/roles/$(date -u +%F) # makes talkback.md and voiceover.md
```

To walk an app that is already on the Simulator, such as Apple's own, give its bundle ID and the labels to tap on the way: `checks/roles/ios-system.sh <run-folder> apple-settings-single-choice com.apple.Preferences "General|Language & Region|Calendar"`.

Add `state` to tick the checkbox instead of walking the screen, for example `checks/roles/android.sh <run-folder> compose state`. On Android it also saves the properties of every element and the events the app sends, read with [Nodes.java](android-nodes/Nodes.java).

Each run builds the app, installs it, walks it, saves `<app>-talkback.json` or `<app>-voiceover.json`, and removes the app. It prints one line per swipe:

```text
3 ["not checked. Email updates. Check box","Double-tap to toggle"]
```

**Android needs** a Google Play emulator image, Node 20+, and [mweb-talkover](https://github.com/msr2604/mweb-talkover) cloned next to this repo. Do that repo's short [emulator setup](https://github.com/msr2604/mweb-talkover/blob/main/docs/setup.md) once (it sets TalkBack's log level to Verbose).
**iOS needs** Xcode 27 or newer; the walk uses Apple's VoiceOver automation inside a UI test.
The Flutter and React Native apps also need those toolkits installed. See [what you need](../../README.md#-what-you-need).

## Limits

- One emulator (TalkBack 17.0, Android 17) and one Simulator (iOS 27.2), each app walked once, default screen-reader settings. Other versions can speak differently.
- The speech is read from TalkBack's log and from Apple's automation, not recorded audio.
- A screen reader's wording differs by platform, so compare within one table, not across the two.
- Apple's VoiceOver automation returned at most 64 characters per stop, so long lines in the Apple walks are cut short.
- State changes were tested on the checkbox only. On iOS the tap was made with VoiceOver off, so speech at the moment of change wasn't tested there.
- The UIKit app was also walked on a real iPhone 16e on 2026-12-17 and spoke the same as the Simulator that day.
