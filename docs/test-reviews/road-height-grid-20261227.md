# Road height lookup on AMD Linux

Godot NG 26443087b, baseline bb1163a1. The 480-sample headless drive put traffic, movement and pedestrians at 2.156, 1.600 and 1.471 ms median respectively. All use ground heights. Only the driving surface index changed. Walking obstacle and junction cells stay at 16 m.

A temporary recorder collected both double precision inputs to every `_surface_height` call during 180 measured updates of `tools/update_phase_profile.gd -- --drive --samples=180` after ten warmup updates. Replaying all 9,622 pairs against the same 529 surfaces gave identical height arrays. The probe varied the road cell size at runtime in ascending and descending blocks, rebuilding before each replay. Lookup times include storing the results.

| Cell width | Cells | Candidates | Median replay ms | Median rebuild ms |
| --- | ---: | ---: | ---: | ---: |
| 16 m | 734 | 54663 | 11.127 | 0.902 |
| 8 m | 2858 | 36665 | 9.856 | 2.496 |
| 4 m | 11129 | 29377 | 9.374 | 8.277 |
| 2 m | 43634 | 23714 | 8.797 | 27.156 |

At 8 m the replay took 11.4% less time, about 7 microseconds saved per measured update. Smaller cells cost substantially more memory and rebuild time when paving completes. No whole-frame FPS claim.

With the production constant, `tests/road_height_grid.gd` matched the full scan at 13,225 samples including seam tolerance boundaries. `tests/paving_job.gd` passed through save and resume. The 480-sample drive matched the original vehicle and tram hashes with 16 traffic vehicles and four tram road cars.

At 960 × 600 on llvmpipe the first held view changed even between two identical exhaustive scans during startup. After one extra 18-draw settling block, exhaustive and indexed chase views matched byte for byte at x = −496, −488 and −480 m on the eastbound lane.
