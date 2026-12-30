# Station vehicle rendering

The [station profile](station-drive-draws-20261227.md) identified the parked bus and rally coupe among the most expensive nearby models. Combining parts previously changed what was visible. This pass keeps independent parts, transforms and visibility. It reduces rasterization work by rejecting back faces on closed opaque meshes during rendering. It does not reduce the submitted triangle count.

| Vehicle | Single-sided surfaces | Kept two-sided | Full-detail triangles on single-sided surfaces | Index buffers checked |
| --- | ---: | ---: | ---: | ---: |
| City bus | 275 | 95 | 55,408 | 1,378 |
| Rally coupe | 700 | 67 | 153,740 | 3,336 |
| Ambulance | 269 | 328 | 63,510 | 1,362 |
| Fire engine | 642 | 67 | 121,502 | 2,591 |

The [importer](../../tools/closed_enamel_import.gd) requires a connected shell with opposite edge pairs and positive volume at every detail level. A separate directed-edge and component-volume check passed on 8,667 index buffers. All 2,424 mesh instances retained their transforms, surface arrays, detail indices, finish names and albedo compared with d10d3ce5.

The first ambulance trial split shared materials inside the patient compartment and failed the fittings test. The [emergency vehicle importer](../../tools/emergency_vehicle_import.gd) now protects meshes used by the fixed trim groups. The original 16 patient fittings and 166 exterior parts still batch correctly.

## Checks

Run the [surface regression](../../tests/closed_vehicle_surfaces.gd) after reimporting the four GLBs, including the bus and coupe whose existing import scripts changed. The ambulance fittings and wheels, bus route, fire engine locker and paint workshop scenarios passed. All four vehicles started, moved, steered, braked and reversed through the gallery test.

## Rendering comparison

Godot NG 26443087b on Linux with Compatibility, Mesa llvmpipe, eight workers and a 960 × 760 Xvfb window. These measurements do not establish hardware GPU or Windows performance.

The chase replay used seed 74, daylight, adaptive resolution off, no HUD, throttle held and 632 fixed steps at 60 Hz. The vehicle, camera, traffic, tram and pedestrian trace matched. Draw calls and submitted primitives matched on all 120 rendered frames. RGB pixel differences at steps 117, 149, 337, 369, 599 and 631 were 5, 4, 6, 9, 7 and 13 respectively. The candidate run resolved two seat textures by path in the temporary import. Reimporting with the original texture sidecars removed the UID warnings and passed the same geometry checks.

Separate runs gave median frame times of 468.48 → 667.68, 344.39 → 553.24 and 363.76 → 413.89 ms for steps 118–149, 338–369 and 600–631. Concurrent CPU load varied substantially on this software renderer. The separate runs showed a slowdown and cannot isolate the effect of this change.

### Alternating isolated views

For each view, the camera followed the same short lateral movement under directional shadows at 39° FOV. The old and revised imported scenes alternated in ABBA BAAB order. Each block used four settling and eight timed frames. Times are median block means in milliseconds. The last column counts changed RGB pixels in the same order as the views.

| Vehicle | Front quarter | Side | Rear quarter | Close | Changed pixels |
| --- | ---: | ---: | ---: | ---: | --- |
| City bus | 63.73 → 56.55 | 64.74 → 57.73 | 52.6 → 44.15 | 53.42 → 49.81 | 4, 15, 2, 11 |
| Rally coupe | 91.28 → 73.06 | 81.92 → 62.96 | 53.69 → 43.86 | 87.18 → 73.82 | 10, 1, 12, 6 |
| Ambulance | 101.01 → 73.03 | 92.02 → 80.22 | 87.22 → 82.18 | 107.71 → 94.56 | 2, 14, 4, 3 |
| Fire engine | 97.89 → 93.61 | 99.02 → 93.4 | 96.22 → 79.26 | 130.07 → 113.68 | 17, 11, 16, 10 |

### Alternating station views

A separate run switched only the culling mode on 111 imported finishes at three fixed replay positions. The scene used those finishes on 2,906 parts. ABBA BAAB blocks had three settling and six timed frames. The first block at step 149 still submitted 20,877 draws compared with 16,325 later. Excluding the first A/B pair at **each** stop to compare stable draw counts yielded 511.31 → 516.71, 445.99 → 436.37 and 328.03 → 346.52 ms respectively. The full eight-block medians were 484.91 → 542.01, 449.72 → 438.13 and 347.18 → 356.93 ms. RGB differences were 4, 9 and 13 pixels.

All sixteen isolated views improved by 4.4–27.7%. The city comparisons were mixed, with high variability within each setting. There is no demonstrated overall FPS gain. The rally coupe wheel lining was tested separately after these comparisons.
