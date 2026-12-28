# Changelog

Each release is archived on Zenodo under the DOI in the README.

## Unreleased

- **Docs:** a one-page map of where name, role, state and value live on Android and iOS, and how to read them without source code.
- **Citation files:** say what the 15 sample controls are.
- **Cases:** the iOS side now runs on a real iPhone too. Run on an iPhone 16e on 2026-12-28, with the same speech, properties and automated results as the Simulator. The Android side runs on a real phone too, moving TalkBack's focus through the accessibility API. On a Pixel 10 Pro XL the properties and Google's check matched the emulator, and TalkBack 17.2 said "not checked" for the custom checkboxes where 17.0 did not. The script also saves the events each changing control sends.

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
