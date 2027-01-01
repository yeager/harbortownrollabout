# Traffic headlight flashes

Every frame used to advance a timer and assign beam visibility on every equipped traffic car. A car now enters the update list when a blocked queue triggers an accepted flash. It stays for the full eight-second cooldown, including the dark interval after the two pulses. The player timer still advances independently. Repeated horns cannot add the same car twice.

[Emergency traffic](../../tests/emergency_traffic.gd) exercises the real request at a blocked green signal. It checks the two pulses, the gap, calm mode, hiding and restoring the actor, pausing the timer, retiring a second actor, cooldown expiry and another request. The auxiliary high beam and road vehicle exit scenarios passed as well.

## AMD Linux comparison

Godot NG 26443087b compared the main script at 0d1f8b9b with the revised script on separate fresh Node3D roots. This reproduces the single-node main scene without constructing the game twice. An earlier harness replaced the script on an already initialized game and leaked resources at shutdown. Its samples were discarded.

The [update profiler](../../tools/update_phase_profile.gd) used a fixed 60 Hz simulation, drive enabled, seed 74 and 300 measured frames after ten warmup frames. Both runs travelled 28.709 m. The traces for the player and 16 traffic vehicles matched, as did the tram trace including four road cars. Median signals and vehicle audio time went from 0.554 to 0.519 ms. This phase includes other work and the full difference cannot be attributed to flashes.

For the isolated CPU measurement the game was frozen in play with the same 16 traffic entries. Request flashes from 0, 1, 4, 0, 4, 1 and 0 everyday cars in order, advancing nine simulated seconds before each group to clear cooldowns. After 100 warmup updates take seven blocks of 1,500 calls to the flash update at a 10 µs simulation step so the first pulse remains active. Values are medians of the block medians for each count, in µs per call.

| Flashing cars | Previous | Pending list |
| --- | ---: | ---: |
| 0 | 9.596 | 0.298 |
| 1 | 9.594 | 0.982 |
| 4 | 9.767 | 3.367 |

These measurements cover the update loop only. They do not measure sustained FPS or Windows performance.

## Render checks

[Day and night comparison](../verification/traffic-headlight-flashes.jpg) shows the first pulse and dark gap. Heatmaps compare the revised image to the same car after the gesture ends, with the maximum absolute channel difference amplified four times. This distinguishes the night flash from the underlying dipped beam.

Linux Compatibility used 960 × 760, seed 114 and occupant seed 74. Fixing both seeds was necessary to reproduce the paint and clothing. OpenCV found zero differing pixels between versions in all ten full frames. Each lighting condition covered the first pulse at 50 ms, a paused frame, the 230 ms gap, the second pulse at 390 ms and the end at 680 ms. Relative to the off frame, the first pulse affected 33,445 pixels by day and 26,323 at night.
