# Pedestrian step cost

Against c6f5688d, reuse each pedestrian's starting position and heading within a step and defer driveway detection until the player vehicle blocks movement. Preserve the later wheelchair heading rollback. No pose sampling or collision margins changed.

On AMD Linux with pinned Godot NG 26443087b and separate XDG roots, a temporary main subclass alternated the original and revised pedestrian methods during a seed 74 drive. After ten warmup steps each run measured 600 updates per method through the pedestrians phase probe. Times in microseconds cover the whole pedestrian phase.

| Order repeated | Median before | After | p95 before | After |
|---|---:|---:|---:|---:|
| ABBA BAAB | 693 | 686 | 803 | 824 |
| BAAB ABBA | 687 | 677 | 717 | 711 |

Median CPU savings were small and p95 was mixed. Headless results establish no rendered FPS or Windows gain.

Separate fixed daylight drives at 60 simulation steps per second produced identical player, camera, pedestrian, traffic and tram state digests over 1,210 steps. Compatibility llvmpipe RGB captures at 960 × 760 matched exactly at steps 40, 180, 360, 600, 900 and 1209 counting from zero.

Passed pedestrian_crosswalk_broadphase (36,720 cases), pedestrian_parked_grid, neighbour_crossing (two green crossings and 277 red wait frames), pedestrian_aid_wheels and wheelchair_meeting.
