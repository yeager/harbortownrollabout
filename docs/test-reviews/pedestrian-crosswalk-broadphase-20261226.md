# Pedestrian street-crossing broad phase

The street-crossing permission check now rejects a movement segment when its X/Z bounds cannot intersect the crossing's existing occupancy zone. The original exact curb-entry and signal checks still handle candidates. Tram crossing checks are unchanged.

On pinned Godot NG `26443087b`, a seeded comparison matched the original implementation in 36,720 cases across three signal phases, including curb and lateral boundaries, varying heights and long segments. The isolated test took 99.270 ms for the original and 65.871 ms with the broad phase. This synthetic distribution contains many distant segments and does not establish a gameplay FPS gain.

The neighbour-crossing and tram-signal scenarios passed. A focused 240-frame Bakery drive on AMD OpenGL retained focus, matched the established traffic checksums and produced a reviewed endpoint image. Its wall times varied from the preceding profile, so no frame-rate gain is claimed. Windows performance remains unverified.

## Packed street limits

At a134a999, pedestrian_step_clear still read every crossing dictionary and calculated its zone end on every step. Store the X/Z limits together when each crossing is built. Only a potential intersection needs the dictionary. Retain the 1 mm allowance and read the signal and occupancy at query time. Tram permissions are unchanged.

Linux headless Godot NG 26443087b. The seeded crosswalk comparison passed 36,720 cases including 203 denied entries. To compare directly with the previous broad phase, alternate its implementation and the packed version in ABBA BAAB order twice at each phase. Check every answer against the exact entry test. Across 24 blocks per implementation, median time for 12,240 queries fell from 41.151 to 34.004 ms. Median milliseconds per block by phase were 41.397 to 34.004 at phase 0, 46.455 to 36.820 at phase 3 and 37.779 to 31.149 at phase 6.

The full pedestrian update gave mixed results under concurrent load. Use the update phase drive with seed 74, colour offset zero, ten warmup frames and 1,200 timed frames on CPUs 0–7 and 16–23. Switch all permission queries for each frame together. In ABBA BAAB order median time fell from 1,806 to 1,782 µs and total time fell from 1,138.861 to 1,101.868 ms. In reverse order median time fell from 1,638 to 1,630 µs but total time rose from 1,115.996 to 1,146.691 ms. Both drives matched the traces for the player, walkers, road vehicles and trams. These measurements do not establish an FPS improvement or Windows performance.

Record each pedestrian_step_clear call during the same 1,210-step drive, including endpoints, phase, closed tram crossings and the returned permission. Replay all 23,837 calls nine times per implementation in paired orders. All results matched, including 1,060 denials. Median replay time fell from 91.577 to 65.802 ms. The neighbour and tram scenarios passed. A separate 960 × 760 Linux Compatibility drive on llvmpipe matched the original trace and every pixel at steps 40, 180, 360, 600, 900 and 1,209.
