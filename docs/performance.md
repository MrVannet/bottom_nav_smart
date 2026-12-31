# Performance

Measured on 31 December 2026. These numbers describe one fast computer. They say
nothing about phones, which still need to be measured.

| | |
| --- | --- |
| Device | Apple M4, macOS 27.2.1, 1920 × 1080 at 60 Hz |
| Build | Flutter 3.47.5, profile mode |
| What runs | The demo page of a style. Five selections, one every 550 ms |
| `slide` | A finger that slides along the Liquid Glass bar |

Times are in milliseconds. A frame at 60 Hz has 16.7 ms.

| Style | Frames | Build avg / 90% / worst | Raster avg / 90% / worst |
| --- | ---: | ---: | ---: |
| liquidGlass | 167 | 0.9 / 1.7 / 2.9 | 1.6 / 2.1 / 18.9 |
| slide | 236 | 1.1 / 1.9 / 2.5 | 1.6 / 2.7 / 4.2 |
| floating | 165 | 1.1 / 2.2 / 4.9 | 1.0 / 2.2 / 3.6 |
| pill | 167 | 0.6 / 0.7 / 4.4 | 0.6 / 0.8 / 2.4 |
| dynamicIsland | 167 | 0.6 / 0.8 / 1.8 | 0.5 / 0.6 / 2.3 |
| curved | 168 | 0.6 / 0.7 / 0.9 | 0.5 / 0.6 / 2.7 |
| notched | 167 | 0.7 / 1.0 / 1.9 | 0.9 / 1.5 / 2.6 |
| minimal | 168 | 0.5 / 0.7 / 1.0 | 0.6 / 0.7 / 2.1 |
| material3 | 167 | 0.5 / 0.7 / 1.2 | 0.4 / 0.5 / 0.8 |
| gradient | 166 | 0.6 / 0.9 / 1.3 | 0.7 / 1.1 / 1.6 |
| ecommerce | 166 | 0.7 / 1.4 / 1.7 | 0.7 / 1.6 / 1.9 |
| neon | 168 | 0.7 / 1.0 / 1.9 | 0.7 / 0.9 / 2.1 |
| morphing | 160 | 0.7 / 0.8 / 1.3 | 0.6 / 0.8 / 1.1 |
| custom | 160 | 0.6 / 0.7 / 1.4 | 0.4 / 0.5 / 0.7 |

Liquid Glass went over the 60 Hz budget with its slowest frame, 18.9 ms. An
earlier run had 14.3 ms there. This may be the first time that the lens is drawn,
which was not examined. No other row went over the budget.

Each row was measured once, in four runs of the app, so differences of a few
tenths mean nothing. The display runs at 60 Hz, so 120 Hz was not tested.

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
not valid. Add `--dart-define=STYLES=neon,pill` to measure only some styles, or `slide`.
Profile mode does not run on simulators.
