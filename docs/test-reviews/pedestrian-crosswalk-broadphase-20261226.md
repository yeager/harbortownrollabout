# Pedestrian street-crossing broad phase

The street-crossing permission check now rejects a movement segment when its X/Z bounds cannot intersect the crossing's existing occupancy zone. The original exact curb-entry and signal checks still handle candidates. Tram crossing checks are unchanged.

On pinned Godot NG `26443087b`, a seeded comparison matched the original implementation in 36,720 cases across three signal phases, including curb and lateral boundaries, varying heights and long segments. The isolated test took 99.270 ms for the original and 65.871 ms with the broad phase. This synthetic distribution contains many distant segments and does not establish a gameplay FPS gain.

The neighbour-crossing and tram-signal scenarios passed. A focused 240-frame Bakery drive on AMD OpenGL retained focus, matched the established traffic checksums and produced a reviewed endpoint image. Its wall times varied from the preceding profile, so no frame-rate gain is claimed. Windows performance remains unverified.
