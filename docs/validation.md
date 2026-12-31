# Validation

Checked on 31 December 2026 with Flutter 3.47.5 and Dart 3.13.4 on an Apple M4
with macOS 27.2.1.

| Check | Result |
| --- | --- |
| `dart format --set-exit-if-changed .` | Passed |
| `flutter analyze`, package and example | No issues |
| `flutter test` | 186 passed: 34 unit, 114 widget, 38 golden |
| Line coverage | 97.1% (2761 of 2843 lines) |
| `flutter test` in `example/` | 23 passed |
| Code in the README and guides | 15 blocks compile |
| Integration tests on the iOS 27.2 simulator | 4 passed |
| [Frame times](performance.md) on macOS | One frame of Liquid Glass over the 60 Hz budget |
| CI on `main` | All 9 jobs passed |

CI makes the release builds.

| Platform | Release build | Run |
| --- | --- | --- |
| macOS | Passed | Frame times, in profile mode |
| Web | Passed | No |
| Android | Passed (APK) | Opens on a phone, with Impeller on Vulkan |
| iOS | Passed, without code signing | Integration tests, on a simulator only |
| Windows | Passed | No |
| Linux | Passed | No |

The integration tests also passed on macOS on 30 December, before Liquid Glass
got its lens. They could not finish there again, because macOS stops drawing
windows that are covered.

## Not checked yet

- Phones and tablets: frame times, blur and the lens on slow devices, vibration.
- VoiceOver and TalkBack by a person. The tests check the semantics only.
- Khmer labels by a native reader. The tests check that they fit.
