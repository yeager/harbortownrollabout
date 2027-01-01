# Dirt course and job plots

In 0.3.11 the grid used the highest driving surface at the tire patch. The hay plot raised that surface to 0.120 m above the datum while the dirt mesh was at 0.025 m. The forestry plot also crossed the bend. Moved both plots to the western edge of the farm. Machines, crop rows and saved progress use plot-local coordinates.

The countdown test now compares the four tire bottoms to the course directly. Five lateral samples at each of 720 positions compare the effective driving height to the course within 2 mm. Reviewed software OpenGL views of the grid and both plots. The first proposed hay site overlapped the museum and failed collection, so it was discarded.

Linux headless checks passed for monster_course, round_baler_job, forestry_harvester_job and workplace_selection. Separate processes saved each job with Alma on the 0.3.11 source and resumed on the relocated plots. Both preserved the local machine position within 2 mm and responded to input.

## Index order experiment

On the same track geometry the pinned meshoptimizer model predicted 35,360 versus 21,846 vertex transformations with a 16-entry cache. A fixed camera at the start on Linux llvmpipe, 960 × 600, yielded these elapsed microseconds per 12 frames after three settling frames per switch.

| Order | Block 1 | Block 2 | Block 3 | Block 4 |
| --- | ---: | ---: | ---: | ---: |
| Original | 514974 | 493109 | 449761 | 446388 |
| Reordered | 512324 | 514487 | 441630 | 456315 |

Sequence ABBA BAAB. This experiment used the intermediate plot layout. Nine pixels differed by at most two channel levels. The timings do not establish an improvement. Retained the original indices. Revisit only with evidence of a vertex bottleneck on hardware.

## Suspension sample reuse

On a level chassis the second pass can use the four individual wheel heights already sampled in the first pass. Any difference between the axle averages still requires pitching the chassis and sampling again. No values persist between updates.

Compared 7e504b61 and the candidate on the same live player model under Linux Godot NG 26443087b. Sampled 720 equally spaced positions around the lap in both lanes at ±3.3 m. Running the fits consecutively without restoring wheel transforms produced a mismatch. Restoring identical wheel inputs before the second fit gave exact model and four-wheel global transforms at all 1,440 positions. Across twelve alternating-order pairs of full sweeps, the median cost per fit fell from 41.65 to 36.75 µs. The headless harness called the game's terrain and axle methods through an external script. This measures isolated processing time only.

The grid, ramp and banked turn at distances 7, 34 and 88 produced byte-identical paired 960 × 600 software OpenGL images. The monster_course and cushion_party scenarios passed, including jump landings and replay.

## Axle pose reuse

The earlier level-ground change saves terrain samples. The remaining axle solver still transformed the same hubs twice and repositioned all nine parts on each unchanged axle. The new pass partitions the hubs once and reuses an axle only when its local pivot transform matches exactly and its active mount array is the same object. Changing between the blue pickup's narrow mounts and the cockpit's wider mounts still forces a solve. The three columns of the stretch basis now use explicit vector expressions.

An external headless replay compared eb2d940d and the revised solver in one game instance on Linux AMD Godot NG 26443087b. Each isolated block covered 945 updates including wheel offsets. The sweep crossed three offsets on each side (−360, 0, +300 mm) with three longitudinal shifts (−100, 0, +100 mm). All 18 hardware transforms matched exactly across the 27 poses. After four warm-up blocks, eight blocks per implementation in alternating order gave the following medians.

| Suspension input | Original µs | Revised µs |
| --- | ---: | ---: |
| Both axles moving | 28.96 | 24.46 |
| One axle moving | 20.37 | 11.92 |
| Both steady | 19.21 | 4.23 |

A second test moved the fitted truck through 720 positions per lane at ±3.3 m. It included chassis placement, terrain heights, pitch and wheel travel. An exploratory run shared cores with a race scenario and did not restore identical wheel inputs. It gave inconsistent times and was excluded. The paired checks restored identical wheel transforms at the beginning of each sweep and cleared the pose cache. Each run discarded four warm-ups and timed sixteen complete sweeps per implementation on cores 10–13. Median CPU time per position fell from 52.70 to 47.16 µs with a separate scenario on other cores. Reversing the measured order with no other game instance took 44.77 versus 39.71 µs. These are isolated CPU savings. They do not establish an overall frame rate gain or Windows performance.

Both replays compared 36,000 global transforms. The chassis, all four wheels and both pivots matched exactly. Reusing the local pose avoids repeating the conversion through world coordinates. Of the 25,920 attached part transforms, 586 differed, with maximum origin difference below 0.132 mm and maximum basis column difference below 0.00000026.

Ten paired 960 × 760 Linux AMD Compatibility views of the fixed poses matched pixel for pixel, including a crossed axle at night. One camera was obscured by the rival. The [six additional moving-course comparisons](../verification/monster-mount-replay.jpg) target samples where part origins differed by over 0.06 mm. Left to right, the columns show original, revised and tenfold amplified maximum absolute RGB differences. OpenCV found 2, 5, 10, 3, 2 and 1 pixels respectively over 12 levels in the full frames. No visible separation at the spring seats or wheel hubs was observed.

The stock and fitted monster course scenarios passed, including jump landings, rival suspension, the winner's prize and save restoration. The fitted test also switches the mount layout on one axle at a time without moving any hubs. The cushion party scenario passed through replay.
