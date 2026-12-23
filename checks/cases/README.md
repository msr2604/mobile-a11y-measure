# 🧪 Test cases: 15 controls, checked three ways

**Question:** if a control has one known fault, which way of testing finds it: listening, reading the exposed properties, or an automated check?

Results and test steps: **[Testing name, role, state and value in mobile apps](../../docs/name-role-state-tests.md)** · [full table](../../results/cases/2026-12-23/cases.md)

The cases, with expected results and reasons, are in [`cases.json`](cases.json). The Android and iOS apps show the same 15 controls in the same order. Cases 11 and 12 differ only on Android.

## Run it

```bash
checks/cases/android.sh results/cases/$(date -u +%F)
checks/cases/ios.sh     results/cases/$(date -u +%F)
python3 checks/cases/summarize.py results/cases/$(date -u +%F)   # makes cases.md
```

`summarize.py` also checks that each control really has its planted fault, and stops if one doesn't.

| Way of testing | Android | iOS |
|---|---|---|
| Listening | TalkBack, through [mweb-talkover](https://github.com/msr2604/mweb-talkover) | VoiceOver, through a UI test |
| Exposed properties | [`Nodes.java`](../roles/android-nodes/Nodes.java), from outside the app | the app reads its own controls |
| Automated | Google's Accessibility Test Framework 4.1.1, inside the app | Apple's `performAccessibilityAudit` |

You need the same tools as for the [roles check](../roles/README.md#run-it).

## Good to know

- Inspecting without source code: `adb shell uiautomator dump` lists each Android control's class, name and checked state. The run saves it as `android-uiautomator.xml`.
- iOS adds the button role by itself to a label with a tap gesture. The "no role" cases handle touches directly, so that they have no role.
- iOS gives its own named pictures an accessibility label. The icon cases draw their picture, so that the "no name" case has no name.
- Google's check also warned that several checkboxes share a name. That comes from the test screen, so the table leaves it out.
