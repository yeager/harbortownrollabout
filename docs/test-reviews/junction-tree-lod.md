# Street tree detail at the saloon junction

Keep the existing bias. At drive step 300 on 525f978d, hiding each mesh group separately for three rendered frames removed the following work. Restoring each group for three frames recovered all three counters exactly.

| Group | Visible primitives | Shadow primitives | Draws |
|---|---:|---:|---:|
| Whole view | 823078 | 846094 | 5192 |
| Kajträd | 207168 | 207168 | 32 |
| Oregelbundna grengrenar | 144704 | 144704 | 8 |

Together these meshes contributed 42.8% of visible primitives. Both have imported index levels. This motivated testing those levels independently of the [earlier billboard distance test](street-tree-detail-amd-20261219.md). The trial left billboard distances, shadows and trunk settings intact.

## Moving comparison

Godot NG 26443087b on Linux, Compatibility, llvmpipe 8 threads, 960 × 760. Seed 74, vehicle 29, daylight with sun rotation (-49, 58, 0), camera far 80 m, HUD hidden and adaptive resolution off. Hold throttle for 200 fixed 60 Hz updates, settle 18 renders and advance four updates before each of 72 pairs. Set lod_bias on the two named groups across 100 mesh instances, alternating AB BA BA AB. Allow one settling frame and time the next frame per variant. Vehicle positions and speeds matched throughout.

| Bias | Mean ms | Median ms | p95 ms | Median draws |
|---|---:|---:|---:|---:|
| 1.00 | 168.61 | 173.34 | 196.98 | 5109.5 |
| 0.45 | 167.60 | 170.86 | 195.09 | 5111.5 |

The median paired reduction was 29,200 total primitives. Only 40 pairs ran faster. Resampling the 18 consecutive four-pair blocks with replacement 10,000 times (Python random seed 74) gives a central 95% interval of −2.66 to +4.65 ms for mean time saved. The interval includes a slowdown.

The right-side foliage changed at samples 0 and 24, sample 48 matched exactly and a left-side tree changed at 71. A close crop at 0 showed a different distribution of leaves against the brick facade. Retain the current foliage until a change demonstrates a reliable gain. These software measurements establish neither hardware GPU nor Windows performance.
