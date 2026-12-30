# Validation

Checked on 30 December 2026 with Flutter 3.47.5 and Dart 3.13.4 on an Apple M4
with macOS 27.2.

| Check | Result |
| --- | --- |
| `dart format --set-exit-if-changed .` | Passed |
| `flutter analyze`, package and example | No issues |
| `flutter test` | 161 passed: 33 unit, 90 widget, 38 golden |
| Line coverage | 98.6% (2590 of 2626 lines) |
| `flutter test` in `example/` | 19 passed |
| Code in the README and guides | 15 blocks compile |
| Integration tests on macOS | 4 passed |
| [Frame times](performance.md) on macOS | No missed frames at 60 Hz |

| Platform | Release build | Run on a device |
| --- | --- | --- |
| macOS | Passed | Integration tests and frame times |
| Web | Passed | No |
| Android | Passed (APK) | No |
| iOS | Passed, without code signing | No |
| Windows | No, needs a Windows computer. Part of CI | No |
| Linux | No, needs a Linux computer. Part of CI | No |

## Not checked yet

- The CI workflow has not run.
- Phones and tablets: frame times, blur on slow devices, vibration.
- VoiceOver and TalkBack by a person. The tests check the semantics only.
- Khmer labels by a native reader. The tests check that they fit.
