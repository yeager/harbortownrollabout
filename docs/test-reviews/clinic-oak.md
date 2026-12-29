# The first oak on the clinic road

The [frame 93 trace](clinic-east-cover.md#remaining-hitch) recorded expensive calls on the broadleaf oak at (-389, -0.215, -19). The existing street samples covered the linden and spruce. Both deciduous trees use the node name Kajträd and the same two shader resources. They have different imported meshes, bark parameters and leaf textures. The trace alone cannot isolate which difference mattered.

Use one instance of the existing oak mesh in the temporary street viewport outside the spot beam. Copy its four active material references. Leave the yard viewport, tree visibility ranges and LODs unchanged. The graphical equipment scenario identified the oak by its live bark material, checked each surface and found exactly one street sample and zero remaining preparation viewports. The 1280 × 720 menu PNG matched b7b0aa79 byte for byte.

## Driving tests

Use the [150-frame clinic route](clinic-east.md) with pinned Godot NG 26443087b on Linux Compatibility, Xvfb 960 × 600, eight llvmpipe workers and separate fresh profiles. A uses b7b0aa79. B includes the oak. The local median covers ten frames immediately before and ten after frame 93, excluding that frame. Preparation is the time through the equipment post-draw in the harness, not total game startup.

The [first comparison](clinic-oak.csv) used the same menu cache seed as the telehandler comparison and a separate candidate project directory. Both candidates had slower means despite removing the large spike.

| Run | Frame 93 ms | Local median ms | Peak ms | Mean ms | p95 ms | Preparation ms |
|---|---:|---:|---:|---:|---:|---:|
| B1 | 114.74 | 102.54 | 146.35 | 95.64 | 110.98 | 1523.32 |
| A1 | 261.69 | 68.23 | 261.69 | 83.10 | 105.87 | 1351.25 |
| A2 | 364.02 | 118.15 | 364.02 | 111.47 | 129.78 | 1675.48 |
| B2 | 122.03 | 113.51 | 183.68 | 119.19 | 147.98 | 1873.81 |

The [repeat](clinic-oak-repeat.csv) reversed the order and used a single project directory. Each launch started with the same Mesa and shader caches from the unmodified b7b0aa79 menu. The baseline harness loaded the previous warmup script from a temporary path.

| Run | Frame 93 ms | Local median ms | Peak ms | Mean ms | p95 ms | Preparation ms |
|---|---:|---:|---:|---:|---:|---:|
| A3 | 368.57 | 100.79 | 368.57 | 117.82 | 142.31 | 1393.81 |
| B3 | 123.64 | 116.21 | 172.18 | 114.56 | 131.16 | 1499.07 |
| B4 | 109.16 | 104.36 | 226.45 | 118.67 | 157.08 | 1713.65 |
| A4 | 377.71 | 128.28 | 377.71 | 118.86 | 139.81 | 1345.95 |

Frame 93 exceeded its local median by 193–268 ms in controls and 5–12 ms with oak preparation. Draw-thread running time dropped from 240–337 to 79–91 ms, with 2,391 draws and 582,145 primitives throughout that marker. Each pair spent 105–368 ms longer in preparation. B4 still peaked at frame 48. Overall mean and p95 results varied. Keep this for hitch reduction only. No sustained FPS or Windows conclusion follows.

All eight final RGB frames matched. Sampled player positions and settings matched, along with player path 317379155 and traffic trajectory 1527589459. The equipment test also verified the menu and cleanup described above.

## Telehandler cab finish

The previous [oak comparison](clinic-oak.md) peaked at frame 48 in B4. Across all eight drives that frame ran above its neighbors. The earlier draw trace recorded a 35.3 ms surface submission on geometry 22855 with material 9025, a 1,824-index mesh in the telehandler cab. Seven shafts account for exactly that many indices. The four pillars and steering column have 24 radial segments each, and two mirror stalks have 16. The following frame 50 spike involved the imported steering spider, a separate mesh.

The yard can merge differently colored cylinders by encoding their tints per vertex. Every shaft here already shares the same graphite material. Compare using that shared finish directly with the earlier duplicate white material and packed colors. Keep the existing batching strategy on the wheels, boom, forks and chassis.

[Matched views](../verification/telehandler-cab-finish.jpg), original left, shared finish right. Compare the [operator cab reference](https://www.boomandbucket.com/for-sale/2022-merlo-mf40-9-telehandlers/a8990877). The front quarter, side and extended boom matched exactly. In the steering close-up one pixel differed by one blue code value. Visible geometry remained at 6,974 triangles and the four views retained 68, 61, 54 and 96 draws respectively. No rating change.

Use the [clinic road benchmark](clinic-east.md) with the same cache seed as the oak repeat. A uses 620959c4. B uses the uniform cab tint. The first four drives alternated between the original project and a separate candidate directory. The final pair used one directory. The reference column is the median of frames 38–47 and 51–60. Exclude both frame 48 and the nearby steering spider spike from the reference.

| Run | Frame 48 ms | Reference ms | Draw CPU at 48 ms | Frame 50 ms | Mean ms | p95 ms |
|---|---:|---:|---:|---:|---:|---:|
| B1 | 106.66 | 100.32 | 73.99 | 138.63 | 93.85 | 108.68 |
| A1 | 139.58 | 94.75 | 112.32 | 138.20 | 90.00 | 103.84 |
| A2 | 134.21 | 101.78 | 108.69 | 139.96 | 105.61 | 117.92 |
| B2 | 120.35 | 116.55 | 83.29 | 150.81 | 121.46 | 144.43 |
| A3 | 166.39 | 110.41 | 133.85 | 149.37 | 111.00 | 124.53 |
| B3 | 85.78 | 88.92 | 59.80 | 125.74 | 92.53 | 105.17 |

[Frame samples](clinic-cab.csv). At frame 48 every run had 3,345 draws and 490,170 primitives. Draw CPU fell in all three pairs. The excess over nearby frames fell from 32–56 ms to at most 7 ms without extra preparation. The first two comparisons had slower means and p95. The third pair reversed both results. No sustained FPS gain established. Frame 50 remains a separate event.

Player and traffic checksums, sampled positions and settings, and final RGB screenshots matched across all six drives. The telehandler model scenario checked the seven original shafts against the combined mesh, its shared finish and absent vertex colors. The job scenario passed boarding, steering, lift, extension, pallet reward, save and exit.
