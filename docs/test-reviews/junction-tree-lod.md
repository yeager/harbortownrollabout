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

## Linden leaves at the junction

On 7d5441d4 the earlier bias experiment left two questions open. Can we avoid alpha testing on opaque leaves, and can we reduce geometry without losing whole leaves? The following trials used the same route, renderer and paired block analysis as above. Each row compares against its own control. Positive time savings favour the candidate.

The shader trial replaced three materials across 108 slots. It kept the linden wind and lighting code and omitted the final alpha, spruce and oak paths. Both shaders warmed for ten frames each. The median paired differences in draws and primitives were zero.

The mesh trial used the [small-leaved lime photograph](https://commons.wikimedia.org/wiki/File:Tilia_cordata_leaf.jpg) to check the notch and pointed tip. A temporary index level at 0.028 retained the eight perimeter points and triangulated each blade from the notch instead of the raised centre. The three surfaces retained 2,496, 2,722 and 710 leaves. This costs 213,408 extra index bytes shared by 36 trees. The trial kept the original near mesh and later levels.

At a 65° field of view, isolated renders matched pixel for pixel at 6, 12, 16 and 20 m. At 26 and 31 m the combined primitive count fell from 113,762 to 90,050. The broad outline held, but 877 and 598 pixels respectively changed by more than ten levels in at least one RGB channel. The images below pair the original on the left with the trial on the right, nearest first.

![Linden crown crops at six distances](../verification/linden-junction.png)

| Trial | Mean ms, A → B | Median ms, A → B | p95 ms, A → B | Faster pairs | 95% interval for mean ms saved |
|---|---:|---:|---:|---:|---:|
| Opaque shader | 150.62 → 151.14 | 151.73 → 151.26 | 178.76 → 198.02 | 41/72 | −6.34 to +4.63 |
| Six triangles, AB BA BA AB | 184.35 → 182.11 | 188.15 → 181.99 | 225.54 → 229.73 | 50/72 | −3.74 to +7.67 |
| Six triangles, BA AB AB BA | 300.54 → 286.64 | 289.85 → 279.45 | 387.69 → 368.94 | 46/72 | +5.08 to +22.58 |

Vehicle positions and speeds matched within every pair. Both geometry runs saved a median 47,424 primitives and zero draws per pair. The reverse run had substantial unrelated CPU load. Its isolated capture check overlapped startup but finished before the first timed pair. The control changed from 184 to 301 ms across runs. Keep the shader unchanged and repeat the geometry test under stable load before shipping. The reverse result alone cannot establish a repeatable FPS gain.

## Paired orders at each position

Starting from 3e17f234, use the same Linux software route above. Compare both orders at each of the 72 positions before advancing the simulation. Use ABBA at positions 0 and 3 modulo four, BAAB otherwise. A uses the original mesh and B uses the intermediate fans. Swap all 36 meshes, settle one frame and measure the next. Position and speed matched across all four observations per position. Resample 18 blocks of four positions as above, keeping both orders together for the combined estimate.

| Order | Mean ms, A → B | Faster pairs | 95% interval for mean ms saved |
|---|---:|---:|---:|
| AB | 197.32 → 187.86 | 45/72 | 2.49 to 18.70 |
| BA | 195.26 → 183.47 | 51/72 | 4.67 to 19.84 |
| Combined | 196.29 → 185.66 | 96/144 | 4.78 to 18.55 |

Throughput across timed frames rose from 5.095 to 5.386 FPS (+5.7%). The 95th percentile improved from 360.65 to 342.57 ms, but the median worsened from 138.68 to 145.66 ms. Background load still varied substantially. These are interleaved rendered frames at sampled positions, not continuous gameplay FPS. Median paired savings were 47,424 primitives and zero draws.

[Four junction comparisons](../verification/linden-cross.jpg) show the baseline at left. Full-frame differences above ten RGB levels affected 565, 572, 791 and 989 pixels at samples 0, 24, 48 and 71. The foliage outline held. Keep the extra level for the measured throughput gain and revisit median cost on hardware.

The linden import extends the existing surface importer. Its reimported mesh matched the candidate across all four surface dictionaries excluding material objects. The six-distance crops matched the earlier sheet byte for byte, with identical RGB through 20 m. Run tests/linden_detail.gd after import to check that each original perimeter edge occurs in a closed eight-point loop in the new fans.

## Spruce shoots

On 2ce1d45f the library view at (6, 3.28, 15), far plane 40 m, submitted 1,225,273 primitives. Hiding street trees dropped that to 336,917. Hiding just the 29 visible spruce crown nodes gave 863,513. Restoring them recovered the baseline.

The new .026 index level keeps the drooping spray outlines visible in the [Norway spruce reference](https://plants.ces.ncsu.edu/plants/picea-abies/) and follows the atlas in build_environment.py. It simplifies central ridges within each material while preserving long curved spines. It uses 52,896 of the original 72,352 triangles per crown, adding 578,640 shared index bytes. Existing coarser levels, shadow settings and bias remain intact. An earlier attempt reversed winding and darkened the foliage. The spruce_detail scenario checks winding and directed UV boundaries on both surfaces.

[Distance pairs](../verification/spruce-distance.png) show original left and revised right. At 65 degrees the isolated tree matched RGB exactly at 6, 12 and 16 m. At 20, 26 and 31 m subtle shading changes remained with 38,912 fewer submitted primitives per view including shadows. The library and 9 m street captures also matched exactly. At 19 m 3,839 pixels changed. The 9 m mean increased slightly from 184.88 to 185.87 ms.

[Drive pairs](../verification/spruce-cross.jpg) show steps 0, 24, 48 and 71. Linux llvmpipe Compatibility, Godot NG 26443087b, 960 × 760, eight workers, seed 74. At each of 72 positions we swapped crown meshes in both orders with one settling and one measured frame per sample. Vehicle positions and speeds matched. Mean milliseconds fell from 259.108 to 249.271 in one order and 261.658 to 245.177 in reverse. Across 144 pairs, 92 improved, mean fell 260.383 to 247.224 and p95 fell 361.182 to 330.649. Median savings were 77,824 primitives and zero draws. These interleaved samples measure software rendering only. Hardware GPU, Windows and continuous driving performance remain open.
