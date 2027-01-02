# Street oak

The [Woodland Trust leaf photographs](https://www.woodlandtrust.org.uk/trees-woods-and-wildlife/british-trees/a-z-of-british-trees/english-oak/) show rounded lobes and continuous shading across each side of the main vein. The [whole tree photograph](https://it.yougardener.com/cultivars/quercus-robur) shows an irregular, spreading crown. At the clinic, the original mesh showed triangular patches of light around each leaf centre.

| Revision | Shape | Detail | Color | Material | Likeness | In game | Minimum |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Flat leaf triangles | 65 | 60 | 65 | 55 | 60 | 70 | 55 |
| Shared leaf normals | 65 | 60 | 65 | 65 | 60 | 70 | 60 |

The highlights now follow the curl. The regular spacing of branches, oversized leaves and sparse lower crown still limit likeness. The next review should check how the clusters connect to their twigs.

## Verification

Blender 5.3.1 reproduced the original and revised GLBs with seed 158 and spread 1.32. Bob reported 15,102, 16,044 and 4,422 triangles on the three leaf surfaces. Expanding the glTF indices confirmed identical positions, both UV sets and colors in triangle order. The shader receives the same positions and leaf base coordinates for wind. Godot NG 26443087b retained the bounds and 46,704 full-detail triangles. The generated distance levels differ and still need checks at other resolution scales.

Each of 5,928 leaves now shares seven vertices across six triangles. Leaf vertices fell from 106,704 to 41,496. GLB size fell from 6,992,308 to 3,601,480 bytes and imported scene size from 2,180,264 to 1,914,552 bytes. The oak detail test rejected the old import and passed the new one. Linden and spruce checks also passed.

Linux Compatibility, Mesa llvmpipe with eight workers, 960 × 760. The running game alternated meshes on 34 trees with fixed camera, sun and wind per view. Five views showed the crown, including a reverse-lit view near 29 m. A sixth view faced a building and was excluded. OpenCV found 54,912 pixels with a channel change above 10 in the closest view. Visual inspection showed softer leaf faces and no obvious crown loss.

| Visible timed view | Original → revised median ms | Reverse order repeat ms |
| --- | ---: | ---: |
| Clinic, 10 m | 143.9 → 152.0 | 160.3 → 154.1 |
| Shop, 20 m | 275.3 → 312.7 | 378.9 → 382.6 |

Each cell compares four blocks of twelve frames per mesh after five settling frames per block. Draw and primitive counts matched within each pair. The shop view ran slower in the first pass under variable CPU load. These software measurements establish no FPS gain. Hardware and Windows performance remain unverified.

## Intermediate leaf geometry

The [Woodland Trust oak leaf photograph](https://www.woodlandtrust.org.uk/trees-woods-and-wildlife/british-trees/a-z-of-british-trees/english-oak/) informed the choice to keep the rounded lobes in the silhouette texture and all six outline points per blade. At an error threshold of 0.036 m, four triangles span the blade from its base. This flattens the raised centre. Each affected oak falls from 46,704 to 34,848 triangles before shadow passes. The previously imported levels begin at about 0.129 m on the leaf surfaces.

The shared importer retains the linden atlas layout and reads local UV2 coordinates for oak. The oak's shadow trunk has a different vertex layout, so only matching leaf surfaces receive the additional indices. The extra 142,272 index bytes per mesh apply to both the regular and shadow mesh. The shared imported oak scene grew from 1,914,552 to 2,144,327 bytes. No change to source GLB, materials, switch to distant cards, wind or shadow settings.

On pinned Linux Godot NG 26443087b the original raw surface buffers and prior levels matched after excluding material handles and removing the inserted level from the comparison. The oak detail scenario traversed the directed perimeter of every blade and compared the new shadow indices. Linden detail, spruce detail and graphical equipment warmup passed.

[Distance crops](../verification/oak-distance-crops.png) show original, revised and amplified absolute differences at 20, 26, 31 and reverse-lit 29 m. Direct views at 6, 12, 16, 20 m and a reverse-lit 22 m matched exactly at 960 × 760 and 65° field of view. At 26, 31 and 29 m the crown looked slightly thinner. Against a plain sky the non-background pixel count fell by 8–9%. Mask overlap was 0.77–0.79, or 0.95 when comparing exterior silhouettes after a 7 × 7 closing and hole fill. The mask includes the trunk. Keep the 60/100 visual rating. The regular branch spacing and disconnected leaf clusters still need work.

### Radeon Compatibility timings

The isolated test rendered six trees with directional shadows. Alternate original and revised meshes in ABBA BAAB order and its inverse. Omit the first two warmup blocks, then use 16 blocks per mesh, each with eight settling frames and 15 measured frames. FPS uses total measured frames divided by elapsed sample time. Median submitted primitives fell from 1,074,192 to 943,776.

| Order | Median GPU ms | FPS | p95 frame ms |
| --- | ---: | ---: | ---: |
| First | 5.139 → 4.724 | 148.16 → 157.94 | 11.30 → 10.67 |
| Reversed | 4.946 → 4.540 | 187.73 → 204.06 | 6.84 → 7.02 |

[City crops](../verification/oak-street-crops.png) show the same three columns at the clinic, clinic approach, shop and westward junction. All 34 street oaks switched together. Three of the eight city views matched exactly. The largest change affected 5,030 pixels by more than ten levels in any channel. With the city frozen and camera far plane at 64 m, eight blocks of 12 measured frames per variant gave 51.65 → 52.32 FPS from (−6, 3, 4) and 40.00 → 39.31 FPS from (2, 3, 19).

For the approach, freeze the daylight city with seed 74 and adaptive resolution off. Place a 65° camera at (−15 + 0.6 × step, 3, 4), facing (9, 3, −15). Use 32 steps, alternate which mesh draws first in ABBA order, then repeat with the order reversed. Allow eight settling frames and measure six per mesh per position. Both passes reduced submitted primitives at every position, with a median reduction of 23,712 including shadows.

| Approach | Original FPS | Revised FPS | Median GPU ms | p95 frame ms |
| --- | ---: | ---: | ---: | ---: |
| First | 47.44 | 48.50 | 14.45 → 14.06 | 30.78 → 30.66 |
| Reversed | 46.57 | 45.28 | 14.40 → 14.07 | 29.14 → 31.44 |
| Both | 47.00 | 46.83 | 14.44 → 14.07 | 29.93 → 31.12 |

Mean GPU time was 15.32 → 15.35 ms. Resampling 16 consecutive four-position blocks with replacement 10,000 times (NumPy seed 74) gives a central 95% interval of −0.76 to +0.61 ms for mean frame time saved. The isolated grove gain does not establish a city FPS improvement. These Linux samples do not cover continuous gameplay or Windows.

## Leaves attached to shoots

The [EUFORGEN English oak close-up](https://www.euforgen.org/fileadmin/templates/euforgen.org/upload/speciesImages/Quercus_robur/1.Quercus_robur_leaves2.jpg) shows short-stalked leaves spreading from small shoots. The previous generator scattered leaves around each fork. Some appeared to float over a metre from the nearest branch.

The broad crown now has seven tapered shoots per fork, with ten or eleven blades grouped along each shoot. Their positions follow the sag of the fork. The midrib rises 21 mm instead of 36 mm to soften the transition to the flat intermediate mesh. The existing foliage shader now pins the oak bases. At unit scale, the shader's maximum displacement is 0.48 mm at the base and 42 mm at the tip, rounded up from the wind amplitudes and UV2 coordinates. These are analytical bounds.

Reimport both GLBs into Blender 5.3.1. Measure from each of the 5,928 UV2 bases to the nearest bark triangle using a BVH. The median distance fell from 245.16 to 2.20 mm and the maximum from 1,178.4 to 3.40 mm. Bases over 10 mm from wood fell from 5,887 to zero. The Godot regression test independently samples edges on the imported mesh. The 546 shoots bring the tree to 46,860 triangles at full detail and 35,004 at intermediate detail, an increase of 156 at both levels. The distant sprite remains unchanged.

[Eight distance comparisons](../verification/oak-shoots-distance.jpg) show the previous tree on the left of each pair. The first, narrower trial looked conical. The selected crown spreads further at mid-height. Two diagnostic sessions stalled after capture on shutdown and were stopped. Their timings are excluded. The completed isolated six-tree test gave 129.19 → 126.82 FPS and 4.51 → 4.69 ms median GPU time.

[Street comparisons and difference maps](../verification/oak-shoots-street.png) show the original, revision and absolute pixel differences from four of eight paired views. Check the gaps between the top shoots at the clinic and the less uniform edge over the café. The trees retain a relatively regular branching pattern and oversized leaves. Detail and resemblance each rise from 60 to 65, giving a provisional minimum of 65/100.

On Linux Radeon Compatibility with Godot NG 26443087b at 960 × 760, freeze daylight with seed 74 and adaptive resolution off. Swap all 34 oaks between c97e91cc and the new mesh with its base pin enabled. Use a 65° camera and a 64 m far plane. At each position repeat ABBA BAAB twice, allowing eight settling frames then measuring twelve per block.

| Camera position | Target | Original FPS | Revised FPS | Median GPU ms | p95 frame ms |
| --- | --- | ---: | ---: | ---: | ---: |
| (−6, 3, 4) | (9, 3, −15) | 34.18 | 35.38 | 18.43 → 16.01 | 39.52 → 39.59 |
| (2, 3, 19) | (4, 3, −9) | 30.09 | 29.36 | 23.02 → 21.36 | 44.21 → 44.75 |

Other CPU-heavy work was running. The mixed results do not establish an FPS improvement or predict Windows performance.
