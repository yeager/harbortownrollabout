# Reuse the traffic list during turn checks

The traffic update already gathers visible road actors, including tram-route cars. Turning vehicles now reuse that list during clearance searches. The list preserves iteration order and holds live nodes, so later searches see transforms changed earlier in the tick. The standalone search still gathers a list when none is supplied.

On pinned Godot NG `26443087b`, 2,880 turn cases matched the original search, including bends, wraparound, yield offsets, parked vehicles, supports and the player. A separate check moved a blocker after list creation and confirmed the updated position was observed. Junction, emergency traffic, route-probe and network-contact scenarios passed.

A 1,024-search alternating test with 30 visible actors took 70.151 / 66.508 / 66.547 / 70.369 ms for fresh / shared / shared / fresh lists. This measures the isolated search, including list construction. An AMD OpenGL 240-frame Bakery drive retained focus, matched the established traffic checksums and produced a reviewed endpoint image. Whole-game FPS improvement and Windows performance remain unverified.

## Short turn checks on 27 December

Baseline 884015d8. The search now reuses the endpoint already sampled for the straight-road check only when the travel distance matches exactly. After a collision, an upper bound at or below the 2 mm stopping margin guarantees zero allowed movement. Rejecting that interval alone removed only 38 of 4,213 pose checks in the junction replay and did not improve both CPU timings. The combined change also reads the neighbour's position and applies the same conservative X/Z rejection as the footprint test before reading a full transform. Nearby actors still use the original separating axes.

On AMD Linux with pinned 26443087b, the expanded traffic_turn_probe_cache matched the frozen search in 7,200 cases including 628 shortened moves. Both freshly collected and shared traffic lists matched. The test now includes the boundaries at 2 mm and 15 cm. Traffic turn body, network contacts, junction queue, junction bumper release, route probe cache and emergency traffic passed.

For the private timing harness, copy the baseline and candidate search functions under distinct names in one game instance. Run junction_bumper_release with traffic paint offset zero on cores 6-7,22-23. Compare each result exactly before timing four blocks of six searches on the same live inputs at each call. The replay made 9,600 calls including the held-brake sequence. No travel result changed. The 540-frame hash of the player and city traffic transforms and speeds was 3970775620 in both orders and in the separate baseline.

| Order | Original total µs | Revised total µs | Reduction |
| --- | ---: | ---: | ---: |
| ABBA | 733475 | 517739 | 29.4% |
| BAAB | 724545 | 523499 | 27.7% |

Each total covers 115,200 searches. The difference is about 1.8 µs per call. This is a CPU measurement with repeated inputs, not an FPS result or Windows evidence.

Compared AMD Compatibility 1280 × 720 overhead captures at frames 110, 220, 330 and 490. Both runs ended at x = 7.663057 with no sampled traffic penetration. The vehicle placements and turn sequence looked consistent. Images were not pixel-identical. Mean luminance-weighted absolute RGB differences ranged from 0.60 to 1.16 out of 255. The visual fixture did not lock shader time.
