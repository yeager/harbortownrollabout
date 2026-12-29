# Northwest clinic apartment

The [earlier eastern approach](clinic-east.md) at x = −407 did not establish a benefit for this building. The new comparison isolates the view across the road from the apartment at (−468, 0, −24). The same opaque shell and 18 cm inset used by the other three apartments are available when building occlusion is enabled.

## Coverage

Pinned Godot NG 26443087b on Linux, Compatibility, Xvfb, 900 × 720, llvmpipe with eight workers. Run tests/building_occlusion.gd with --west-north-views after the argument separator. All 42 images matched exactly with the northwest core off, on and off again. Total draws were 54,114, 30,743 and 54,463. The camera guard disabled culling inside the building. The headless scenario checked 127 occluders and all four default apartment positions. The stockholm_occlusion_core scenario checked four variants at three rotations.

## Camera paths

Use the same paused daylight setup and camera, 55° vertical FOV, 95 m far plane, uncapped. At height 3 m sweep x from −488 in 32 steps of 1.25 m. Path 0 at z = −13 aims at (lerp(x, −468, .65), 3, −24). Path 1 at z = 2.35 looks along (22, −2, −12). Refresh the guard after each move. Alternate disabled and enabled in ABBA BAAB order on each path. Hold the first pose for ten untimed frames per block. Measure microseconds from after guard refresh to frame_post_draw without readback. Each condition has 128 samples per path.

[Block and frame samples](clinic-north.csv) show these per-frame results, off → on.

| Path | Draws | Primitives | Mean ms | p95 ms |
| --- | ---: | ---: | ---: | ---: |
| 0 | 1,864 → 777 | 421,135 → 282,036 | 181.65 → 125.93 | 375.49 → 170.56 |
| 1 | 2,317 → 1,888 | 482,063 → 439,102 | 119.61 → 112.30 | 178.58 → 155.02 |

The first disabled block on path 0 averaged 291 ms. Excluding the first off/on pair on each path leaves 145.18 → 128.42 ms and 128.98 → 113.50 ms respectively. The first path 1 pair favored disabled. The reduction in draw submissions held across all blocks. These are paused camera sweeps on software GL. Actual gameplay, hardware GPU and Windows gains remain unverified.
