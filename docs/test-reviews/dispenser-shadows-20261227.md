# Station dispenser geometry review

At d80f12a6, the [Station draw inventory](current-main-station-root-screen-20261227.md) suggested testing the two dispensers contributing 365 shadow calls each. Both trials were isolated scripts on AMD Linux. The existing [opt-in instancing experiment](static-instancing-20261212.md) stayed off.

## Appearance

First combine just the fixed steel and rubber cylinder children of each nozzle holder by shared material, leaving the movable assemblies, hoses, grips and labels separate. This yields 48 meshes from 480. Local triplanar texture coordinates change when the cylinders move into holder space. At 960 × 600 the first daylight nozzle close-up had 4,806 pixels with a channel difference above ten and a peak of 115. The baseline image restored exactly. Reject before timing.

Next retain the visible materials and merge only single-surface opaque backface-culled standard mesh casters with normals. Bake their indexed triangles and normals in dispenser space into one shadow-only surface per pump. Disable casting on the 365 contributing originals per pump. Capture original, combined and restored views from three camera offsets per dispenser at noon and midnight. All 24 original images restored exactly. At most three pixels per view changed by more than ten channel levels, peak 26. Some restored geometry counters differed, so use these views only for appearance.

## Guarded held view

Use pinned NG 26443087b with GL Compatibility, safe render thread, fixed 60 Hz simulation, 960 × 600, vsync off and fresh XDG paths per order. Use the same Weston and CPU setup as the [district comparison](sickla-menu-overdraw.md). Hold tools/station_frame_times.gd at frame 90 with the following options.

```
--drive --performance-settings --no-adaptive-graphics --view-130 --short-sun-shadows --scale-3d-75 --frames=180 --no-radio --fixed-traffic-paint --dry-night --require-focus
```

Both runs reached ambulance position (-132.7263, -0.02, 2.65729). Warm both modes once, discard 20 settling frames per pass and time 90 focused post-draw intervals per pass. The 30-second preflight and 40-second live PID checks passed for both orders. Measurement lasted 3.97 and 3.67 seconds. The first reporting script indexed a 90-frame row as if it held 480 after the game exited successfully. Recompute both series from the saved 90-frame arrays and verify every pass against focus, order and geometry counters.

| Order with A original and B combined | FPS by pass | Raw folder under ~/.cache/ht-udde |
| --- | --- | --- |
| A B B A | 122.22, 121.49, 119.19, 118.15 | drive.O4mA |
| B A A B | 131.98, 136.39, 135.01, 121.69 | drive.yY9E |

A always submitted 6,977 draws and 519,274 primitives. B submitted 6,249 and 521,530. Each mode reproduced its own image exactly within each series. One pixel differed by more than ten levels between modes, peak 11. Across 360 frames per mode, pooled throughput fell from 127.45 to 123.40 FPS. Median frame time rose from 7.814 to 8.054 ms, p95 from 9.306 to 9.822 ms and p99 from 9.483 to 11.339 ms. Reject the combined caster. The short held view gives no driving or Windows estimate.
