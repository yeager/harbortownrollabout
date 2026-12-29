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

## Standing barley visibility

Compared with 4e3c5948, the field uses 16 patches of eight rows by 20 slots. Each patch has 480 stems and 480 ears. All patches share the same two source meshes and keep the original world-space wind, with a 0.2 m culling margin. Cut straw still uses the original field index for colour.

Repeat the paired graphical checks above with shared debris and alternate only the standing crop. Use a 45 m camera far plane for the close views. Add a 180 m far plane overview from local (-18, 50, 45) towards (-18, 0, 8). Both orders produced identical transforms and colours for every stem and ear across the two implementations. The final RGB captures differed at 0–43 of 729,600 pixels per pair. No missing bands were visible.

| View | Fewer primitives | Extra draws | First ms | Reverse ms | Changed pixels in each run |
| --- | ---: | ---: | ---: | ---: | ---: |
| Tractor front | 1,051,200 | 0 | 68.86 → 32.05 | 67.34 → 29.86 | 3 |
| Front wheel | 630,720 | 18 | 98.84 → 73.44 | 94.79 → 75.28 | 0 |
| Three cut sections | 911,040 | 6 | 78.52 → 47.70 | 73.24 → 42.43 | 4 |
| Full load | 911,040 | 6 | 76.58 → 47.42 | 77.92 → 50.78 | 4 |
| Field overview | 0 | 45 | 107.45 → 107.14 | 167.58 → 180.74 | 43 |

The full-field view cannot skip geometry and was slower in the reverse run. The two overview runs varied considerably. Keep this view in future hardware comparisons.

Repeat the moving combine protocol with both fields cut in sync and shared visible debris. All 18 checkpoints matched across orders, ending at 11.157 m with nine sections harvested. Mean times fell from 161.93 to 147.85 ms and from 159.45 to 141.13 ms. The pooled rate rose from 6.22 to 6.92 FPS (+11.2%) over 160 timed frames per version on Linux llvmpipe. Hardware and Windows performance remain unmeasured.

The headless and graphical harvest delivery tests passed. Headless resume verified one delivery and a fresh crop after reopening. The graphical profile switch preserved independent progress for Axel and Alma.

## Indexed barley ears and shared stem surfaces

Compare with 1326afc3 using the standing barley protocol above. Index the ear after normal generation, retaining 98 triangles and reducing stored vertices from 294 to 162 per ear mesh. The five-sided stalk has a buried base. Removing the lower cap saves five triangles per stem. Store stalk colour in the mesh and draw it with the leaves. Each patch now needs two draws instead of three. All 16 patches share the same two source meshes.

| View | Fewer draws | Fewer primitives | First ms | Reverse ms | Different RGB pixels first / reverse |
| --- | ---: | ---: | ---: | ---: | ---: |
| Tractor front | 1 | 2,400 | 38.26 → 36.05 | 31.36 → 31.34 | 3 / 3 |
| Front wheel | 7 | 16,800 | 93.32 → 76.68 | 83.31 → 77.38 | 0 / 0 |
| Three cut sections | 3 | 7,200 | 45.29 → 40.52 | 48.92 → 48.21 | 3 / 2 |
| Full load | 3 | 7,200 | 56.85 → 55.20 | 41.84 → 39.43 | 2 / 2 |
| Field overview | 16 | 38,400 | 227.61 → 209.47 | 140.14 → 144.67 | 29 / 29 |

All 7,680 pairs of stem and ear transforms and instance colours matched in each fixed view. No missing plants were apparent. The overview lost time in the reverse run despite fewer draws and primitives. Compare timings within each run because absolute software-rendering speeds varied.

Both moving combine runs reached 11.157 m with nine sections cut. All 18 checkpoints matched. Mean milliseconds per frame fell from 176.83 to 172.02 and from 176.95 to 159.83 in reverse order. Over 160 timed frames per version the pooled rate rose from 5.65 to 6.03 FPS (+6.6% using unrounded times). This measures the pinned Linux llvmpipe setup only. Hardware and Windows performance remain unverified.

The graphical and headless harvest delivery scenarios passed with checks for mesh sharing, surface counts, triangle counts and ear vertex budget.
