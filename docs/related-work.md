# Related work

This repo measures what phones and screen readers do. It doesn't replace guidance or testing tools. These are the closest sources found, and how the checks here relate to them.

## Guidance

| Source | What it says | Related check |
|---|---|---|
| [WCAG2ICT](https://www.w3.org/TR/wcag2ict-22/) (W3C Group Note, 2025) | How WCAG applies to software. Standard platform controls usually meet SC 4.1.2. Text that is already large may not grow to 200% (SC 1.4.4). | [roles](../checks/roles/), [fontscale](../checks/fontscale/) |
| [WCAG2Mobile](https://www.w3.org/TR/wcag2mobile-22/) (W3C draft note, 2025) | How WCAG applies to mobile apps. For "CSS pixel" outside the web it points to WCAG2ICT. | [units](../checks/units/), [boxes](../checks/boxes/) |
| [Android 14: non-linear font scaling](https://developer.android.com/about/versions/14/features#non-linear-font-scaling) | Large text scales less than small text. | [fontscale](../checks/fontscale/) |
| [Apple's typography guidelines](https://developer.apple.com/design/human-interface-guidelines/typography) | The size of every text style at every Dynamic Type setting. | [fontscale](../checks/fontscale/) |
| [MagentaA11y native criteria](https://www.magentaa11y.com/) and [Appt](https://appt.org/en/docs) | What each control should expose and say, with code samples for most toolkits. | [roles](../checks/roles/) |

## Studies and tools

| Work | What it found | Related check |
|---|---|---|
| Mascetti, Ducci, Cantù, Pecis, Ahmetovic. [Developing Accessible Mobile Applications with Cross-Platform Development Frameworks](https://doi.org/10.1145/3441852.3476469). ASSETS '21 | React Native and Xamarin wrap only part of the screen-reader APIs that Android and iOS share. | [roles](../checks/roles/) |
| Perinello, Gaggi. [Accessibility of Mobile User Interfaces using Flutter and React Native](https://doi.org/10.1109/CCNC51664.2024.10454681). IEEE CCNC 2024 | How Flutter and React Native apps work with TalkBack and VoiceOver, tested by hand. | [roles](../checks/roles/) |
| Darvishy. [Verifying screen reader accessibility of apps developed using Google Flutter](https://doi.org/10.54941/ahfe1001641). AHFE 2022 | Flutter's semantics alone left some elements out of reach for six screen-reader users. | [roles](../checks/roles/) |
| Appt. [Native versus cross-platform frameworks to develop accessible apps](https://appt.org/en/articles/native-versus-cross-frameworks-accessible-apps) | Compares how well each framework supports ten accessibility features. | [roles](../checks/roles/) |
| Salehnamadi et al. [Latte](https://doi.org/10.1145/3411764.3445455), CHI '21, and [Groundhog](https://doi.org/10.1145/3551349.3556905), ASE '22 | Driving an app through TalkBack or Switch Access finds problems that rule-based scanners miss. | [cases](../checks/cases/) |
| Zhong, Chen, Chen, Fogarty, Wobbrock. [ScreenAudit](https://doi.org/10.1145/3706598.3713797). CHI 2025 | Screen-reader transcripts, read by a language model, found more errors than a common checker. | [cases](../checks/cases/) |
| [Accessibility Test Framework for Android](https://github.com/google/Accessibility-Test-Framework-for-Android) (Google) | The automated checks the cases check runs on Android. | [cases](../checks/cases/) |

## What this repo adds

- **Word-for-word speech** for the same 16 controls in six toolkits, with the screen reader, OS and toolkit version of each run.
- **Sample controls with known faults**, checked three ways.
- **Scripts and raw files**, so each number can be made again or checked on another device.

No published comparison of what TalkBack and VoiceOver say across these six toolkits was found (December 2026). If you know one, please open an issue so it can be listed here.
