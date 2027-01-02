# Stand-ins for distant parked vehicles

Parked vehicles more than 50 m away took 21 to 37% of render-thread CPU time and 28 to 41% of the triangles in four city views. The ladder truck alone submitted about 1,100 draws from 145 m. Earlier trials merged one vehicle at a time and saved 50 to 600 draws, which run-to-run variation hid. This change covers the whole fleet.

[parked_far_models.gd](../../scripts/parked_far_models.gd) builds one merged mesh per parked vehicle. The engine shows it from 50 m and hides the original parts through their visibility parent. Nothing on the vehicle changes, and the stand-ins live under their own node, so code that searches a vehicle does not find them.

- Each part uses the native detail level it already shows at that distance. Parts smaller than the accepted error are left out.
- Plain opaque materials share one palette texture. Textured parts merge per material.
- Glass, shader materials, labels, lamps with render priority and MultiMesh parts keep drawing as before.
- The fleet is prepared during play at about 1 ms per frame, with merging on a worker thread. Loading does not wait for it.
- Each vehicle is rechecked in turn, one per second, and before the player gets 50 m away from it. A fitted body, new paint, cargo or a moved part rebuilds the stand-in.

For comparisons, start with `-- --no-distant-stand-ins`.

![Left original, right stand-ins, enlarged six times](../verification/distant-parked-fleet.jpg)

## CPU time

Game `1f7779e2`, a local engine build of `70aa3b7b8` with empty GL draw calls, two cores, 960 × 760, Compatibility renderer. Stand-ins off and on in one process, 120 frames each, in two processes with opposite order. Median frame:

| View | Draws | First order | Reversed |
| --- | --- | --- | --- |
| Spawn street | 18,911 → 11,258 | 48.2 → 34.9 ms (−28%) | 48.3 → 35.5 ms (−27%) |
| West avenue | 13,704 → 9,609 | 35.5 → 31.3 ms (−12%) | 37.7 → 31.5 ms (−17%) |
| Tram station | 21,908 → 11,892 | 52.8 → 34.5 ms (−35%) | 54.5 → 35.9 ms (−34%) |
| Practice yard | 18,173 → 8,909 | 50.8 → 32.8 ms (−36%) | 46.7 → 30.9 ms (−34%) |
| Night spawn street | 18,694 → 11,051 | 55.8 → 40.2 ms (−28%) | 50.1 → 36.0 ms (−28%) |

One night run overlapped with other tests, showed −11% and was replaced. Triangles changed by −3% to +1%. Driver draw cost and GPU time are not included, and **no GPU has run this yet**.

## Images

| View | Pixels above 12 of 255 levels, of 729,600 |
| --- | ---: |
| Spawn street | 227 |
| Practice yard | 199 |
| Night spawn street | 153 |

The crops above show the areas with the most differences. A first version darkened a red door panel because parts without tangents got a direction parallel to their normal, which the compressed vertex format cannot hold. The test now covers this.

## Cost

- 78 of 90 parked and display vehicles get a stand-in: 19,668 parts become 804 surfaces.
- 104 MiB of extra vertex and index memory.
- Preparation took about 2,600 steps with a median of 1.1 ms on the slow test machine. The longest single step was 52 ms, on two cores shared with the merge. A recheck costs about 3.4 ms per second, spread over frames.

## Checks

`tests/parked_far_models.gd` covers bounds, normals, rechecks, hiding, moving, repainting, the build limit and leaving during a build. `parked_vehicle_lod`, `parked_vehicle_batch`, `winter_display_batch`, `parked_snapshot_cost`, `vehicle_body_catalog` and `fitted_body_detail` passed on the pinned engine. Two fitted vehicles completed the gallery drive.

Two existing failures appear with and without this change: `graphics_quality` counts 99 building occluders where it expects another number, and the gallery's parked-car check exceeds its 45 second limit on this machine.

## Remaining

Time a driving route on the Radeon and the RTX 5070 Ti with and without the switch. Wait until `settled()` is true, since draw counts fall while the fleet is being prepared. Look for hitches in the first minute and for visible changes at the 50 m boundary while driving. Moving traffic and construction machines are not covered.
