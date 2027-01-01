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

## Radeon driving replay

Rejected for the game. A separate diagnostic build of Godot NG 28e967b39 tested a 0.5 px bound on opaque, rigid, non-emissive StandardMaterial3D mesh instances in the main Compatibility colour pass. Shadow passes stayed intact. The bound used the transformed box diagonal, nearest sphere depth and off-axis projection. The installed engine was unchanged.

Linux, Ryzen 9 9950X3D integrated Radeon, Mesa 26.2.4, private Weston, 960 × 760 at scale 1, 155 occluders, seed 74. The station profile toggled only the filter, leaving the station wall on. Two warm-up blocks captured images. Each of 16 timed blocks replayed 48 frames, skipping the initial 16 for timing. The table shows medians of eight block means per condition from the [raw samples](radeon-small-parts.csv). Night reversed the order and changed the lighting, so compare only within rows. All three runs had the same actor transform trace beginning 7671ae62c493.

| Lighting | Step | Frame ms off → on | Draws off → on |
| --- | ---: | ---: | ---: |
| Day | 330 | 54.50 → 55.25 | 16085 → 15259 |
| Day | 390 | 48.69 → 52.28 | 14628 → 14067 |
| Day | 450 | 49.98 → 48.27 | 14892 → 14483 |
| Night | 330 | 66.52 → 72.59 | 11333 → 10529 |
| Night | 390 | 78.39 → 80.11 | 9538 → 8966 |
| Night | 450 | 64.78 → 67.20 | 7706 → 7297 |

Draw counts fell 2.75–7.09%. Only one median frame time improved. Other workstation activity and high memory pressure limit precision. There is no consistent speedup or Windows result.

Nine moving frame pairs per lighting condition showed differences around distant traffic, fencing and the helicopter. To isolate changes from animation, hold each daytime pose for 20 frames per state in the sequence off, off, on, on, off. Every same-state comparison was pixel-identical. Switching the filter changed 0–5 pixels per held pose with a peak channel difference of 170/255. The larger differences in moving captures cannot all be attributed to this filter. Keep distant details visible.

## Null-draw CPU and motion follow-up

Run before the Radeon result above was known, and it does not change that decision. A separate Godot NG b1d0a1c9 build tested every instance in the perspective colour pass, including emissive parts and MultiMeshes, before light pairing. The Radeon build covered only opaque, rigid, non-emissive meshes, so the draw reductions differ.

For CPU timing, GL draw entry points were replaced with empty functions. This leaves culling, sorting and state changes but omits the driver's per-draw cost. Two-core cloud machine, game de40178, 960 × 760, 0.5 px, one process per view, 240 frames per variant per run. Median ms, off → on:

| View | Draws | First order | Reversed order |
| --- | --- | --- | --- |
| Spawn street | 19,159 → 16,491 | 35.3 → 32.0 (−9.5%) | 35.3 → 33.1 (−6.2%) |
| Spawn street, reverse | 18,209 → 15,596 | 30.5 → 27.8 (−8.8%) | 31.0 → 28.0 (−9.6%) |
| West avenue | 13,758 → 11,390 | 27.3 → 24.0 (−11.9%) | 26.2 → 24.3 (−7.5%) |
| Tram station | 22,261 → 17,450 | 47.2 → 39.8 (−15.7%) | 45.7 → 40.3 (−12.0%) |
| Bakery cross | 9,771 → 9,507 | 29.9 → 29.6 (−1.0%) | 27.8 → 27.6 (−1.0%) |
| Practice yard | 18,631 → 14,208 | 43.2 → 39.2 (−9.3%) | 45.4 → 39.8 (−12.2%) |
| Night spawn street | 18,916 → 16,242 | 50.5 → 46.3 (−8.3%) | 46.3 → 45.2 (−2.3%) |
| Night west avenue | 13,415 → 11,047 | 27.6 → 24.1 (−13.0%) | 31.7 → 29.0 (−8.5%) |

All sixteen medians fell, but block medians overlapped in twelve runs.

Three paused 60-step camera moves, one by day and two by night, changed a median of 4–6 pixels per frame and at most 13 of 729,600. The largest connected change was two pixels. Peak channel difference was 245/255, so single bright points still vanish.

The Radeon samples vary widely within one variant, for example 29.4–59.0 ms with the filter off at day step 390, so they rule out a clear gain there without proving a loss. Repeat on the RTX 5070 Ti, where CPU submission may matter more, before considering an engine setting again. The engine change is unpublished.
