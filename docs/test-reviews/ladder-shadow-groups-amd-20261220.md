# Parked ladder-truck shadow attribution, AMD X3D

Clean game archive `833af9d9` and pinned Godot NG `a1e61e917`. The only script modification was in this cache project. X11/OpenGL Compatibility, safe render thread, CPUs 0-7,16-23, Performance preset, 130 m view, 75% 3D scale, bakery drive, 600 frames, frozen frame 150 at (-15.39306, -0.02, 2.686244), no adaptive graphics or radio. Diagnostic exit 0. No active source or engine pin changed.

The cached script grouped visible shadow-casting `LadderTruck` MeshInstance3D nodes by active material and toggled each group's `cast_shadow` off then restored, waiting for stable drawn-frame counters. All 23 groups restored exactly. Baseline was 13,325 visible draw calls and 736,762 shadow primitives. The grouped deltas sum to 1,090 visible draw calls and 39,568 shadow primitives across 1,085 meshes. An earlier whole-root experiment on a different clean main measured 1,092 shadow draw calls, so the two extra calls are not attributed here; the baselines and source revisions differ. The counter reports zero in the `RENDER_INFO_TYPE_SHADOW` draw slot even though visible draw count and shadow primitive count respond, so the visible draw delta is used as the shadow submission indicator.

| Material group | Meshes | Draw delta | Shadow primitive delta |
| --- | ---: | ---: | ---: |
| Brushed equipment metal | 341 | 341 | 6,476 |
| Graphite trim | 295 | 295 | 7,654 |
| Unnamed | 194 | 200 | 15,800 |
| Tire rubber | 62 | 62 | 3,144 |
| Rescue red enamel | 50 | 52 | 3,152 |
| All other groups | 143 | 140 | 3,342 |

The top three groups account for 836/1,090 draws and 29,930/39,568 shadow primitives. The source GLB has 938 direct mesh children, no skin and no animation; game setup adds the remaining details. The parked vehicle is stationary in this held view, but a playable ladder can move its apparatus. Earlier removal of every parked shadow gave no repeatable FPS improvement, an upper bound on the draw saving of a shape-preserving proxy in this view. This attribution does not measure FPS. A proxy and ABBA are not justified on these data. Any future candidate should first show that parked shadows limit frame time, then preserve near and far shadow images and moving-ladder behavior. Linux results cannot establish Windows performance.

Evidence: `bakery.log` and the cache-only `game/tools/station_frame_times.gd` in this directory. The first run (`run.log`) used the station view at x=-124.3932 and is excluded because the parked ladder truck made zero draw contribution there.
