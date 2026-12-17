# Roles: iOS VoiceOver (full results)

2026-12-17, Xcode 27.3, on an iPhone 17 Simulator (iOS 27.2) **and a real iPhone 16e (iOS 27.2.1)**: the speech was identical at every step. Raw: [`results/roles/2026-12-17/`](../../results/roles/2026-12-17/).

```bash
checks/roles/ios-walk.sh "iPhone 17" results/roles/<date>/ios-voiceover.json
TEAM=<team ID> BUNDLE_PREFIX=com.yourname. checks/roles/ios-walk.sh <iPhone UDID> results/roles/<date>/ios-voiceover-iphone.json
```

A real iPhone needs Developer Mode and a signing team (a free Personal Team works with a unique `BUNDLE_PREFIX`).

`ios-app/` is one UIKit screen plus a UI test that turns VoiceOver on and calls `XCUIDevice.shared.voiceOverService.moveForward()` per item (Xcode 27+). The app name comes first in the first utterance ("Roles Controls Heading").

| Item | How it's built | VoiceOver says |
|---|---|---|
| Heading | `UILabel` + `.header` | "Controls Heading" |
| Button | `UIButton` | "Continue Button" |
| Switch | `UISwitch`, on | "Wi-Fi Switch button on" |
| Custom checkbox, unchecked | `.toggleButton` trait | "Email updates Switch button" (no state) |
| Custom checkbox, checked | `.toggleButton` + `.selected` | "selected Text updates Switch button" |
| Custom checkbox (value) | `.button` + value "checked" | "Newsletter checked Button" |
| Custom radio, selected | `.button` + `.selected` | "selected Standard shipping Button" |
| Custom radio, not selected | `.button` | "Express shipping Button" (no state) |
| Segmented control | `UISegmentedControl`, middle selected | "selected Medium Button 2 of 3" |
| Tab in the name only | `.button`, name "Home, selected, tab" | "Home, selected, tab Button" |
| Link in text | `.link` attribute in a `UITextView` | "Read the privacy policy Link" + hint "Double tap to activate embedded link" |
| Custom link | `.link` trait | "Terms of use Link" |
| Slider | `UISlider` at 0.6 | "Brightness 60% adjustable" |
| Toggle with a fixed name, on | `.button` + `.toggleButton` + `.selected`, "Show password" | "selected Show password Switch button" |
| Text field | `UITextField`, placeholder "Email" | "Email Text field" |

Hints ("Double tap to toggle setting.", "Swipe up or down with one finger to adjust the value.") come in the same utterance and are left out of the table; the raw file has them.

**Notes**

- The `.toggleButton` trait is spoken as "Switch button". When it is off, no state is spoken; when on, it says "selected", not "on" or "checked". The real `UISwitch` says "on".
- The segmented control gives position ("2 of 3") and "selected", but the role is "Button", not "Tab".
- Unlike TalkBack, VoiceOver says "Link" for a link inside text.
- Apple's automation can move and read, but not double-tap, so state changes were not tested. A real off `UISwitch` was not included.
- One Simulator and one real iPhone, same iOS 27.2 family, default VoiceOver settings.