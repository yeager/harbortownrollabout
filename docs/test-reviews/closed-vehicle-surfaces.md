# Closed surfaces on road vehicles 77–85

The Blender builders opt into backface culling after checking each unique mesh for open or inconsistently wound edges. A test triangle with an open perimeter stopped the build. Other specialist builders keep their previous defaults. On all nine GLBs, comparison against f3d402ac found byte-identical binary chunks. The only JSON changes were removal of doubleSided flags. Existing glass already used culling.

Blender game QA passed on all nine sources and nine reimported models. The [original mesh counts and accepted warnings](../model-reviews/city-and-course-vehicles.md) and [motorcycle review](../model-reviews/motocross.md) still apply. The closed joints keep their internal faces and coincident ends, and the exported vertices remain split for normal and UV seams. The closed_vehicle_surfaces test checked 102 imported surface instances. The everyday_cars, offroad_course and tuk_tuk scenarios passed.

## Isolated models

Linux, pinned Godot NG 26443087b, Compatibility, llvmpipe with eight worker threads, 960 × 760. For each vehicle in isolation, hold a 39° camera in a front three-quarter view and then a rear three-quarter view. Toggle only the opaque materials between double-sided (A) and backface culling (B). Use ABBA BAAB, four warm-up frames and 15 timed frames per block. The entries are medians of four block means per setting in milliseconds. Draw counts matched within each view.

| Vehicle | Front A | Front B | Rear A | Rear B |
| --- | ---: | ---: | ---: | ---: |
| Tuk-tuk | 7.41 | 5.52 | 7.08 | 5.37 |
| Performance 4x4 | 8.25 | 5.22 | 8.61 | 6.49 |
| Motocross bike | 6.17 | 4.12 | 6.65 | 4.22 |
| Trail buggy | 11.59 | 8.70 | 11.14 | 8.92 |
| Muscle coupe | 11.18 | 7.80 | 10.35 | 7.57 |
| Classic pickup | 11.23 | 7.60 | 10.54 | 7.85 |
| Trail SUV | 11.33 | 8.62 | 11.63 | 8.94 |
| V12 grand tourer | 10.18 | 7.89 | 10.48 | 8.16 |
| Stainless coupe | 10.75 | 8.33 | 10.76 | 7.96 |

Frame time fell 19.9–36.8% with a median reduction of 25.2% across these views. At most 12 RGB pixels changed per exterior capture. A separate close-up intersected the motorcycle controls and exposed their insides when culling was disabled. The [game camera checks](../verification/closed-vehicle-cameras.jpg) used both actual eye positions and the chase camera at the course, in ID order. The bike had two and five changed pixels at the two eye positions. Across all nine vehicles the maximum was 56 pixels in the pickup cockpit and two from behind.

## Parked vehicles

[Original left and revised right](../verification/closed-vehicle-lot.jpg). Seed 634, stationary city, six parked touring cars around (−456.9, −0.1, −76), 55° camera, 45 m far plane, offsets (−7, 3, 13) and (10, 1.3, −9) from a point one metre above the row centre. The views include other vehicles and city geometry. Thirty opaque materials alternated together. The paired images differed by 29 and four pixels.

With four blocks per setting (ABBA BAAB, 12 timed frames each), median block times went from 101.53 to 97.37 ms in front and 84.03 to 104.40 ms behind. A second run (BAAB ABBA ABBA BAAB, eight timed frames each) went from 99.68 to 93.80 ms in front and 91.98 to 101.10 ms behind. Draw counts matched within each comparison. The rear view regressed in both runs, with large timing swings even for the unchanged materials. These results do not establish a city-wide speedup or predict hardware GPU or Windows performance.
