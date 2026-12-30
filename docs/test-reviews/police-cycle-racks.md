# Police station cycle racks

The [station shadow profile](police-station-shadow-footprint-x3d-amd-20261220.md) counted 13 draws per rack. Each now has six geometry nodes. Four racks share one baked tube mesh and one set of eight instanced fasteners. Plates, collars, collision bounds and separate rack visibility remain unchanged. The reference for the comparison was the existing geometry at `4954e1d6`.

On Linux with Godot NG 26443087b, building all four racks in isolation took 475.5 µs before and 280.5 µs after. This is the median of eight block medians per version, 100 builds per block in ABBA order after a warm-up round. Timing excludes teardown.

Two focused 960 × 760 Radeon Compatibility runs used opposite orders. Each view alternated the original and revised racks for eight blocks per version with directional shadows, 12 settling frames and 32 measured frames per block. The table gives median block means in milliseconds and total draws including shadows.

| View | Draws before → after | First run | Reverse order |
| --- | --- | --- | --- |
| One hoop | 26 → 12 | 0.423 → 0.406 | 23.761 → 20.270 |
| Mounting plate | 14 → 8 | 2.658 → 3.970 | 0.469 → 0.493 |
| Along the row | 104 → 48 | 0.617 → 0.708 | 0.352 → 0.348 |
| Whole row | 116 → 54 | 0.539 → 0.533 | 0.309 → 0.273 |

All eight pairs of final frames matched pixel for pixel. Grouping bolts can submit hidden bolts near the frustum edge. The mounting plate view went from 808 to 1,128 primitives and was slower in both runs. Timing varied substantially between runs. The verified gains are fewer submissions and faster construction. City FPS and Windows performance remain unmeasured.

The headless `tests/police_station_gates.gd` scenario passed rack placement and sharing, walking, vehicle access, gate closure and motorcycle patrol.
