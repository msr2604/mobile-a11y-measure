# Name, role and state: three draft tests for mobile apps

Mayuresh Raut, December 2026

These draft tests cover [WCAG 2.0 success criterion 4.1.2](https://www.w3.org/TR/WCAG20/#ensure-compat-rsv) (Name, Role, Value) for native Android and iOS apps.

"Exposed" means the app gives the information to assistive technology. Any tool that shows a control's accessibility properties can check it. A screen reader helps confirm it.

The examples come from small test apps I built. What the screen reader said is in quotes, without usage hints and list positions.

## Test 1. Control name

### Identify content

Controls a person can operate, such as buttons, checkboxes, sliders and text fields.

### Test instructions

1. Check that the control itself exposes a name. Text next to it doesn't count unless it is linked to the control.
2. Check that the name describes the control's purpose.
3. If the name changes with use, check that the new name is correct.

If any check fails, the test fails.

### Examples: a brightness slider

- **Pass** (iOS, UIKit): “Brightness 60% adjustable”
- **Fail** (Android, Jetpack Compose): “0.6. Slider”, then “Brightness” as a separate stop. The slider itself exposes no name.

## Test 2. Control role

### Identify content

The same controls as in Test 1, including custom ones.

### Test instructions

1. Check that the control exposes a role, or the closest one the platform offers. For example, iOS has no built-in radio button role.
2. Check that the role matches what the control does.

If any check fails, the test fails.

### Examples: a "Terms of use" link

- **Pass** (Android, React Native): “Terms of use. Link”
- **Fail** (Android, Flutter, link marked without its address): “Terms of use. Button”. It is exposed as a button.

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
- **Fail, steps 1 and 2** (iOS, custom UIKit checkbox): “Email updates Switch button”, ticked or not. The tick shows on screen, but no state is exposed.
- **Fail, step 3** (Android, custom React Native checkbox): the new state is exposed, but I saw no change event from the app, and TalkBack says nothing when the box is ticked.

### An open question

On Android, I built the same checkbox in four toolkits. All four expose that it is not checked. When you move to the checkbox, TalkBack 17 says so in only one of them. Should a state that is exposed but not spoken pass, pass with a note, or fail?

## Limits

- I used one Android emulator (Android 17, TalkBack 17.0) and one iPhone simulator (iOS 27.2). Most results come from one walk per app. The unticked UIKit checkbox sounded the same on a real iPhone.
- I tested state changes on the checkbox only. On iOS I didn't test step 3.
- Custom controls can be built in other ways, with other results.

## Test apps and results

- [Test apps and how to run them](../checks/roles/README.md)
- [What TalkBack said for every control](../results/roles/2026-12-18/talkback.md)
- [What VoiceOver said for every control](../results/roles/2026-12-18/voiceover.md)
- [What happens when the checkbox is ticked](../results/roles/2026-12-23/state.md)
