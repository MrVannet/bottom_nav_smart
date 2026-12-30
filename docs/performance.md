# Performance

Measured on 30 December 2026. These numbers describe one fast computer. They say
nothing about phones, which still need to be measured.

| | |
| --- | --- |
| Device | Apple M4, macOS 27.2, 1920 × 1080 at 60 Hz |
| Build | Flutter 3.47.5, profile mode |
| What runs | The demo page of a style. Five selections, one every 550 ms |

Times are in milliseconds. A frame at 60 Hz has 16.7 ms.

| Style | Frames | Build avg / 90% / worst | Raster avg / 90% / worst |
| --- | ---: | ---: | ---: |
| liquidGlass | 165 | 1.5 / 2.3 / 5.1 | 1.9 / 2.5 / 5.2 |
| floating | 161 | 1.0 / 1.7 / 2.9 | 0.8 / 1.1 / 4.1 |
| pill | 163 | 1.2 / 2.4 / 2.9 | 1.2 / 2.4 / 2.9 |
| dynamicIsland | 171 | 1.1 / 1.9 / 2.8 | 1.0 / 1.4 / 2.3 |
| curved | 172 | 1.2 / 2.0 / 2.5 | 1.2 / 1.8 / 4.2 |
| notched | 163 | 1.3 / 2.1 / 4.5 | 1.5 / 2.5 / 3.4 |
| minimal | 173 | 1.0 / 1.6 / 2.2 | 1.1 / 1.6 / 3.6 |
| material3 | 162 | 1.0 / 1.7 / 2.1 | 0.8 / 1.3 / 1.6 |
| gradient | 165 | 1.1 / 1.9 / 2.4 | 1.2 / 1.9 / 3.6 |
| ecommerce | 171 | 0.9 / 1.5 / 2.2 | 0.7 / 1.2 / 2.7 |
| neon | 164 | 1.3 / 2.2 / 4.5 | 1.5 / 2.7 / 4.5 |
| morphing | 169 | 1.1 / 1.9 / 2.3 | 1.1 / 1.6 / 2.0 |
| custom | 165 | 1.3 / 1.8 / 2.2 | 1.0 / 1.3 / 1.7 |

No frame missed the 60 Hz budget. Each style was measured once, in three runs of
the app, so differences of a few tenths mean nothing. The display runs at 60 Hz,
so 120 Hz was not tested.

## Measure again

In `example/`, with the device connected:

```bash
flutter drive --profile \
  --driver test_driver/performance_driver.dart \
  --target integration_test/performance_test.dart \
  -d <device>
```

The table is written to `build/performance.md`. Keep the window visible on a
desktop: a covered window gets fewer frames, and the table marks such rows as
not valid. Add `--dart-define=STYLES=neon,pill` to measure only some styles.
Profile mode does not run on simulators.
