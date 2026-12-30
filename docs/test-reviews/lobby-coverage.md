# Tower lobby visibility

The service block is a closed opaque box behind the lobby. Its 23.34 × 4.32 × 12.10 m shell now contains a blocker inset 18 cm on each face. Side glazing, seating and the glazed entrance remain outside it. The two existing upper tower cores are unchanged.

The headless building check verified 141 occluders, including the service block material, extents, clearance from return glazing and camera guard membership. The rotated camera guard and south quay scenarios also passed.

Run tests/building_occlusion.gd with `-- --lobby-views` in a fresh Linux Compatibility profile. On pinned Godot NG 26443087b with Xvfb and eight llvmpipe workers, seven views matched byte for byte with the blocker disabled, enabled and restored. Draw totals were 7,231, 4,450 and 7,261. Entering the service core disabled culling. The comparisons include both glazed sides, the entrance and a camera inside the lobby.

## Moving camera

The [brewery timing protocol](brewery-coverage.md#west-wall-timing) used the same frozen city, 55° vertical FOV, 95 m far plane, 16 settling and eight measured frames per block. Only the service blocker changed. Both cameras aimed at offset (0, −0.55, −9) from the service block center. The side view looked along the seating area from (−15, −0.55, −9). The front view looked through the entrance from (0, −0.55, −17).

A third camera faced the block center from offset (0, 0, 12) behind the tower. [Return poses with culling disabled left and enabled right](../verification/lobby-coverage.jpg). All eight return PNGs matched exactly within each route.

| Route | Mean draws off → on | Mean frame ms off → on |
| --- | --- | --- |
| Side | 335 → 335 | 77.37 → 76.87 |
| Entrance | 219.88 → 217.88 | 62.41 → 64.01 |
| Rear | 810 → 217 | 82.42 → 52.57 |

The rear wall fills most of the view. Mean frame time fell 36.2% there. The glazed approaches showed little change in submission and the front averaged slightly slower. These short Linux software-renderer tests exclude simulation and do not establish citywide or Windows performance.
