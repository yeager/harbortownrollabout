# Sweeper vents and fasteners

Keep the current renderer. The [older moving-camera trial](sweeper-fittings-batch-amd-20261220.md) lost frame time despite saving draws. The new tapered hopper at 4c3a9b75 allowed a smaller experiment isolating the vents from rotating wheel hardware.

Two cache-only variants used one MultiMesh for ten cooling slots. The second also grouped five lug nuts under each wheel and six rivets under the splash clamp. Both passed the street sweeper scenario including wheel rotation, traffic and all twelve piles.

Road ID 43, daytime, frozen scene, 39 degree field of view, 40 m far plane, HUD hidden. Read whole-frame draws after five rendered frames per camera on Linux with 26443087b, Xvfb and Mesa llvmpipe Compatibility. Use the same camera order as the [cab review](../model-reviews/north-fleet.md#sweeper-cab-and-hopper).

| View | Original | Vents | Vents and fasteners | Changed RGB pixels in either variant vs original |
| --- | ---: | ---: | ---: | ---: |
| Front | 3160 | 3142 | 3100 | 5 |
| Windscreen | 884 | 872 | 851 | 0 |
| Rear | 1524 | 1502 | 1457 | 0 |
| Hatch | 1602 | 1580 | 1547 | 0 |
| Driver | 666 | 657 | 642 | 0 |
| Lid | 811 | 785 | 727 | 0 |

The combined variant saved 24–84 draws. The front-view differences fall inside x 106–240 and y 159–307. Their cause remains unresolved. Require a moving-camera comparison on the AMD GPU before adopting either change. These captures provide no FPS or Windows evidence.
