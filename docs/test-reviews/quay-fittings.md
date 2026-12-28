# Quay railing fittings

Eight straight or tapered cylinders used the default four intermediate rings. The revised meshes keep radial profiles, end caps, materials, thread geometry and spatial batches. Each foot now uses 448 triangles instead of 1,280. End brackets use 996 instead of 1,508 and intermediate brackets use 1,268 instead of 1,940. Across 69 feet, 12 end sets and 57 intermediate sets that removes 101,856 of 216,996 instanced triangles before visibility and shadow passes.

[Original left and revised right](../verification/quay-fittings.jpg). Compare game 6e0df481 with the revised meshes on Linux Godot NG 26443087b, Compatibility llvmpipe at 960 × 760. Pause the city with vehicle 2. Use a camera near plane of 0.02 m. Offsets below are relative to the first post at (87.5, 0, −89.93). Swap only the foot and bracket MultiMesh meshes, retaining the same materials, in ABBA BAAB order. Settle six frames and time twelve per block. The last column counts pixels in the final PNG pair with a difference greater than ten in any RGB channel before JPEG conversion.

| Camera offset → aim offset | Submitted primitives | Mean ms/frame | Pixels |
|---|---:|---:|---:|
| (3,2,−1) → (0,.35,12) | 952032 → 874976 | 70.36 → 66.88 | 1 |
| (.32,.23,−.27) → (0,.05,0) | 850194 → 831698 | 57.22 → 58.04 | 0 |
| (.33,.90,−.27) → (0,.74,0) | 883150 → 852558 | 60.83 → 59.97 | 2 |
| (6,2,1) → (0,.35,12) | 1060850 → 973778 | 76.49 → 71.63 | 3 |

Both promenade views improved. The foot close-up took 0.82 ms longer. Other tests ran during portions of the comparison. These held views cannot establish moving gameplay, hardware GPU or Windows results.

The weather scenario checks the 69 pairs and triangle limits along with summer and winter walkway clearance. The dummy backend returned identity matrices at the school clock dial assertion. The test subclass now captures the transforms passed to the dial builder for headless checks. Graphical runs continue to read the rendered MultiMesh transforms.
