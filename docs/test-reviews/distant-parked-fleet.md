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

One night run overlapped with other tests, showed −11% and was replaced. Triangles changed by −3% to +1%. These CPU timings exclude driver draw cost and GPU time. See the Radeon replay below.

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

## Radeon replay

On Linux with the integrated Radeon, Mesa 26.2.4 Compatibility and pinned Godot NG 26443087b, use isolated profiles and fitted bodies at 960 × 760. The bench now checks the same queue as the builder. Within 44 m the vehicle stays detailed and defers its recheck. Previously even a single nearby vehicle could prevent `settled()` from returning true. The headless regression moved the camera to the ladder truck and away again, then verified reuse of its unchanged mesh. It counted 79 stand-ins for 19,768 parts in 815 surfaces across the full fleet.

### Truck route

Use `--disable-vsync --fixed-fps 60 --script res://tools/fitted_truck_replay.gd -- --settle-fleet` and add `--no-distant-stand-ins` for the control. Set `HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies`. These runs also used `--police-occluder` in both conditions. After 60 normal ticks the optional mode drains outstanding work with rendering suspended, then allows 12 rendered frames before the drive. This excludes preparation from timings.

Four launches in on/off/off/on order drove 29.97 m each. With 68 stand-ins ready versus zero, the mean draw counts were 6,633.8 vs 6,633.3 in the first pair and 6,633.3 in both runs of the second. The first pair showed different HUD notifications. All seven frames matched exactly in the second pair. Median of six leg medians in launch order was 67.66, 93.57, 58.70 and 55.12 ms. Another timing process saturated the GPU during parts of the experiment. This route provides no evidence of a frame rate gain.

An earlier unaccelerated preparation trial overlapped other GPU work. Its first frame took 46.2 seconds and only one stand-in appeared in 353 frames over 156 seconds. This trial was stopped. Repeat the first minute on an idle system before attributing stalls to the game.

### Station approach

Replay the same sedan poses along the street from x = −63 m, z = 2.35 m with the HUD hidden. Freeze the prepared fleet of 72 and switch its visibility threshold between 1,000 m (original parts) and 50 m. The median of four block means per condition uses 32 moving frames after 16 settling frames. Exclude both image capture blocks. The second launch inverted the order and extended the approach. Distances use the ladder truck mesh centre as a landmark. Other parked vehicles switch at different points.

| Distance (m) | Draws, original → normal | First pass ms | Reversed ms |
| --- | --- | --- | --- |
| 63.4–61.6 | 12,977 → 11,866 | 104.32 → 101.43 | 117.13 → 112.39 |
| 61.4–57.9 | 12,786 → 11,601 | 100.69 → 91.57 | 114.78 → 113.51 |
| 57.7–52.5 | 12,887 → 12,084 | 103.76 → 104.26 | 114.70 → 115.05 |
| 52.1–46.3 | 12,883 → 12,657 | — | 96.53 → 107.48 |
| 50.1–44.2 | 12,685 → 12,556 | — | 97.68 → 93.32 |

Draw counts use the first available pass. The first three segments saved 803–1,185 draws per frame. Elapsed time was mixed, including a slower block at the transition. These measurements do not establish a general FPS improvement.

Across 48 paired full frames in the first launch and 80 in the second, at most 143 of 729,600 pixels changed by more than 12 levels in any channel. The last two segments peaked at 21. No obvious jump appeared in the visible cars. The building obscures the ladder truck itself, so this is not a direct check of every ladder detail.

![Original parts left and normal threshold right at 55.4, 50.2, 49.8 and 48.2 metres](../verification/parked-station-boundary.png)

## Remaining

Repeat first-minute preparation and the transition under low load. Include an unobstructed view of the ladder truck. Repeat on the RTX 5070 Ti when available. Moving traffic and construction machines are outside this comparison.
