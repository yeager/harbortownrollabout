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
