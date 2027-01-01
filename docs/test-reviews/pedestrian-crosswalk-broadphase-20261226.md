# Pedestrian street-crossing broad phase

The street-crossing permission check now rejects a movement segment when its X/Z bounds cannot intersect the crossing's existing occupancy zone. The original exact curb-entry and signal checks still handle candidates. Tram crossing checks are unchanged.

On pinned Godot NG `26443087b`, a seeded comparison matched the original implementation in 36,720 cases across three signal phases, including curb and lateral boundaries, varying heights and long segments. The isolated test took 99.270 ms for the original and 65.871 ms with the broad phase. This synthetic distribution contains many distant segments and does not establish a gameplay FPS gain.

The neighbour-crossing and tram-signal scenarios passed. A focused 240-frame Bakery drive on AMD OpenGL retained focus, matched the established traffic checksums and produced a reviewed endpoint image. Its wall times varied from the preceding profile, so no frame-rate gain is claimed. Windows performance remains unverified.

## Packed street limits

At a134a999, pedestrian_step_clear still read every crossing dictionary and calculated its zone end on every step. Store the X/Z limits together when each crossing is built. Only a potential intersection needs the dictionary. Retain the 1 mm allowance and read the signal and occupancy at query time. Tram permissions are unchanged.

Linux headless Godot NG 26443087b. The seeded crosswalk comparison passed 36,720 cases including 203 denied entries. To compare directly with the previous broad phase, alternate its implementation and the packed version in ABBA BAAB order twice at each phase. Check every answer against the exact entry test. Across 24 blocks per implementation, median time for 12,240 queries fell from 41.151 to 34.004 ms. Median milliseconds per block by phase were 41.397 to 34.004 at phase 0, 46.455 to 36.820 at phase 3 and 37.779 to 31.149 at phase 6.

The full pedestrian update gave mixed results under concurrent load. Use the update phase drive with seed 74, colour offset zero, ten warmup frames and 1,200 timed frames on CPUs 0–7 and 16–23. Switch all permission queries for each frame together. In ABBA BAAB order median time fell from 1,806 to 1,782 µs and total time fell from 1,138.861 to 1,101.868 ms. In reverse order median time fell from 1,638 to 1,630 µs but total time rose from 1,115.996 to 1,146.691 ms. Both drives matched the traces for the player, walkers, road vehicles and trams. These measurements do not establish an FPS improvement or Windows performance.

Record each pedestrian_step_clear call during the same 1,210-step drive, including endpoints, phase, closed tram crossings and the returned permission. Replay all 23,837 calls nine times per implementation in paired orders. All results matched, including 1,060 denials. Median replay time fell from 91.577 to 65.802 ms. The neighbour and tram scenarios passed. A separate 960 × 760 Linux Compatibility drive on llvmpipe matched the original trace and every pixel at steps 40, 180, 360, 600, 900 and 1,209.

## Short pedestrian steps

The packed limits still inspected every street crossing for each walker. A 4 m grid now indexes only the two curb lines per crossing, expanded by 0.501 m. A step of at most 0.5 m per horizontal axis cannot enter from outside those cells. Empty cells skip the scan. A single street candidate still checks exact entry, signal permissions and vehicle occupancy. Long moves, overlapping candidates and closed tram cells use the previous scan.

A static tram index missed a relocated crossing in the signal test. Retaining a reference to the current closed crossings also missed edits made in place. The final index keeps a separate snapshot and rebuilds from the static street cells whenever tram entries change. The regression edits and clears the same array.

AMD Linux, pinned Godot NG 26443087b, baseline 751a7e26. A temporary copy of the update phase drive switched the complete set of crossing queries together per step. Seed 74, throttle held, 16 traffic vehicles, CPUs 0–7 and 16–23, fresh profiles, ten warmup and 1,200 measured steps at 60 Hz. A is the previous packed limits scan, B includes the grid refresh. Both versions use the same timing wrapper. Other verification ran on the second CPU group.

| Order | Median crossing total per step, µs | Median pedestrian phase, ms | Pedestrian p95, ms | Pedestrian total per 600 steps, ms |
| --- | ---: | ---: | ---: | ---: |
| ABBA BAAB | 62 → 33 | 1.478 → 1.426 | 2.100 → 1.991 | 900.430 → 878.908 |
| BAAB ABBA | 64 → 34 | 1.505 → 1.447 | 2.073 → 1.998 | 938.090 → 898.287 |

A third drive ran both checks at every query. All 23,837 decisions agreed, including 1,060 denials. Motion and rail traces matched over 129.235 m. Separate 960 × 760 Radeon Compatibility runs matched the camera and actor trace and every RGB pixel at steps 40, 180, 360, 600, 900 and 1209. The updated crossing comparison passed 49,620 cases, plus the edited snapshot checks. Tram signals, neighbour crossing and pedestrian parked grid passed. Median pedestrian CPU time fell by 3.5–3.9%. Rendered FPS and Windows performance remain unmeasured.
