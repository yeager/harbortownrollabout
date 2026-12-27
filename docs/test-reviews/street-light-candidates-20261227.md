# Night streetlight scans

The fixed daylight update already exits early. Eight blocks of 3,000 calls each cost about 2 µs per call at fixed noon or midnight. Leave it alone. The older [dusk activation experiment](dusk-street-light-pairing-amd-20261220.md) investigated renderer work on the first frame. This change targets repeated CPU scans during travel and leaves the activation schedule intact.

After a full scan, check only lamps within 89 m until the camera moves 16 m. A lamp outside that sphere cannot return within 65 m even if its mast swings the entire diameter of an 8 m circle during that interval. The light is 3.64 m above the pivot and 0.26 m forward. Reset the search at dawn, on a fault or repair, and when the lamp count changes. The 70 m exit distance and scan cadence remain unchanged.

## Measurements

Godot NG 26443087b on Linux with fresh profiles, headless, seed 74, processing and physics disabled on the main node after startup, fixed midnight. Compare 3ba8d0fc and the updated scan. Time eight passes including camera placement and the distance call with delta 0.11, with no assertions or rendering inside the timed loop. Each pass moves 420 steps of 1.1 m from x = -410 at y = 4 for each z in [-500, -88, 0, 110]. Long jumps force new lists.

| Mean µs per scan in each pass | Median µs |
| --- | ---: |
| Original 17.61, 17.67, 17.65, 17.68, 17.68, 17.68, 17.66, 17.61 | 17.67 |
| Updated 3.11, 3.01, 2.99, 3.00, 3.00, 2.98, 2.98, 2.99 | 2.99 |

The scan cost dropped about 83% on this route. This saves about 0.015 ms per scan. A full rebuild still visits all lamps and incurs list maintenance. This is a component measurement only.

Both runs produced state hash 661903101. The [distance test](../../tests/street_light_distance.gd) independently compared all 285,600 visibility and culling decisions against full scans, including the 65–70 m hysteresis band. The test also checks dawn, dusk, hidden lamp energy and remote repair. The crane truck checkpoint test passed.

The bumper contact and signal restoration scenario passed. Four 960 × 760 llvmpipe Compatibility captures followed six one-metre camera steps near lamps 0, 50, 100 and 150 with a 95 m far plane. Changed pixel counts were 677, 17, 0 and 0 respectively. The first two differences were confined to small background regions. The camera near lamp 100 was obstructed, limiting its usefulness. No visible change in the nearby pools of light was apparent in the clear views. Hardware frame rate and Windows remain unverified.
