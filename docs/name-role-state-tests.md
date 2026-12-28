# Testing name, role, state and value in mobile apps

Three common ways to test a control can disagree: listening to a screen reader, reading the properties the app exposes, and running an automated check. This page compares them on 15 small sample controls, built for both Android and iOS, and gives the test steps the results suggest.

"Listening" here means reading the words the screen reader spoke, taken from TalkBack's log and from Apple's VoiceOver automation. No audio was recorded.

## What each way found

Four controls are correct, ten have one planted fault each, and one is an open case on Android. The numbers are from an Android 17 emulator with TalkBack 17.0 and an iOS 27.2 Simulator.

| How the 10 faults were checked | Android | iOS |
|---|---|---|
| Listening: heard on arrival | 4 | 4 |
| Listening: heard only after using the control | 4 | 2 |
| Listening: not heard | 2 | 3 |
| Listening: not tested | 0 | 1 |
| Automated check: error | 2 | 2 |
| Automated check: warning only | 2 | 0 |
| Automated check: nothing reported | 6 | 8 |

Reading the exposed properties, before and after using the control, shows all ten. That is how the faults were defined, so it isn't a score. Google's check also warned that several checkboxes share a name; that comes from the test screen and isn't counted.

Listening can mislead both ways.

- **Sounds right, isn't.** Text with the word "button" in its name said “Sign out, button”, where a real button said “Delete. Button”. A checkbox with its state typed into its name kept up with every change. The first exposes no role, and the second no state.
- **Sounds incomplete, is right.** On Android, a custom checkbox that sets the checked flag said only “Email updates. Check box”. Android's own checkbox also adds a state text and said “not checked. Email updates. Check box”. Compose, Flutter and React Native checkboxes set only the flag too ([roles check](../checks/roles/README.md)). That was TalkBack 17.0. On TalkBack 17.2 they all say “not checked. Email updates. Check box”, with the same apps on the same emulator. So the words depend on the screen reader's version, not only on the app. On 17.2 a checkbox that exposes no state at all (case 8) can be told apart on arrival.

Words typed into a name are counted as faults here, because the role and state aren't exposed as a role and a state. Read less strictly, those two are not faults.

[The full table](../results/cases/2026-12-26/cases.md) shows what each control exposes and what was said.

## Test steps the results suggest

A control means the element a screen reader stops on, together with the smaller elements inside it. In Jetpack Compose, for example, the name is often on an inner element.

First, find every control a person can operate, by looking and trying. Include the ones that expose no role.

### Name

1. Check that a name is exposed. A usage hint is not a name.
2. Check that the name describes what the control does.
3. Use the control. If its purpose changes, check that the name or an exposed state changes too.

### Role

1. Check that the platform's role for this kind of control is exposed. A word typed into the name is not a role.
2. If the platform has no matching role, check for the closest one it offers. For example, iOS has a toggle button trait but no checkbox trait.

### State

1. Inspect the control. Check that its state is exposed as a state or value. Words typed into the name are not a state.
2. Use the control and check the state again. On iOS, "not selected" may be exposed only by the selected trait being absent, so compare both.
3. With the screen reader on the control, change it. Note whether the change is spoken. If it isn't, see the open case below.

### Value

1. Check that the value is exposed and correct.
2. Change the value through the accessibility action for that kind of control, such as adjust for a slider or entering text in a field. Check that the new value is exposed.

## An open case: right state, no change event

Cases 11 and 12 are the same Android checkbox, with one difference. When ticked, case 11 also sends the "checked changed" event that Android's own checkbox sends. TalkBack said “checked” for case 11 and nothing for case 12, although both expose the right state.

[Android's documentation](https://developer.android.com/reference/android/view/accessibility/AccessibilityEvent#CONTENT_CHANGE_TYPE_CHECKED) says a view that changes its checked state should send the "checked changed" event (Android 16 and later). [WCAG success criterion 4.1.2](https://www.w3.org/TR/WCAG22/#name-role-value) asks that "notification of changes to these items is available to user agents, including assistive technologies". Case 12 sends only a click event. Whether a click alone meets that criterion is a matter of interpretation. The measured fact is that TalkBack stayed silent, on 17.0 and on 17.2, so case 12 is recorded as an open case, not as a fault.

## Limits

- The faults are planted. The numbers show what each way of testing can miss, not how often apps have these faults.
- "Heard" and "not heard" are one person's judgement. Case 4 is heard only if you compare the speech with the picture. The speech is in the full table so you can judge for yourself.
- One Android emulator (Android 17, TalkBack 17.0) and one iOS Simulator (iOS 27.2), run on 2026-12-23 and again on 2026-12-26 with the same result. On 2026-12-28 the samples were also run on a real iPhone 16e and a real Pixel 10 Pro XL. The iPhone matched the Simulator. The Pixel, and the emulator once updated to TalkBack 17.2, exposed the same properties and said a few lines differently ([details](../checks/cases/README.md#limits)). Other versions can speak differently.
- The automated checks are Google's Accessibility Test Framework 4.1.1 and Apple's `performAccessibilityAudit`. Each ran once per run, before any control was used. Other tools may find more.
- On iOS, speech at the moment of change wasn't tested, and the properties are read by the app itself.
- The samples use Android Views and UIKit. They weren't built in Compose, SwiftUI, Flutter or React Native.

## See also

- [Where name, role, state and value live on Android and iOS](name-role-state-map.md)
- [How to run the 15 samples](../checks/cases/README.md)
- [What six app toolkits say for 16 common controls](../checks/roles/README.md)
- [Earlier work on testing with screen readers](related-work.md)
