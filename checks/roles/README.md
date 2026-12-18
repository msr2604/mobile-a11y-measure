# Roles check: what screen readers say

**Question:** for standard controls and common custom workarounds, do TalkBack and VoiceOver say the role and the state?

<p align="center"><img src="../../docs/images/roles.svg" width="720" alt="TalkBack and VoiceOver speech for each control in order; lines with a role but no state are orange"></p>

## Key results

| Case | TalkBack (Android 17 emulator) | VoiceOver (iOS 27.2, Simulator + iPhone 16e) |
|---|---|---|
| Real checkbox / switch | "not checked. Email updates. Check box" | "Wi-Fi Switch button on" |
| Custom radio, not selected | "Pickup. Radio button" ⚠️ no state | "Express shipping Button" ⚠️ no state |
| Custom checkbox (toggle-button trait), unchecked | n/a | "Email updates Switch button" ⚠️ no state, wrong role |
| Toggle with a fixed name, on | `ToggleButton` "Bold. Switch" ⚠️ never says state | "selected Show password Switch button" |
| Link inside text | "Read the privacy policy." + hint only ⚠️ | "Read the privacy policy Link" |

Flutter, React Native, Compose and SwiftUI vs native: **[frameworks.md](frameworks.md)**. Full tables and notes: **[android.md](android.md)** · **[ios.md](ios.md)**

## Run

```mermaid
flowchart LR
    A[android-app/] -->|build.sh| K[roles.apk] --> W[android-walk.mjs<br/>TalkBack via talkover] --> J1[(android-talkback.json)]
    I[ios-app/] -->|ios-walk.sh<br/>xcodebuild test| U[UI test<br/>voiceOverService] --> J2[(ios-voiceover.json)]
```

Commands are at the top of each results page.

## Scope

- Android: one emulator. iOS: one Simulator and one real iPhone 16e (identical speech). Default verbosity.
- VoiceOver automation can't double-tap, so iOS state changes weren't tested.
- The test apps' own last item, "End of list", isn't the screen reader's end-of-list message.
