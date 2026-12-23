# Name, role and state: three draft tests for mobile apps

Mayuresh Raut, December 2026

These draft tests cover [WCAG 2.0 success criterion 4.1.2](https://www.w3.org/TR/WCAG20/#ensure-compat-rsv) (Name, Role, Value) for native Android and iOS apps.

"Exposed" means the app gives the information to assistive technology. Any tool that shows a control's accessibility properties can check it. A screen reader helps confirm it.

The examples come from small test apps I built. A control means the element a screen reader stops on, together with the smaller elements inside it. What the screen reader said is in quotes, without usage hints and list positions.

## Test 1. Control name

### Identify content

Controls a person can operate, such as buttons, checkboxes, sliders and text fields.

### Test instructions

1. Check that the control exposes a name. The name may sit on an element inside the control, or on a label linked to it. Text that is only nearby doesn't count.
2. Check that the name describes the control's purpose.
3. If the name changes with use, check that the new name is correct.

If any check fails, the test fails.

### Examples: a brightness slider

- **Pass** (iOS, UIKit): “Brightness 60% adjustable”
- **Not a clear fail** (Android, Jetpack Compose): “0.6. Slider”, then “Brightness” as a separate stop. The name is exposed, but on a second element in the same place. Part of this comes from how I built the test app.

## Test 2. Control role

### Identify content

The same controls as in Test 1, including custom ones.

### Test instructions

1. Check that the control exposes a role, or the closest one the platform offers. For example, iOS has no built-in radio button role.
2. Check that the role matches what the control does.

If any check fails, the test fails.

### Examples: a "Terms of use" link

- **Pass** (Android, React Native): “Terms of use. Link”
- **Needs a ruling** (Android, Flutter, link marked without its address): “Terms of use. Button”. Flutter exposes a link with no address as a button on purpose.

The same Flutter code gave “Terms of use Link” on iOS, so each platform needs its own test.

## Test 3. Control state

### Identify content

Controls that can be checked, selected, switched on, expanded or disabled.

### Test instructions

1. Check that the current state is exposed and correct. Test both states, because "off" is the one that tends to go missing.
2. Change the state. Check that the new state is exposed and correct.
3. Check that assistive technology is told about the change when it happens. Success criterion 4.1.2 asks for this too.

If any check fails, the test fails.

### Examples: an "Email updates" checkbox

- **Pass, steps 1 and 2** (iOS, SwiftUI): “Email updates Switch button off”, then “Email updates Switch button on” after it is ticked.
- **Pass, all steps** (Android Views): “not checked. Email updates. Check box”, then “checked” at the moment it is ticked.
- **Fail, steps 1 and 2** (iOS, custom UIKit checkbox, built to fail): “Email updates Switch button”, ticked or not. The tick shows on screen, but no state is exposed.
- **Not determined, step 3** (Android, custom React Native checkbox): the new state is exposed, but TalkBack says nothing when the box is ticked. That alone doesn't show whether the app or TalkBack is the cause.

### An open question

On Android, I built the same checkbox in four toolkits. All four expose that it is not checked. When you move to the checkbox, TalkBack 17 says so in only one of them. The success criterion asks for the state to be exposed, so I would pass all four and note the silence. How should a test record that note?

## Limits

- I used one Android emulator (Android 17, TalkBack 17.0) and one iPhone simulator (iOS 27.2). Most results come from one walk per app. The unticked UIKit checkbox sounded the same on a real iPhone.
- I tested state changes on the checkbox only. On iOS I didn't test step 3.
- Custom controls can be built in other ways, with other results.

## Corrections

An earlier version of this page, also from 23 December 2026, called the Compose slider, the Flutter link and the React Native checkbox failures. The evidence doesn't support that, so they are now described as above.

## Test apps and results

- [Test apps and how to run them](../checks/roles/README.md)
- [What TalkBack said for every control](../results/roles/2026-12-18/talkback.md)
- [What VoiceOver said for every control](../results/roles/2026-12-18/voiceover.md)
- [What happens when the checkbox is ticked](../results/roles/2026-12-23/state.md)
