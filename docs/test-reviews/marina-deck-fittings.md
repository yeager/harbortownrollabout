# East marina deck fittings

Base 65c5ad77. The [open boat reference](https://www.finedesign-marine.co.uk/northmaster-585-open.html) illustrates the windscreen, steering console and separate bench. The visual target here is the original game geometry. Compare the same seven boats at the eastern pontoon.

Group the rigid windscreen frames with the benches on the two open boats and with the canopy supports and mounting plates on the other five. Each group moves with one hull. Build collision bounds first. Transparent panes, fabric, hatches, controls, engines, cleats and ropes remain separate. The number of rigid parts submitted as individual nodes falls from 222 to seven, with 25 material surfaces. Each straight ten-sided canopy tube retains both caps and drops four redundant rings. This removes 4800 triangles over the 60 tubes.

## Images and bounds

Run the pinned Linux Godot NG 26443087b Compatibility renderer on AMD Raphael with fresh profiles, 960 × 760, adaptive resolution off, seed 74 and traffic colour offset zero. Freeze the city, hide the HUD, set the water clock to 18.5 s and update moorings at zero delta. Use a 52° camera, looking at boat index 2 plus 0.8 m vertically for the open boat or index 3 plus 0.7 m for the covered one. Offsets below are relative to that aim. Settle twelve frames. Repeat views 0 and 1 at night. Count pixels where the largest absolute RGB channel difference exceeds ten.

| View | Aim | Camera offset (m) | Draws before → after | Primitives before → after | Pixels |
| --- | --- | --- | ---: | ---: | ---: |
| 0 | Open | 2.5, 2, −2.5 | 1263 → 1112 | 274790 → 273938 | 32 |
| 1 | Covered | −3, 1.3, 1.5 | 1852 → 1693 | 1196429 → 1192973 | 3 |
| 2 | Open | −1, 1.5, 3.8 | 2274 → 2069 | 855049 → 851329 | 138 |
| 3 | Covered | −14, 6, −14 | 3295 → 2947 | 1231512 → 1223832 | 1 |
| 4 | Covered | 4, 4, 0 | 1305 → 1253 | 330358 → 330766 | 0 |
| 5 | Covered | −21, 9, 4 | 3087 → 2708 | 1030843 → 1022179 | 1 |
| 6 | Open, night | Same as 0 | 652 → 488 | 558677 → 556529 | 25 |
| 7 | Covered, night | Same as 1 | 1328 → 1247 | 1098099 → 1097355 | 3 |

View 4 submits 408 more primitives due to coarser culling. In the largest difference crop, the bench shadows shifted slightly at the seat bases. At most two pixels per view differed by more than 40 levels. The source and final hull bounds matched at all seven berths. The boat_wakes scenario checks bounds to 0.1 mm, opaque surfaces, triangle counts and independent glazing.

## Timings

Use the same renderer and camera setup. In a single paused city alternate between the original parts and the grouped meshes by attaching only one set to each moving hull. Restore four rings on the original tubes and individual paint resources on the original boxes. Repeat the same waves in every block by setting the clock to 18.5 + step / 60 seconds and calling _update_moorings(0). Measure wall time through frame_post_draw. A is original and B is grouped. The first launch uses ABBA BAAB and views 3, 0, 1, 5. The second reverses the views and uses BAAB ABBA. Skip twelve frames and measure 52 per block. The following figures are means in milliseconds.

| View | First launch A → B | Second launch A → B |
| --- | ---: | ---: |
| 3 | 9.209 → 8.972 | 8.599 → 8.321 |
| 0 | 6.189 → 6.294 | 6.559 → 6.588 |
| 1 | 9.295 → 9.040 | 9.256 → 9.580 |
| 5 | 8.722 → 8.448 | 8.283 → 7.926 |

Both wide views improved in both orders. The open boat close-up slowed by 0.03–0.11 ms and the covered close-up was mixed. The initial grouping trial with four rings also had mixed close timings.

## Moving camera

[Block measurements for both experiments](marina-deck-fittings.csv). Repeat both orders with a 24 m camera pass. Use the covered boat aim above as origin. Move from z = −12 to +12 m at offset (−19, 6, z), looking at (0, 0, z/2). Each block includes 24 settling frames followed by 180 measured frames. Include camera placement in wall time. Pool 720 measured frames per variant per launch and divide 1000 by mean milliseconds for FPS.

| Order | Mean ms A → B | p95 ms A → B | FPS A → B |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 9.767 → 9.463 | 12.370 → 11.282 | 102.4 → 105.7 |
| BAAB ABBA | 9.783 → 9.720 | 12.106 → 11.780 | 102.2 → 102.9 |

The second gain was small. Headless checks overlapped timing runs, so background load may have varied. These measurements cover the Linux marina scene only. City driving and Windows performance remain unmeasured here.

The pinned Linux scenarios `boat_wakes`, `water_exit`, `ferry_passenger` and `steering_rake` passed, including wake response, both ferry crossings and boat helms.
