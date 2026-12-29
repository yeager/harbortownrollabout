# Western route truck attribution

Base a13f8ee3, Linux Compatibility on pinned Godot NG 26443087b with llvmpipe. A previous imported-scene breakdown assigned 226 draws to tipper.glb. The path alone does not identify a vehicle. The model also supplies truck chassis for several jobs.

## Isolated depot trial

The unmodified parked vehicle batching helper took 101.65 ms without a cache, combining 340 eligible mesh nodes into 17 surfaces. Isolating the parked tipper from the city at 960 × 760 saved 323 draws per view, from 400 to 77. Each ABBA BAAB block settled for five frames and timed 18 frames. [Original and combined crops](../verification/depot-tipper-pilot.png) are enlarged twice. Changed pixels count those with any channel differing by over 12 of 255.

| Camera offset | Original primitives | Combined | Median ms before | After | Changed pixels |
|---|---:|---:|---:|---:|---:|
| 24, 7, −46 | 36,912 | 44,556 | 26.38 | 25.98 | 43 |
| −39, 12, 39 | 35,032 | 44,386 | 17.15 | 16.49 | 51 |
| 55, 4, 0 | 35,648 | 44,556 | 25.78 | 25.82 | 41 |
| −26, 5, −69 | 31,288 | 34,262 | 25.58 | 22.19 | 16 |

The depot truck was 408 m from the profiled camera. No change to fleet batching is justified by this route.

## West clinic approach

Repeat the 150-step dry daylight Supercar route with vehicle 45, 130 m view, fixed traffic paint, no radio, no adaptive graphics, equipment warmup and a 960 × 600 viewport. Stop at step 120, player position (−479.1849, −0.02, 2.720042). Toggle each visible tipper scene within 160 m off and on individually, waiting eight frames after each change. Each restored view returned to 4,220 draws and 624,593 primitives.

| Chassis owner | Camera distance m | Draws removed | Primitives removed |
|---|---:|---:|---:|
| Warehouse loading truck | 66.83 | 1 | 54 |
| Warehouse standby truck | 74.79 | 208 | 20,248 |
| Concrete mixer | 48.70 | 0 | 0 |

Only the standby chassis warranted a further trial. The cargo box and other children of the warehouse truck are outside this count.

## Standby trial

A second launch reached the same position and counters. In a paused scene, the existing immutable display helper combined 236 eligible meshes into 16 surfaces in 51.53 ms. Switch layers between original and combined versions in ABBA BAAB order. Each block settled for five frames and timed twelve. Original blocks averaged 112.72 ms with a median of 118.28 ms. Combined blocks averaged 111.35 ms with a median of 115.15 ms. Individual block times ranged from 88.58 to 125.76 ms. The timing difference is small relative to the spread. No continuous-drive frame rate or Windows improvement is established.

[Street comparison](../verification/warehouse-standby.jpg), top row original and combined. Bottom row hides the chassis entirely and shows the absolute difference against the original. Both comparisons matched at every RGB pixel before image resizing. The combined version still submitted 47 draws for the chassis and increased total primitives by 5,394. Leave the game unchanged. The next candidate is conservative occlusion along the sightline to the warehouse. First establish which solid surfaces obscure the chassis and where it becomes visible on approach. One frame does not justify a distance cutoff.
