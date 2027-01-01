# Soil draw order and engine small-part trials, 2027-01-01

Two-core cloud machine, pinned Godot NG 26443087b unless stated, Linux Compatibility on llvmpipe, 960 × 760, full city loaded and paused, seed 74, fresh profiles. Order ABBA BAAB, then the reverse in a new process. None of this establishes Radeon, RTX or Windows frame rates.

## Soil render priority (rejected)

Base 44cada74. `soil_finish.render_priority = 1` against 0 with material identity preserved. Sites: spawn street, west avenue, tram reservation, east shore grass, monster course, practice yard, practice verge from above, winter avenue and winter tram, the last two with 0.85 snow cover. 80 timed frames per variant per site per run.

Median frame time changed between −7.2% and +6.5% with overlapping blocks at every site. Only the high practice verge view improved in both orders (−7.2%, −3.7%). Both winter views were slower in both orders (+4.0% and +5.0% on the avenue, +6.5% and +2.2% at the tram stop). One to 21 pixels changed at seven of nine sites. Draws and primitives were identical. Do not repeat.

## Engine: skip instances below a projected size (candidate, unpublished)

Diagnostic build of godot-ng ad4d54a76d. In the main colour pass, instances whose bounding-box diagonal projects below a threshold are skipped. Shadow passes are unchanged.

| Threshold | Draw calls | Pixels changed of 729,600 |
| --- | --- | --- |
| 0.5 px | −3% to −22% | 0 to 7 |
| 1 px | −6% to −40% | 7 to 33 |
| 2 px | −11% to −55% | 25 to 211 |

With Mesa's no-op driver, which leaves culling, sorting and draw submission, median frame CPU time fell 9–15% at 0.5 px and 19–29% at 1 px in the three views that completed (spawn street by day and night, west avenue at night). Every candidate block was faster than every control block. The no-op driver aborted before the other five views.

Changed pixels are few but strong, up to full brightness at night, so distant lamps can lose a glint. Cameras were still, so popping in motion is untested. Needs a driving-route comparison on a real GPU before any engine change.

## Engine: logarithmic opaque depth layers (no demonstrated gain)

Same diagnostic build. The opaque sort key has 16 linear depth layers. Spreading them over seven octaves cut shaded fragments 29% at the tram station (1,401,580 → 991,663) and changed them by under 2.5% in five other views. Frame time moved between −4.8% and +9.6% with overlapping blocks, and 3 to 297 pixels changed.
