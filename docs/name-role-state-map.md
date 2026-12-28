# Where name, role, state and value live on Android and iOS

On the web, a tester reads a control's name, role, state and value from HTML and ARIA. A phone app has no HTML or ARIA; each platform keeps the same facts in its own properties. This page shows which property holds each one, how that differs from the web, and how to read it without the app's source code.

## The map

| | Web | Android | iOS |
|---|---|---|---|
| **Name** | Accessible name, from the content, `alt` or `aria-label` | Content description if set, otherwise text. `labeledBy` for a separate label | Accessibility label |
| **Role** | The element, or `role` | Class name, such as `android.widget.CheckBox`. There is no role field | Traits, such as button, link, header |
| **State** | `checked`, `aria-checked`, `aria-expanded`, `disabled` | Checked, selected, enabled, expanded. State description, a free text | Traits (selected, not enabled). Accessibility value. Expanded status |
| **Value** | `value`, `aria-valuenow` | Range info (min, max, current), or text | Accessibility value, a text |
| **Description** | Accessible description | Hint text, tooltip, supplemental description | Accessibility hint |
| **Change notice** | Done by the browser | An accessibility event with a change type, such as "checked" | A notification posted by the app, such as layout changed |
| **Actions** | Click and keyboard events | Action list: click, scroll forward and backward, set progress, expand, collapse | Activate, increment, decrement, custom actions |

The exact names are at the end of this page.

## What differs from the web

**1. Android has no role field.** TalkBack works out the role from the class name the control reports ([TalkBack's source](https://github.com/google/talkback/blob/master/utils/src/main/java/com/google/android/accessibility/utils/Role.java)). A custom control gets a role only by reporting a platform class name. Some toolkits also send a role as free text, the role description. In [these recordings](../checks/roles/README.md), Compose sends "Switch" and "Tab" that way, and React Native sends "Link", "Tab" and "Combo Box".

**2. iOS roles are a short fixed list.** The iOS 27.3 SDK lists 19 traits. None is a checkbox, a radio button or a combo box. The toggle trait came with iOS 17 and the expanded status with iOS 18. So the closest thing to a checkbox, a control with the toggle trait, says “Email updates Switch button off”.

**3. On iOS, "off" is often something missing.** "Not selected" is exposed by the selected trait being absent. Apple's own Settings app reads a pick-one list as “selected Gregorian”, and the other choices by name only. To test a state, read the control in both states and compare.

**4. A state can be exposed and still not be spoken.** An unticked custom checkbox on Android exposes that it is not checked. TalkBack 17.0 says “Email updates. Check box”. Android's own checkbox also sets a state description, and TalkBack says “not checked. Email updates. Check box”. Both expose the same state. On a real Pixel with TalkBack 17.2, the same custom checkbox said “not checked. Email updates. Check box” too. The exposed properties were identical, but the device, Android build and TalkBack version all differed, so the cause isn't isolated. Either way, read the property, and don't judge by the words alone.

**5. One phone speaks several vocabularies.** On iOS, a toggle built with UIKit or SwiftUI says "Switch button". The same checkbox in React Native says “Email updates checkbox, unchecked”, because React Native adds the words to the value. A web page in a browser or web view uses web roles ([recordings](https://github.com/msr2604/uswds-mobile-a11y/tree/main/results/2026-12-06)). So the words to expect depend on how the app was built. [What six toolkits say](../checks/roles/README.md) has the full tables.

## How to read the properties without source code

**Android**

- `adb shell uiautomator dump` writes an XML file with each control's class, text, content description, and its checkable, checked, selected, clickable and enabled flags. It leaves out the state description, role description, heading flag and range value.
- [`Nodes.java`](../lib/android-nodes/Nodes.java) in this repo prints those too, along with hint, tooltip and action labels. It reads any app from outside.

**iOS**

- [Accessibility Inspector](https://developer.apple.com/documentation/accessibility/accessibility-inspector), which comes with Xcode, shows the label, value, traits and hint of a control in the Simulator or on a connected iPhone.
- The [sample app](../checks/cases/) in this repo reads its own controls and saves the same four properties.

**Both**

- Listen with the screen reader, and use the control. Speech shows what a person hears. It doesn't show which property the words came from, which is why the steps above come first.

[Testing name, role, state and value in mobile apps](name-role-state-tests.md) puts this into test steps and shows what each way of testing misses.

## Exact names

| | Android (`AccessibilityNodeInfo`) | iOS (`UIAccessibility`) |
|---|---|---|
| Name | `getContentDescription()`, `getText()`, `getLabeledByList()` | `accessibilityLabel` |
| Role | `getClassName()`; role description in the node's extras | `accessibilityTraits` |
| State | `getChecked()` (API 36; `isChecked()` before), `isSelected()`, `isEnabled()`, `getExpandedState()` (API 36), `getStateDescription()` (API 30) | `accessibilityTraits`, `accessibilityValue`, `accessibilityExpandedStatus` (iOS 18) |
| Value | `getRangeInfo()`, `getText()` | `accessibilityValue` |
| Description | `getHintText()`, `getTooltipText()`, `getSupplementalDescription()` (API 36) | `accessibilityHint` |
| Change notice | `AccessibilityEvent` of type `TYPE_WINDOW_CONTENT_CHANGED`, with a change type such as `CONTENT_CHANGE_TYPE_CHECKED` (API 36) or `CONTENT_CHANGE_TYPE_STATE_DESCRIPTION` | `UIAccessibility.post(notification:argument:)` with announcement, layout changed or screen changed |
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
- The map covers the properties used by common controls. It isn't a full list of either platform's accessibility API.
- Toolkits such as Compose, Flutter and React Native fill these same properties. How each one does it is in [the roles check](../checks/roles/README.md).
