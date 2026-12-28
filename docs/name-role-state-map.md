# Where name, role, state and value live on Android and iOS

On the web, a tester reads a control's name, role, state and value from HTML and ARIA. A phone app has no HTML or ARIA; each platform keeps the same facts in its own properties. This page shows which property holds each one, how that differs from the web, and how to read it without the app's source code.

## The map

| | Web | Android | iOS |
|---|---|---|---|
| **Name** | Accessible name, from content, `<label>`, `alt`, `aria-label` or `aria-labelledby` | Content description if set, otherwise text. `labeledBy` for a separate label | Accessibility label |
| **Role** | The element, or `role` | Class name, such as `android.widget.CheckBox`. There is no role field | Traits, such as button, link, header |
| **State** | `checked`, `aria-checked`, `aria-expanded`, `disabled` | Checked, selected, enabled, expanded. State description, a free text | Traits (selected, not enabled). Accessibility value: a toggle's on or off is the value "1" or "0". Expanded status |
| **Value** | `value`, `aria-valuenow`, `aria-valuetext` | Range info (min, max, current), or text | Accessibility value, a text |
| **Description** | Accessible description | Hint text, tooltip, supplemental description | Accessibility hint |
| **Change notification** | Sent by the browser when the property changes | An accessibility event with a change type, such as "checked" | A notification posted by the app, such as layout changed |
| **Actions** | Click and keyboard events | Action list: click, scroll forward and backward, set progress, expand, collapse | Activate, increment, decrement, custom actions |

A trait is a flag an iOS control sets to say what it is or how it is set; a control can have several. The exact names are at the end of this page.

## What differs from the web

