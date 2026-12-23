# Testing name, role, state and value in mobile apps

Mayuresh Raut, December 2026

Three common ways to test an app can disagree about the same control: listening to a screen reader, reading the properties the app exposes, and running an automated check. I built 15 small sample controls for both Android and iOS, then checked each one all three ways.

**A checkbox built the wrong way can sound better than one built correctly.** On Android, a custom checkbox with its state typed into its name said “Email updates, not checked. Check box”. A custom checkbox that exposes its state correctly said only “Email updates. Check box”. (Android's own checkbox does say “not checked”.)

## Results

Four controls are correct. Ten have one planted fault each, and one needs a ruling on Android.

| How the 10 faults were checked | Android | iOS |
|---|---|---|
| Listening: heard on reaching the control | 4 | 4 |
| Listening: heard only after using the control | 4 | 2 |
| Listening: not heard | 2 | 3 |
| Listening: not tested | 0 | 1 |
| Automated check: error | 2 | 2 |
| Automated check: warning only | 2 | 0 |
| Automated check: nothing reported | 6 | 8 |

Inspecting the exposed properties, before and after using the control, shows all ten. That is how the faults were defined, so it isn't a score.

The two faults that neither screen reader gave away:

- **A role typed into the name.** Text with the word "button" in its name said “Sign out, button”. A real button said “Delete. Button”.
- **A state typed into the name.** It kept up with every change, so it sounded right each time.

Both count as faults here because the role and state aren't exposed as a role and a state. If you accept words in the name instead, they aren't faults.

[The full table](../results/cases/2026-12-23/cases.md) shows what each control exposes and what was said.

## Test steps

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
3. With the screen reader on the control, change it. Note whether the change is spoken. If it isn't, see the open question below.

### Value

1. Check that the value is exposed and correct.
2. Change the value through the accessibility action for that kind of control, such as adjust for a slider or entering text in a field. Check that the new value is exposed.

## The case that needs a ruling

Cases 11 and 12 are the same Android checkbox, with one difference. When ticked, case 11 also sends the "checked changed" event that Android's own checkbox sends. TalkBack said “checked” for case 11 and nothing for case 12, although both expose the right state.

[WCAG 2.0 success criterion 4.1.2](https://www.w3.org/TR/WCAG20/#ensure-compat-rsv) says "notification of changes to these items is available". Case 12 still sends a click event. Is that enough?

## Limits

- The faults are planted. The numbers show what each method can miss, not how often apps have these faults.
- "Heard" and "not heard" are my judgement. Case 4 is heard only if you compare the speech with the picture. The speech is in the full table so you can judge for yourself.
- I used one Android emulator (Android 17, TalkBack 17.0) and one iPhone simulator (iOS 27.2), with one recorded run of each. Other versions can speak differently.
- The automated checks are Google's Accessibility Test Framework 4.1.1 and Apple's `performAccessibilityAudit`. Each ran once, before any control was used. Other tools may find more.
- On iOS, I didn't test speech at the moment of change.
- The samples use Android Views and UIKit. I didn't build them in Compose, SwiftUI, Flutter or React Native.

## Try it

- [How to run the 15 samples](../checks/cases/README.md)
- [What six app toolkits say for 16 common controls](../checks/roles/README.md)

An earlier version of this page, also from 23 December 2026, called a Compose slider, a Flutter link and a React Native checkbox failures. The evidence didn't support that, so those examples are gone.
