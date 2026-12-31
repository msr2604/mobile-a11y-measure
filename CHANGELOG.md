# Changelog

Each release is archived on Zenodo under the DOI in the README.

## Unreleased

- **Docs:** how TalkBack was updated to 17.2 on the emulator, so the comparison with 17.0 can be repeated ([roles](checks/roles/README.md#run-it)).
- **Docs:** two promises now say what the scripts do. Display settings go back to defaults, not to your own values. A run folder with no device file is a failed run.

## 0.7.0 (2026-12-28)

- **TalkBack 17.2 on the emulator:** the cases and the four Android roles apps run again with only TalkBack updated. An unchecked checkbox is now read as "not checked" in Compose, Flutter and React Native too, so the difference between toolkits seen on 17.0 is gone for checkboxes. This also settles what 0.6.0 left open: the TalkBack version is the cause. A React Native checkbox is still silent when ticked.
- **Roles figure:** compares the two TalkBack versions.

## 0.6.0 (2026-12-28)

- **Docs:** a one-page map of where name, role, state and value live on Android and iOS. READMEs shortened, and each screen-reader result now names the TalkBack version it belongs to.
- **Cases on real phones:** an iPhone 16e gave the same speech, properties and automated results as the Simulator. A Pixel 10 Pro XL gave the same properties and automated results as the emulator; with TalkBack 17.2 its speech differed in three places, among them "not checked" for checkboxes that TalkBack 17.0 left unsaid. The cause isn't isolated.
- **Cases:** a TalkBack walk without gestures (`WALK=focus`), for devices that can't be sent gestures. The script also saves the events each changing control sends, and `summarize.py --check` verifies the planted faults in any run.
- **Scripts:** the roles check now removes its apps from a real iPhone too. Results of the cases check are moved into the run folder only when the whole run worked.
- **Cases, for phone runs:** `summarize.py` writes `speech.md`, a readable table of what was said.
- **Citation files:** say what the 15 sample controls are.

## 0.5.0 (2026-12-26)

- **Roles:** checkbox state check: what each app exposes and what is said when it is ticked.
- **Cases:** 15 sample controls (10 with one planted fault, 4 correct, 1 open case), checked by listening, by reading exposed properties and by automated checks.
- **Roles:** every app run again on 2026-12-26; the checkbox state table is now generated; two of Apple's own apps added.
- **Roles, sample apps:** the UIKit checkbox now reports its value; Flutter's custom radio buttons follow Flutter's own radio; the toggle buttons use each toolkit's stock control where it has one; React Native's slider is one stop.
- **Fontscale:** iPhone text sizes at all 12 settings.
- **Docs:** "exposed" and "spoken" are kept apart: a state can be exposed correctly and still not be spoken.
- **Structure:** shared helpers moved into `lib/` (TalkBack driver, node reader, device details); every new run saves what it ran on; `tools/test.sh` runs every check CI runs.
- **Docs:** who the repo is for, limits, related work, and how to report a different result.

## 0.4.2 (2026-12-23)

Boxes check on a real iPhone 16e and a real Pixel 10 Pro XL. Flutter heading probe. Units rerun with a long paragraph.

## 0.4.1 (2026-12-17)

Jetpack Compose and SwiftUI added to the roles check: six like-for-like apps, tables built from the data.

## 0.4.0 (2026-12-17)

Flutter and React Native roles apps. Display Zoom reflow on a real iPhone.

## 0.3.0 (2026-12-17)

Roles check with TalkBack and VoiceOver. iOS system color contrast. Shared helpers in `lib/`, figures.

## 0.1.0 to 0.1.2 (2026-12-06)

Units check: CSS px against dp and points, on Android and iOS.
