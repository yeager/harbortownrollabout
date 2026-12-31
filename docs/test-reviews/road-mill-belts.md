# Road mill moving belts

Baseline 58f65d3f. The [parked vehicle experiment](parked-additional-held-20261212.md) left timing uncertain. The driven mill has an additional cost. Each step moves 144 individual track shoes and up to 37 conveyor cleats. Use one MultiMesh per moving loop with a fixed bound covering the end arcs and the rotated corners of the link. Retain the original boxes and finishes. Parked models retain their separate nodes.

## Local comparison

Godot NG 26443087b on Linux with AMD Raphael, Compatibility, 960 × 760 under Weston and Xwayland. Select the mill from the menu with seed 74. Pause simulation, hide the HUD and mission marker and advance only the five loops. Use the original advance function with individual nodes (A) or the new function with instance transforms (B), sharing the same wheels, materials and camera. Each step moves the tracks 41 mm and conveyor 27 mm. This isolates animation and rendering with the city present.

Use a 52° camera with 45 m range. Front and night views target local (0, 1.4, −1) with offsets (−6, 3, −8) and (5, 2, 7). The first track uses an outward offset of 2 m, 0.36 m up and 0.45 m back. Conveyor offset (1.7, 2.2, −2.5) from the belt centre. Warm 25 frames per view. Alternate ABBA BAAB followed by the inverse, then reverse the order on a fresh launch. Reset belt and wheel phases and settle six frames before each block of 48 animated frames. Report medians of eight block means per variant and view. CPU time covers the five advance calls. Frame time includes rendering.

| View | Draws A → B | CPU µs A → B | CPU µs reversed | Frame ms A → B | Frame ms reversed |
| --- | --- | --- | --- | --- | --- |
| Front | 4530 → 4178 | 148.8 → 112.0 | 141.2 → 101.2 | 6.660 → 6.772 | 6.855 → 6.891 |
| Track | 1411 → 1260 | 169.8 → 135.7 | 159.9 → 127.9 | 5.739 → 5.691 | 5.718 → 5.747 |
| Conveyor | 5240 → 4867 | 145.3 → 107.2 | 164.0 → 114.9 | 6.768 → 6.606 | 7.209 → 6.682 |
| Night | 2499 → 2147 | 147.2 → 118.4 | 143.6 → 96.6 | 6.251 → 6.138 | 6.349 → 6.127 |

Loop CPU time fell about 20–33% across the eight comparisons. The front view took slightly longer overall in both orders. The conveyor and night views improved. A separate headless test overlapped part of the second launch. The draw reduction repeated in both orders. These measurements establish lower belt animation cost on Linux. Overall driving FPS and Windows performance remain open.

![Driven mill, crawler, conveyor and night views](../verification/road-mill-belts.jpg)

At step 48 the conveyor and night RGB pairs matched exactly. The track differed by one pixel and the front view by 150 of 729,600 pixels. Of these, 149 lay on a background car. The two remaining single pixels changed with capture order. No lost shoes, gaps or missing cleats were visible. The dark roller faces still lack detail. Keep the existing visual score.

Use tests/road_milling_resume.gd to check the original meshes and finishes and the full work sequence. With a graphical renderer it also compares each link transform and bounding box against the individual nodes at rest, through turns, in reverse and after wraparound. Zero travel skips track uploads during driving.

The full scenario passed headless with the default timeout and graphically with the test deadline extended from 50 to 160 seconds for the local run. Both completed the checkpoint reset.
