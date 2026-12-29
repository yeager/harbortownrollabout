# Render only harvested stubble and straw

At d4cd9459 each of the two debris MultiMeshes submitted 7,680 instances whenever the barley field bounds entered the frustum, even while the whole crop stood uncut. Most debris was placed below the field. This affected the neighbouring round baler activity, where the tractor front inspection crossed the field bounds behind a wall.

Keep all standing crop indices stable. Append 30 stubble and straw pairs per harvested section to separate buffers with capacity for the 12-section load. The original plant index determines straw colour. Reset the two visible counts before applying a validated restore and when starting a new crop. A full load now submits 360 instances per debris type. The standing plants in cut sections still move below ground.

## Paired graphical checks

Linux on the AMD workstation, pinned Godot NG 26443087b, Xvfb software OpenGL, eight llvmpipe threads, 960 × 760. Start the round baler job with seed 74 and freeze the simulation and barley wind. Add the previous field at the same transform and switch only the two debris layers. Keep the standing field shared. Use ABBA BAAB, then invert the order with fresh settings. Warm four frames and time eight in each block. Values are mean milliseconds per rendered frame over four blocks per version per run.

| View | Fewer primitives | First run old → new | Reverse order old → new |
| --- | ---: | ---: | ---: |
| Tractor front | 460,800 | 87.61 → 72.90 | 79.34 → 68.59 |
| Front wheel | 460,800 | 130.97 → 100.62 | 116.75 → 98.14 |
| Three cut sections | 455,400 | 86.63 → 78.75 | 85.18 → 75.85 |
| Twelve cut sections | 439,200 | 92.94 → 87.72 | 82.81 → 76.01 |

[Four views](../verification/harvest-debris.jpg) in table order. The last RGB frames matched exactly in all eight comparisons. The partial and full field comparisons also checked the stubble and straw transforms and straw colours against the old field indices. The close camera was at field-local (−37, 2.4, 6), looking at (−36, 0, 2). Cut sections 3 to 6 across rows 3 to 5 in column order.

## Moving combine

[Drive checkpoints](../verification/harvest-debris-drive.jpg) show the normal combine camera and HUD at steps 24, 120 and 216. Start the combine workplace with seed 74 and hold the accelerator. Disable automatic processing and advance the main game once per rendered frame with 1/60 s simulation steps. Keep the two debris representations synchronized in both modes. Include the main update and time through frame_post_draw. Discard two 12-frame warmup blocks. Alternate the two render paths for 16 more blocks in the same orders as above. Exclude the first two frames of each block after switching. Each run therefore measures 80 frames per path. The displayed rates below are reciprocals of mean frame times. They characterize this controlled software-rendered drive, not unrestricted hardware performance or Windows.

The harvest_delivery scenario passed headlessly and graphically, including unloading and replanting. The headless --resume-harvest scenario confirmed partial harvest recovery and a single delivery. The graphical --harvest-profiles scenario confirmed independent crop state for Axel and Alma. The regression checks submitted counts even without a graphics device. With a graphical renderer it also checks all standing positions and the packed stubble and straw locations.

| Drive | Original ms | Revised ms | Original FPS | Revised FPS |
| --- | ---: | ---: | ---: | ---: |
| First order | 194.14 | 170.08 | 5.15 | 5.88 |
| Reverse order | 162.26 | 143.46 | 6.16 | 6.97 |
| Pooled | 178.20 | 156.77 | 5.61 | 6.38 |

All 18 block endpoints agreed on distance from the starting point and number of sections cut. Both runs ended at 11.157 m with nine sections cut. The first run overlapped part of a separate graphical test on different CPU cores. Compare within each run. Both orders improved despite different absolute speeds.
