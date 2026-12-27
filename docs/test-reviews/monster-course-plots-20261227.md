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
