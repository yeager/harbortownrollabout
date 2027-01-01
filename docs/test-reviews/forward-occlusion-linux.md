# Forward+ building occlusion on Linux

The December renderer comparison used 22 occluders and changed shadow settings between renderers. This comparison keeps Vulkan Forward+ throughout. It switches the main viewport between drawing through buildings and using the existing conservative occluders. The police station wall remains specific to Linux Compatibility by default.

## Reproduction

Use fresh absolute XDG data, cache and config paths per run. Linux, integrated Radeon on Ryzen 9 9950X3D, Mesa 26.2.4, Godot NG 26443087b, 960 × 760, scale 1, 220 m view, adaptive resolution disabled. Run the following in a focused window. Add `--night --flip` for the second run. For a held-camera check add `--held`.

```sh
godot-4.8 --display-driver wayland --audio-driver Dummy --rendering-method forward_plus \
  --resolution 960x760 --windowed --disable-vsync --fixed-fps 60 \
  --script res://tools/police_station_profile.gd -- --building-occluders --city-occlusion
```

The local Weston kiosk has no input seat, so the first focus-gated pilot stopped. The diagnostic daylight run logged focus and verified unpaused playback, resolution and the requested culling state. The profile's `--no-seat` option permits a consistently unfocused Wayland window for this case. It retains the focus-change check. Do not mix these measurements with focused player logs.

At each site replay the same 48 poses of the ambulance, camera, wheels, traffic and pedestrians. The first pair captures frames 19, 31 and 47. For each of eight subsequent blocks discard 16 settling frames and average the remaining 32 without image readbacks. Compare the medians of four block means per state. Day uses off/on/on/off then on/off/off/on. Night reverses that order. Values below are off → on. The last column is the change in wall time.

| Route step | Wall ms | Viewport GPU ms | Viewport CPU ms | Draws | Primitives | Change |
|---|---:|---:|---:|---:|---:|---:|
| day 330 | 86.71 → 78.39 | 29.56 → 26.93 | 55.29 → 47.68 | 19,231 → 15,544 | 2,587,706 → 2,021,524 | -9.6% |
| day 600 | 55.66 → 51.92 | 28.85 → 26.64 | 33.20 → 28.22 | 12,599 → 9,565 | 2,538,538 → 1,957,628 | -6.7% |
| day 900 | 41.37 → 37.32 | 28.81 → 29.17 | 18.81 → 16.66 | 7,718 → 5,765 | 2,336,242 → 2,066,849 | -9.8% |
| night 330 | 130.19 → 119.02 | 37.32 → 35.09 | 84.31 → 74.02 | 29,713 → 26,047 | 4,007,360 → 3,443,988 | -8.6% |
| night 600 | 83.30 → 70.49 | 38.11 → 35.20 | 47.70 → 37.05 | 16,042 → 13,006 | 4,383,358 → 3,800,535 | -15.4% |
| night 900 | 55.41 → 63.98 | 41.59 → 41.92 | 19.48 → 27.90 | 10,234 → 8,283 | 4,088,520 → 3,819,332 | +15.5% |

Both replays produced the same transform digest `3b53f00d517f13abbdc71d4ba7bf8e64e4cae03116bb1e30ec6c3b690b9754bf`. The unmodified game's forced-on Forward+ run registered 153 occluders. The 159 in the headless structural test includes five test-only mall panels and the police wall. The night process stopped responding after the last measurement and digest. It was terminated after all captures were saved.

## Image checks

Compare all nine image pairs per run with OpenCV at full resolution, without masks. The sheets show the first block at each pose and the maximum absolute RGB channel difference amplified five times. The first block used occlusion during daylight and no occlusion at night.

![Daytime route and amplified differences](../verification/forward-occlusion-day.jpg)
![Midnight route and amplified differences](../verification/forward-occlusion-night.jpg)

The two strongest changes at step 330 cover 12 and 11 pixels in a 6 × 7 region in an approaching van's windshield. They follow capture order even when culling order reverses. Occupants have a 65 m visibility range with a 4 m margin. No missing street, facade or light pool was apparent. Across the other seven pairs per run the maximum difference was ten levels by day and eight by night.

## Repeat at night

Step 900 was 15.5% slower in the short midnight sample despite fewer draws. Retest the proposed Linux default without forcing occlusion. Keep the same route, hold the three cameras from step 330, advance through step 600 without measuring it and repeat step 900 with the original 18-block station schedule. This reverses the earlier night order and doubles the number of measured blocks. The transform digest matched again. The first three held views each returned five byte-identical PNGs across off/off/on/on/off. The windshield difference did not persist at rest.

The longer repeat measured 75.87 → 65.64 ms wall, 43.90 → 42.26 ms GPU and 37.21 → 30.28 ms CPU at step 900. Draws fell from 10,233 to 8,283 per frame. The timing reversal and wide spread preclude a reliable speed claim for this segment. The reverse-camera scenario ran concurrently during setup and exited before the timed blocks.

The default changes only on Linux desktop Forward+. Geometry submission fell in every comparison, and the first two segments showed lower median frame time both day and night. These short replays exclude live simulation and user input. They cannot establish citywide FPS, cold-start behavior or performance on Windows and macOS. Explicit Off and On remain available.

## Settings and rear camera

The graphical graphics quality scenario passed without any occlusion flags on both Linux renderers. Startup registered 153 occluders in Forward+ and 154 in Compatibility. Both had 98 generic boxes. The settings test now checks the current box count and verifies default, explicit Off, explicit On, reuse, persistence and reset. The headless settings, building occlusion and solid core clearance scenarios passed.

The first reverse-camera run reached the layout test, where a resize under Weston's kiosk shell triggered a Wayland protocol error and a Godot crash. Rerunning the unmodified scenario in a resizable Weston desktop shell passed independent rear-camera clearance, return to live video and all five layout sizes at both text sizes. The kiosk resize issue remains unresolved.
