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

## Horizontal runs

Compare against 0371df50 with the same graphical CPU protocol above. Checking for crossings before wrapping was slower in both orders. Storing the fixed shoe distances gave inconsistent results. Both experiments were discarded.

The new version keeps the baked position sample everywhere. On the horizontal runs the direction is known, so skip the two surrounding samples. Only accept constant X and Y with no Bézier handles. Stay 46 mm from each end to leave the 45 mm tangent probe and a 1 mm margin for the baked offsets. This works independently for each phase after turning.

| Median µs per advance | Original | Revised | Original reversed order | Revised reversed order |
|---|---:|---:|---:|---:|
| Bulldozer aligned | 17.19 | 17.105 | 17.11 | 17.02 |
| Bulldozer turning | 27.82 | 27.80 | 27.815 | 27.74 |
| Paver aligned | 15.64 | 14.98 | 15.60 | 15.01 |
| Paver turning | 26.415 | 25.16 | 26.31 | 25.13 |
| Snowmobile straight | 14.565 | 14.43 | 14.76 | 14.38 |
| Snowmobile turning | 14.55 | 14.42 | 14.74 | 14.39 |

The paver improved in all 160 measured pairs. The bulldozer turning result was nearly flat. These measurements cover track CPU time only, with no inference about overall FPS or Windows.

Positions and phase offsets matched exactly. Replacing the sampled tangent with an axis removed tiny vertical rounding differences (maximum direction vector distance 8.28 × 10⁻⁸). The graphical transform test checks both sides of each boundary and the seam against the full three-sample calculation. All 4,096 snowmobile tread positions passed. In nine paired RGB captures at 960 × 760, the six paver and snowmobile pairs and turning bulldozer matched exactly. Two pixels differed in each of the other bulldozer pairs, at most 16 channel values out of 255.

The graphical paving job completed 25 m, both roller passes and a checkpoint reload with the reward and receipt intact. The construction-site test passed the bulldozer bay, pallet pushes, blade clearance, exit and re-entry.
