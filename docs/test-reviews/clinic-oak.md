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
