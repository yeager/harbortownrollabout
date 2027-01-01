# Police station approach on Radeon

The [earlier software-rendered trial](station-drive-draws-20261227.md#police-station-and-estate-taxi) left a box inside the opaque station walls behind a command-line switch. Retest on hardware with the full camera range and the local fleet. The box spans 12.6 × 8.16 × 7.54 m and ends before the recessed entrance. No visual mesh, texture or collision changed.

## Reproduction

Baseline e980a945, Linux, Ryzen 9 9950X3D integrated Radeon, Mesa 26.2.4, Godot NG 26443087b. Use a private 960 × 760 Weston headless GL output with rootful Xwayland, fresh absolute XDG data, cache and config directories for each process, and the same warmed Mesa shader cache. Run sequentially, with `--flip` appended to the second command.

```sh
HARBORTOWN_VEHICLE_BODIES="$PWD/vehicle_bodies" taskset -c 0-7,16-23 godot-4.8 \
  --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 960x760 --windowed --disable-vsync --fixed-fps 60 \
  --script res://tools/police_station_profile.gd -- --police-occluder
```

Record the road ID 0 ambulance route at noon with seed 74 and local bodies enabled. The last 48 transforms ending at each numbered step include the player, wheels, camera, road traffic, tram road cars and pedestrians. Replay in the same scene with the camera guard running. Other simulation stays frozen at the end of each window. The route covers three stretches between X −64.90 and −41.71 m. Both runs used scale 1.0, a 220 m far plane and the same transform digest beginning `5803620f0dc6`.

The first two blocks per window capture images. Exclude both from timing. Each of the next 16 balanced blocks discards 16 frames and measures 32, giving 768 measured frames per condition per process. Report the mean and median of [block averages](police-station-radeon.csv). GPU and CPU values are viewport timers and can overlap. Wall time includes applying the transforms and waiting for frame completion.

## Hardware results

All pairs show disabled → enabled. Times are milliseconds per frame.

| Order | End step | Mean draws | Mean wall | Median wall | Mean GPU | Mean CPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Forward | 330 | 14956.97 → 13584.84 | 30.68 → 31.18 | 32.99 → 30.59 | 23.78 → 23.52 | 24.18 → 24.42 |
| Forward | 390 | 12812.63 → 12087.13 | 29.69 → 25.60 | 30.64 → 27.98 | 22.11 → 19.22 | 23.00 → 19.15 |
| Forward | 450 | 12365.21 → 12106.84 | 24.02 → 22.24 | 25.87 → 25.05 | 19.71 → 19.19 | 17.77 → 15.99 |
| Forward | All | 13378.27 → 12592.94 | 28.13 → 26.34 | 29.25 → 27.45 | 21.87 → 20.64 | 21.65 → 19.85 |
| Reverse | 330 | 14951.88 → 13593.08 | 29.79 → 28.69 | 31.29 → 31.21 | 23.51 → 21.43 | 24.49 → 22.23 |
| Reverse | 390 | 12817.62 → 12082.97 | 25.44 → 22.17 | 26.97 → 25.39 | 19.89 → 17.66 | 19.71 → 16.37 |
| Reverse | 450 | 12366.20 → 12104.52 | 26.64 → 25.18 | 27.12 → 25.86 | 21.44 → 20.56 | 19.63 → 18.67 |
| Reverse | All | 13378.57 → 12593.52 | 27.29 → 25.35 | 27.70 → 26.01 | 21.61 → 19.89 | 21.28 → 19.09 |

Mean frame time fell by 6.4% and 7.1% across these windows. The reciprocal of the means rose from 35.6 to 38.0 and 36.6 to 39.4 frames per second. The first stretch in the forward run took 0.50 ms longer on average. Background load varied, so the exact percentage is uncertain. Both orders reduced median block time in each stretch and removed about 785 draws and 110,000 primitives per frame overall. These are Linux rendering replays. They do not measure a full simulation or establish a Windows result.

## Image checks

- In a preliminary run with stock vehicles, all 18 opposite-mode images matched exactly at the same replay block and frame across processes. Comparing consecutive blocks instead changed up to four pixels, including the distant compact car driver. The differences followed replay order when the modes were reversed.
- With local bodies enabled, 17–30 pixels out of 729,600 differed per moving comparison. Inspect [the approach](../verification/station-wall-radeon.jpg) with the box off, on and the amplified RGB difference, from left to right. The left side of the street, including the police station, stayed unchanged.
- For a control run append `--held`. Revisit the same nine positions, wait 20 rendered frames per image and capture off, off, on, on, off. Unchanged settings varied by 17–27 pixels and adjacent toggles by 19–27 pixels. Both show sparse variation on the ambulance and vehicles across the road. Two pixels on the ambulance in one pose changed on both transitions and returned to their initial values. The cause of the variation is unresolved. No missing vehicle, building, or visible gap was apparent.
- Run `tests/building_occlusion.gd` with `-- --police-views` in desktop Linux Compatibility, fresh profile and stock vehicles. All 42 station views including the entrance, sides and three night positions matched exactly with the wall off, on and restored. Draw totals were 187,449, 134,011 and 187,014 respectively. Counts varied slightly after restoration.
- Headless building tests checked the facade triangles, brick material, core registration and the default, explicit enable and disable paths. The solid core test passed rotated bounds, near-plane clearance and bypass checks.

Use this wall by default with building occlusion on Linux Compatibility. Other renderers and systems retain the explicit `--police-occluder` switch. Use `--no-police-occluder` to omit the box entirely.
