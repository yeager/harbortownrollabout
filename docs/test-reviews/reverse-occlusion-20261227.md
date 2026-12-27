# Reverse camera occlusion

Baseline 34eb9616, pinned Godot NG 26443087b. The main viewport used building occlusion by default on desktop Compatibility while the 320 × 108 dashboard feed rendered without it. The rear lens now follows the same graphics choice, with a separate inside-building check at the lens whenever its pose changes. The main view retains its own guard.

## Rear viewport

Linux Xvfb, Mesa llvmpipe with ten workers, CPU affinity 0–7 and 16–23. Fresh XDG directories, seeded Mesa cache, seed 74 and fixed traffic paint. Daylight pickup cockpit with speed set to −1 m/s to enable the reversing monitor. Scripted positions replace vehicle motion while simulation is held. A disables rear occlusion, B uses the new behavior. Front rendering disabled during this isolation check.

The vehicle faces west on z = 2.35 m. Move east from x = −510 m by 0.35 m per sample for 27 samples after nine settling draws. Repeated ABBA BAAB, first with capture, then without readback for timing. All 216 captured rear images matched the corresponding reference frame pixel for pixel.

| Mode | Block times in µs | Rear visible draws per block | Median block time per frame |
| --- | --- | --- | ---: |
| A | 885712, 772307, 759220, 769701 | 94436, 93709, 92966, 92668 | 28.56 ms |
| B | 651379, 648276, 657679, 671461 | 63668, 63442, 62707, 61978 | 24.24 ms |

## Both cameras and HUD

The full 960 × 600 cockpit sweep used x = −507 m plus 0.10 m per sample, 130 m front view distance, nine settling frames and 27 measured frames. Warmed both modes before ABBA BAAB. Saved the final image outside each timed interval. All ten endpoint PNGs including warmups were identical. The right HUD overlaps the monitor in both modes at this size.

| Mode | Block times in µs | Rear visible draws per block | Median block time per frame |
| --- | --- | --- | ---: |
| A | 1797871, 1879896, 1796942, 1792355 | 90852, 89088, 88555, 87665 | 66.57 ms |
| B | 1711272, 1709340, 1736050, 1738850 | 61451, 61169, 58299, 58120 | 63.84 ms |

Times span submission to post-draw, excluding scripted repositioning. The result is specific to reversing near the western clinic on Linux software rendering. Live driving, physical GPU and Windows performance remain unverified.

The rendered traffic_camera_range test passed with graphics toggles, independent rear lens entry and exit, pause, quit dialog, looking away and resuming. Headless building_occlusion and graphics_quality passed.

## Pickup cockpit controls

The pickup cockpit now stacks the headlight flash, horn and exit buttons above the pedal panel. The layout stays in place through gear changes and resets on leaving the cockpit. The pedal panel and hit test share the same offset.

On pinned Godot NG 26443087b the rendered traffic_camera_range test projected the four monitor corners into HUD coordinates at 960 × 600, 1280 × 720, 800 × 600 and 1600 × 720 with regular and large text. All three buttons cleared the monitor in the forward-facing cockpit, stayed above the pedals and avoided the keyboard footer. The header test passed 87 observations and the headless tablet controls test passed. The checks cover the default cockpit angle. Free look can move the 3D screen behind the fixed controls.
