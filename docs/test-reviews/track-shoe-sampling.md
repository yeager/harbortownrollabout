# Track shoe sampling

The bulldozer already hides both static belts and the shoe template while driving. Its two 44-shoe belts used 264 curve samples per update even at identical offsets. Sample each position and its two tangent neighbours once for matching phases and place the second shoe across the chassis. Compare the wrapped offsets exactly. Straight travel after a turn can retain unequal phases and must still sample each belt separately.

## Local CPU comparison

Godot NG 26443087b on Linux with Compatibility and llvmpipe. Instantiate the GLBs and fit one copy with f6be2a9b and one with the new tracks. Time only advance(), 100 calls per block, 4 warm and 40 measured blocks per variant and motion. Alternate AB BA BA AB and reverse that order in a fresh process. Move 0.041 m per call except −0.063 m when the zero-based block number modulo five is one. Start with zero yaw, then repeat with 0.004 radians per call. Times are median microseconds per update.

| Vehicle and motion | Original | Revised | Original reversed order | Revised reversed order |
|---|---:|---:|---:|---:|
| Bulldozer aligned | 28.38 | 17.47 | 28.24 | 17.42 |
| Bulldozer turning | 28.65 | 28.60 | 28.35 | 28.41 |
| Paver aligned | 27.28 | 15.94 | 26.56 | 15.71 |
| Paver turning | 26.77 | 26.49 | 26.48 | 26.48 |
| Snowmobile straight | 14.65 | 14.67 | 14.76 | 14.93 |
| Snowmobile turning | 14.77 | 14.80 | 14.92 | 15.04 |

The aligned two-belt cases improved in all 80 measured pairs each. The single snowmobile belt does not benefit and was up to 0.18 microseconds slower. This is a local CPU saving, with no claim about overall FPS or Windows.

Compare all shoe transforms and offsets after every block and 200 additional sinusoidal distance and yaw updates. They matched exactly on the graphical renderer. The dummy backend returned identity even for adjacent shoes, so use a graphical renderer for tests/track_shoe_transforms.gd. That test also checks the straight exit after steering. Separate 960 × 760 renders after forward travel, reversing and turning matched pixel for pixel in all nine pairs.