**1. Android has no role field.** TalkBack works out the role from the class name the control reports ([TalkBack's source](https://github.com/google/talkback/blob/master/utils/src/main/java/com/google/android/accessibility/utils/Role.java)). A custom control gets a role only by reporting a platform class name. Some toolkits (the UI framework an app is built with, such as Jetpack Compose or React Native) also send a role as free text, the role description. In [these recordings](../checks/roles/README.md), Compose sends "Switch" and "Tab" that way, and React Native sends "Link", "Tab" and "Combo Box".

**2. iOS roles are a short fixed list.** The iOS 27.3 SDK lists 19 traits. None is a checkbox, a radio button or a combo box. The toggle trait came with iOS 17 and the expanded status with iOS 18. So the closest thing to a checkbox, a control with the toggle trait, says “Email updates Switch button off” ([case 7](../results/cases/2026-12-26/cases.md)).

**3. On iOS, "off" is often something missing.** There is no "not selected" trait; a choice that isn't selected simply lacks the selected trait. VoiceOver read the single-choice Calendar list in Apple's own Settings app as “selected Gregorian”, then “Japanese”, then “Buddhist”, with no role word ([recording](../results/roles/2026-12-26/apple-settings-single-choice-voiceover.json#L28-L46), iOS 27.2 Simulator; speech only, the traits weren't inspected). To test a state, read the control in both states and compare.

**4. A state can be exposed and still not be spoken.** An unticked custom checkbox on Android exposes checked = false. TalkBack 17.0 said “Email updates. Check box”. TalkBack 17.2, on a real Pixel, said “not checked. Email updates. Check box” for the same app with identical exposed properties ([case 11](../checks/cases/README.md#three-cases-to-open-first)). Android's own checkbox also sets a state description, and both versions said "not checked" for it. Whether the newer TalkBack, the newer Android build or the phone made the difference wasn't isolated. So record the property, and treat the words as belonging to one screen-reader version. Changes work the same way: a checkbox that updated its checked flag but sent only a click event was silent at the tick in TalkBack 17.0 and 17.2, and the same checkbox with a "checked changed" event was spoken ([cases 11 and 12](name-role-state-tests.md#an-open-case-right-state-no-change-event)).

**5. One phone speaks several vocabularies.** On iOS, a checkbox built with UIKit, SwiftUI or Flutter says "Switch button". The same checkbox in React Native says “Email updates checkbox, unchecked”, because React Native adds the words to the value. A web page in a browser or web view uses web roles ([recordings](https://github.com/msr2604/uswds-mobile-a11y/tree/main/results/2026-12-06)). So the words to expect depend on how the app was built. [What six toolkits say](../checks/roles/README.md) has the full tables.

## How to read the properties without source code

**Android** (a computer with Android's `adb` tool, and USB debugging turned on in the phone's Developer options)

- `adb shell uiautomator dump /sdcard/ui.xml`, then `adb pull /sdcard/ui.xml`, gives an XML file with each control's class, text, content description, and its checkable, checked, selected, clickable and enabled flags. It leaves out the state description, role description, heading flag and range value.
- [`Nodes.java`](../lib/android-nodes/Nodes.java) in this repo prints those too, along with hint, tooltip and action labels, for any app on screen:

```bash
adb push "$(lib/android-nodes/build.sh)" /data/local/tmp/nodes.dex
adb shell CLASSPATH=/data/local/tmp/nodes.dex app_process / Nodes
```

**iOS** (a Mac with Xcode)

- In Xcode, choose Xcode → Open Developer Tool → [Accessibility Inspector](https://developer.apple.com/documentation/accessibility/accessibility-inspector). Pick the Simulator or a connected iPhone as the target, then point at a control to see its label, value, traits and hint.

**Both**

- Listen with the screen reader, and use the control. Speech shows what a person hears. It doesn't show which property the words came from, which is why the steps above come first.

What a correct control exposes, from the [15 samples](../checks/cases/README.md):

| Control | Android | iOS |
|---|---|---|
| Button | class `android.widget.ImageButton`, content description "Delete", clickable | label "Delete", trait button |
| Checkbox, unticked | class `android.widget.CheckBox`, text "Email updates", checkable, checked = false, state description "not checked" | label "Email updates", traits button and toggle button, value "0" |
| Slider at 60% | class `android.widget.SeekBar`, content description "Brightness", range value 60, state description "60%" | label "Brightness", trait adjustable, value "60%" |

[Testing name, role, state and value in mobile apps](name-role-state-tests.md) puts this into test steps and shows what each way of testing misses.

## Exact names

| | Android (`AccessibilityNodeInfo`) | iOS (`UIAccessibility`) |
|---|---|---|
| Name | `getContentDescription()`, `getText()`, `getLabeledByList()` | `accessibilityLabel` |
| Role | `getClassName()`; role description in the node's extras | `accessibilityTraits` |
| State | `getChecked()` (API 36; `isChecked()` before), `isSelected()`, `isEnabled()`, `getExpandedState()` (API 36), `getStateDescription()` (API 30) | `accessibilityTraits`, `accessibilityValue`, `accessibilityExpandedStatus` (iOS 18) |
| Value | `getRangeInfo()`, `getText()` | `accessibilityValue` |
| Description | `getHintText()`, `getTooltipText()`, `getSupplementalDescription()` (API 36) | `accessibilityHint` |
| Change notification | `AccessibilityEvent` of type `TYPE_WINDOW_CONTENT_CHANGED`, with a change type such as `CONTENT_CHANGE_TYPE_CHECKED` (API 36) or `CONTENT_CHANGE_TYPE_STATE_DESCRIPTION` | `UIAccessibility.post(notification:argument:)` with announcement, layout changed or screen changed |
| Actions | `getActionList()`: `ACTION_CLICK`, `ACTION_SCROLL_FORWARD`, `ACTION_SCROLL_BACKWARD`, `ACTION_SET_PROGRESS`, `ACTION_EXPAND`, `ACTION_COLLAPSE` | `accessibilityActivate()`, `accessibilityIncrement()`, `accessibilityDecrement()`, `accessibilityCustomActions` |

Android's reference also lists a `getRoleDescription()` method, marked "API under development" when this page was written.

## Sources

Checked on 2026-12-28.

- Android: [AccessibilityNodeInfo](https://developer.android.com/reference/android/view/accessibility/AccessibilityNodeInfo) and [AccessibilityEvent](https://developer.android.com/reference/android/view/accessibility/AccessibilityEvent)
- iOS: [UIAccessibilityTraits](https://developer.apple.com/documentation/uikit/uiaccessibilitytraits), and `UIAccessibility.h` and `UIAccessibilityConstants.h` in the iOS 27.3 SDK
- WCAG 2.2: [Understanding SC 4.1.2 Name, Role, Value](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value)

## Limits

- The speech quoted here is from one Android emulator (Android 17, TalkBack 17.0) and one iOS Simulator (iOS 27.2), unless a line says otherwise. It is read from TalkBack's log and from Apple's VoiceOver automation, not from audio.
- The sample controls said the same on a real iPhone 16e (iOS 27.2.1). On a real Pixel 10 Pro XL with TalkBack 17.2 there were three differences, listed in [the cases check](../checks/cases/README.md#limits). Other versions may say other words.
- The map covers the properties common controls use, not either platform's whole accessibility API. How Compose, Flutter and React Native fill them is in [the roles check](../checks/roles/README.md).
