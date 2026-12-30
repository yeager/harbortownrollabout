# Shopping centre partitions

Two 12.8 × 3.48 × 0.16 m opaque dividers between adjacent shops blocked sight but allowed work on hidden merchandise. Their new boxes measure 12.44 × 3.12 × 0.08 m. The existing camera guard bypasses occlusion on entry or near-plane approach. The main aisle, display windows and doors remain outside the boxes. This uses the existing building occlusion setting. The optional exterior panel experiment stays off.

## Verification

Linux Godot NG 26443087b Compatibility, Mesa llvmpipe with eight workers, 960 × 760, paused simulation, daylight, UI hidden, 55 degree field of view and 95 m far plane. A comparison switched both dividers off, on and off again. The first attempt switching every four frames sometimes measured stale draws. Repeating the entire sweep per setting with 20 initial settling frames and three at each subsequent viewpoint gave 25,523 / 15,648 / 25,478 total draws. All 14 views matched exactly in all three passes. [Original and enabled views side by side](../verification/mall-store-partitions.jpg).

At each local X of ±9.55 m the sweep looked toward the partition from either side at 4.4 and 13 m, plus two oblique views from the central aisle. Two more cameras faced along the aisle and from the car park. For repeatable coverage run `tests/building_occlusion.gd` with `-- --partition-views` under graphical Compatibility. It checks both camera bypasses and twelve interior, oblique and exterior views. All twelve matched, with 20,733 / 15,059 / 20,718 draws. The headless building, solid core and shopping centre scenarios also cover opaque material, placement, clearance, both entrances and parking.

## Moving camera

The final timing run used ABBA BAAB, with A disabled and B enabled. Each block settled for 20 frames at the first view and four at each subsequent view. Each measurement moved the camera right by 8 cm per frame for four frames and back for four. Values are median block means in milliseconds.

| View | Disabled | Enabled | Reduction |
| --- | ---: | ---: | ---: |
| West shop toward divider | 83.47 | 50.79 | 39.2% |
| Oblique from aisle | 100.37 | 74.66 | 25.6% |
| Outside through shop glass | 86.44 | 57.46 | 33.5% |
| Along central aisle | 87.22 | 69.23 | 20.6% |

These are local software rendering results. Moving-camera block times varied, and the measurements do not establish city-wide driving FPS, hardware GPU or Windows gains.
