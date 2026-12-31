# Glasgården arcade

[Original left and revised right](../verification/glasgarden.jpg). The rows show the street, rear, midnight approach and entrance. This arcade is separate from the larger shopping centre. [Atrium Ljungberg’s Sickla Galleria entrance](https://www.al.se/press/nyheter/2026/nya-butiksetableringar-starker-sicklas-utbud/) provided a local comparison for wide glazed shop bays, brick colour, projecting canopy and contrasting lettering. Glasgården is fictional.

The 3 cm horizontal opening under the upper storey exposed daylight along the rear and sides. The revised shell meets the walls at 3.25 m while keeping its roof height. Five rear windows now break up the blank wall. Four shopfronts and five upper front bays share their finish with the rear windows. Each bay has a continuous surround and evenly spaced divisions. The upper panes have stable blind heights and occupancy. The central passage remains open.

Initial provisional **55/100**. Shape 60 for the recessed arcade and continuous canopy. Detail 60 for the recessed displays, glazing, downpipes, benches and lamps. Colour 65 for legible lettering and warm and cool contrasts. Material 55 for continuous brick courses with recessed mortar, limited by opaque glazing with simulated reflections. Likeness 55 for the broad entrance rhythm with simplified sides. In-game 65 for clear wayfinding and walkable entrances. The shopping test checks both automatic entrances, twelve parking spaces, all fourteen bays, front clearance and the wall joint.

## Rendering

The former 40 boxes become two fixed meshes with 14 panes and 42 mullions. Glass uses 28 triangles. The full window assemblies use 336 triangles, down from 480 even with five new rear bays. The front strips and four edge returns per bay omit the solid backing hidden by glass.

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760. The first version used solid frame boxes and apartment glass. Separate paused city launches with a 52 m far plane, six settling frames and twelve measured frames per camera were slower in all four views. A follow-up switched between the original window code from 50815644 and the new meshes in one paused city, keeping the repaired wall in both. Three ABBA rounds per view, four settling and eight measured frames per block.

The initial paired version cost an additional 1.24, 0.38, 0.56 and 3.22 ms per frame respectively. Moving the sky gradient to the vertices reduced the entrance penalty to 0.90 ms. This uses a fixed canopy shade and a time-dependent tint. Direct light and real reflections do not affect these opaque panes. A flat border trial left gaps at grazing angles, so the final version closes all four edges.

| Final paired views | Draws | Mean ms | Faster pairs |
| --- | --- | --- | --- |
| Front | 1225 → 1149 | 34.80 → 34.98 | 2/6 |
| Rear | 1728 → 1652 | 33.17 → 33.15 | 4/6 |
| Night approach | 632 → 594 | 41.09 → 41.08 | 4/6 |
| Night entrance | 712 → 645 | 43.44 → 41.67 | 5/6 |

Only the night entrance showed a sizeable mean improvement. The other three views were close. This does not establish a general frame rate improvement.

## Brick and canopy

[Before at left and after at right](../verification/arcade-brick.jpg). The reference above guided the warm clay and light joints. The six wall sections share world-aligned courses with a 3 mm simulated recess. Six steel plates fill the 5 cm gap between the columns and soffit. One mesh combines the plates, eight drainpipe straps and ten light caps. The night approach shows light across the paving and the close view retains readable lettering. The lamps remain unchanged.

On Linux Godot NG 26443087b Compatibility at 960 × 760 with eight llvmpipe workers and a paused city, the four views went from 1149 to 1115, 1652 to 1624, 594 to 577 and 645 to 623 draws. Separate launches had variable CPU load and three slower views. A second test held metalwork fixed and alternated flat A and brick B on all six walls in ABBA BAAB order per view with three settling and ten measured frames per block.

| View | Mean ms flat → brick | Median block ms flat → brick |
|---|---:|---:|
| Front | 43.06 → 43.63 | 43.22 → 43.14 |
| Rear | 45.88 → 45.83 | 45.55 → 46.51 |
| Approach | 45.95 → 45.28 | 45.42 → 46.15 |
| Entrance | 46.35 → 45.83 | 45.61 → 45.43 |

The paired results show no consistent timing advantage for either material. The revised material earns five points for surface detail. No gameplay or Windows speedup is inferred.

## Ceramic displays

[Day and night comparison](../verification/glasgarden-displays.jpg) with the original on the left. The [shop window reference](https://bannerprintingltd.co.uk/shop-window-display-ideas/) informed the stepped platforms and lighting. The original vector illustration uses pendant lights, glazed vases and terracotta bowls. The four lower panes project the illustration 36 cm behind the frame as the camera moves. The outer bays mirror the arrangement and the two shops have different colour temperatures. All four still share the same composition and the merchandise occupies one simulated depth plane. Detail rises from 55 to 60. Material and likeness remain at 55.

The shopping centre test checks the mipmapped texture, all sixteen display corners, exclusion of the upper and rear windows, entrance clearance and both automatic doors. The existing glass mesh still uses 28 triangles. The additional 768 × 448 texture uses mipmaps to reduce distant shimmer.

On pinned Linux Compatibility with eight llvmpipe workers at 960 × 760, the frozen city alternated revised and original materials in BAAB ABBA order. Four settling frames and twelve timed frames per block gave 48 samples per material per view. The earlier inverse-matrix trial was slower in four views. The final shader uses the rigid facade transform and a flat tint. It matched that trial within two RGB levels but still cost time versus the original plain glass in all five views.

| View | Draws both | Original mean ms | Display mean ms |
|---|---:|---:|---:|
| Front | 693 | 36.92 | 37.63 |
| Oblique | 741 | 57.68 | 59.76 |
| Street | 727 | 48.54 | 51.26 |
| Night entrance | 375 | 48.02 | 48.82 |
| Night close | 384 | 37.95 | 43.19 |

The first night close block took 58.85 ms per frame and the three subsequent display blocks averaged 37.66 to 38.43 ms. Keep that outlier in the reported mean. These are paused views, with no evidence of a driving FPS gain.

## Arcade occlusion

The first trial shared the curtain and display tint and reused UV for the projected coordinates. On an isolated glass layer the median oblique block rose from 2.46 to 3.17 ms and front from 2.64 to 3.04 ms. The shader remains unchanged.

Two subsequent trials on the same isolated glass layer also failed to improve both targets. With flat curtain colour and blind depth and vertex reflection scaling, mean oblique and street frame times rose 5.1% and 2.2% respectively. With a vertex-relative blind edge and flat curtain colour, oblique rose 6.6% and street fell 5.1%. The second run overlapped other CPU work. Neither result warrants changing the shader. Both used eight llvmpipe workers at 960 × 760 with four settling frames, eight blocks per material and 12 or 40 timed frames per block respectively.

The solid upper storey and five opaque walls now participate in building occlusion. The two front walls stop short of the entrance. The thin wall boxes use only their central half in depth. The building test checks the opaque finish, keeps a 4.5 m central passage clear and tests all corners against the actual mesh faces. The shopping test also passed.

Linux Compatibility on pinned Godot NG with llvmpipe, eight workers and 960 × 760. The same paused scene switched only the six arcade occluders. Each block settled for four frames. First pass BAAB ABBA with six timed frames per block. B enables the occluders. Cameras use 55 degrees and a 52 m far plane. The first side view was obstructed by a neighbouring building.

| First pass | Draws off → on | Mean ms off → on |
|---|---:|---:|
| Front | 693 → 437 | 30.28 → 30.47 |
| Oblique | 741 → 559 | 41.43 → 40.20 |
| Street | 727 → 661 | 33.33 → 34.44 |
| Night approach | 375 → 198 | 33.04 → 32.07 |
| Night display | 384 → 178 | 39.42 → 38.50 |
| Entrance | 404 → 197 | 27.66 → 27.25 |
| Looking out | 2806 → 2641 | 51.24 → 50.48 |
| Interior wall | 2911 → 73 | 44.36 → 35.74 |
| Side | 148 → 148 | 33.14 → 32.65 |
| Rear | 795 → 248 | 30.07 → 29.28 |

Second pass ABBA BAAB with twelve timed frames per block. The side and rear cameras moved closer to the walls. [View samples](../verification/glasgarden-occlusion.jpg) show the first five cameras on the left and the remaining five on the right, with the closer side and rear views.

| Second pass | Draws off → on | Mean ms off → on |
|---|---:|---:|
| Oblique | 741 → 559 | 46.50 → 40.24 |
| Street | 719 → 657 | 44.44 → 40.83 |
| Interior wall | 2911 → 73 | 45.52 → 29.04 |
| Side | 400 → 247 | 64.47 → 61.96 |
| Rear | 1492 → 161 | 38.06 → 28.73 |

All 15 paired final frames matched exactly in RGB. The interior wall view improved in all eight paired blocks across both launches. The oblique view improved in seven. Street timing changed direction on the repeat. These are local gains in paused views with building occlusion enabled. Driving and Windows performance remain unmeasured here.

## Westbound drive

The six panels improved measured throughput from 13.55 to 15.80 FPS (+16.6%) on this route. Mean frame time fell from 73.78 to 63.28 ms. These are aggregate results from two runs per condition using Linux llvmpipe with eight workers, Godot NG 26443087b Compatibility at 960 × 600 under Xvfb. Every frame still exceeded the 30 FPS budget. Hardware rendering and Windows remain untested.

Run `tools/station_frame_times.gd` with these options after the argument separator. Add `--no-arcade-panels` for A only. Keep other building occluders enabled.

```
--vehicle=45 --arcade-approach --view-130 --no-adaptive-graphics --daylight --no-radio --fixed-traffic-paint --drive --frames=150 --warm-equipment --engine-times --draw-scheduler --update-scheduler --min-drive-progress=15
```

A preliminary start 36 m east of the entrance failed the distance check at 11.862 m. Each measured run used fresh user directories with the same Mesa cache copied from that preliminary drive. Starting 18 m east gave 26.369 m of travel in the westbound lane. All 600 frames retained focus. Each run matched player path 1334642985, traffic trajectory 2178687816 and camera checksum 566347733 over 150 poses. The four [final frames](../verification/arcade-drive.png) matched exactly in RGB. [Per-frame samples](../test-reviews/arcade-drive.csv) include world coordinates, draw counts and running times.

| Run | Mean ms | Median ms | p95 ms | FPS | Mean draws | Mean primitives |
|---|---:|---:|---:|---:|---:|---:|
| A1 | 72.98 | 69.33 | 78.13 | 13.70 | 5027 | 777781 |
| B1 | 62.91 | 59.06 | 68.99 | 15.90 | 4148 | 606102 |
| B2 | 63.65 | 59.74 | 70.67 | 15.71 | 4148 | 606101 |
| A2 | 74.58 | 69.59 | 79.27 | 13.41 | 5027 | 777781 |

Frame 24 exceeded 200 ms only in A. Frame 28 at X −274.715 exceeded 200 ms in every run. In B it took 240.15 and 242.98 ms with 224.31 and 227.25 ms of draw running time. The cause needs a draw trace.

## Road–rail first appearance

A disposable instrumented build of the pinned engine timed GLES3 opaque bindings for the road–rail chassis in frames 28 and 29. The frame batch (3,096 indices) took 187.88 ms, followed by brushed steel (4,356 indices) at 100.19 ms. Both used specialization 26477183. Sampling the live surfaces offscreen beyond the local lights moved both events into equipment preparation. The initial tint-only selection also matched the bumper. The final version requires the detail normal. The splash test verified exactly one live mesh and finish per target, no remaining warmup viewports and an unchanged 1280 × 720 menu against the earlier west capture. The road–rail deployment, inspection, restore and reset test passed.

[Frame data](../test-reviews/arcade-rail.csv) use the westbound drive above with all six panels active in both conditions. A used the previous equipment script from b4654139 and B the corrected version. All four runs used the pinned production engine, fresh directories and the same cache seed. Matching traffic, camera and player checksums and all 600 focused frames. Both controls matched each other in RGB, as did both candidates. Three pixels on distant lettering differed across conditions in the [enlarged crop in run order](../verification/arcade-rail-detail.png).

| Run | Warmup ms | Frame 28 ms | Frame 29 ms | Worst ms | Mean ms |
|---|---:|---:|---:|---:|---:|
| A1 | 3637.25 | 291.32 | 200.82 | 291.32 | 79.99 |
| B1 | 3383.31 | 68.98 | 65.09 | 160.35 | 68.78 |
| B2 | 3281.21 | 59.92 | 53.76 | 147.81 | 65.39 |
| A2 | 2919.78 | 259.23 | 162.85 | 259.23 | 71.36 |

Frame 28 draw-thread writes fell from 1,916,928 and 1,880,064 bytes to zero. Equipment preparation averaged 54 ms longer with substantial variation between controls. This shifts work to startup. The reliable gain is avoiding the first-appearance hitch. Every frame still exceeded 33.33 ms on Linux software rendering.

## Bakery and sweeper first appearance

The earlier arcade trace identified the unshaded bakery backing on frame 7 and the tapered sweeper hopper on frame 114. Their opaque bindings took 74.55 and 87.04 ms in the instrumented build. A generic box already sampled the sweeper shader but missed the live surface. The revised offscreen pass uses the actual hopper and a bakery recess with the shared backing material. The next trace located both expensive bindings before the drive. Neither exceeded 12 ms on the two target frames.

[Frame data](../test-reviews/arcade-hopper.csv) follow the same westbound protocol. Both variants include the road–rail samples. A loads the equipment script from 4de349ea and B uses the new samples. Local sweeper shape edits were present in both and remain separate. The pinned engine ran all four drives with matching player, camera and traffic checksums, 600 focused frames and identical final RGB images.

| Run | Equipment preparation ms | Frame 7 ms | Frame 114 ms | Worst ms | Mean ms |
|---|---:|---:|---:|---:|---:|
| A1 | 4013.99 | 169.03 | 178.06 | 178.06 | 78.84 |
| B1 | 3411.20 | 81.67 | 71.05 | 114.56 | 71.01 |
| B2 | 3587.87 | 83.52 | 66.40 | 128.41 | 76.24 |
| A2 | 3328.60 | 156.03 | 158.13 | 158.13 | 71.44 |

The worst frame moved from 114 to 4. The earlier draw trace associates frame 4 with the Supercar indicator. Frame 7 draw-thread writes fell from 1,527,808 bytes to zero in both comparisons. Frame 114 already had zero writes, but draw running time fell from 139–154 to 47–50 ms. Mean frame time and preparation time changed direction with test order. The evidence supports lower first-appearance stalls on Linux software rendering. No steady-state speedup or startup saving is established.

The graphical splash test matched both live meshes and materials once each, left zero warmup viewports and reproduced the previous 1280 × 720 menu in RGB. The sweeper test passed traffic yielding, wheels, leaf clearance, checkpoint and single reward checks.

## Amber flash and distant surfaces

The first amber flash used the Y guide with a one-sided emissive finish. Making the overlay two-sided like the white guide moved a 31 ms first draw to the police car at frame 114. Sampling a generic box with the correct amber material still left a 32 ms draw on frame 4. Both trials were discarded.

The revised street warmup uses the parked Supercar guide and the indicator material without touching the actual lamp. It also draws the library's upper glazing and granite lintel. The yard samples the trailer corner film under its local light. The diagnostic engine recorded no opaque binds above its 12 ms reporting threshold during the revised 150-frame route. This is a per-draw threshold, not a frame time.

[Production samples](../test-reviews/arcade-flash.csv) follow the same westbound Linux Compatibility protocol. A uses the equipment warmup from 79187cc7 and B the revised samples. All runs matched the traffic, player and 150-pose camera checksums. The final RGB images matched exactly. The same unpublished sweeper shape edits were present throughout.

| Run | Warmup ms | Flash 4 ms | Library 91 ms | Police 114 ms | Trailer 133 ms | Worst ms | Mean ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| A1 | 3617.00 | 103.68 | 107.58 | 78.75 | 100.92 | 107.58 | 70.03 |
| B1 | 3522.50 | 69.95 | 69.51 | 72.61 | 67.01 | 91.23 | 68.98 |
| B2 | 3685.92 | 67.70 | 72.17 | 66.49 | 70.23 | 77.92 | 64.60 |
| A2 | 3320.93 | 104.20 | 94.12 | 59.20 | 100.78 | 106.77 | 66.07 |

Preparation averaged 135 ms longer. Both runs reduced the first flash, library and trailer frame times. Police frame timing varied. The main benefit is fewer first-use stalls. All measured frames still exceeded 33.33 ms under llvmpipe.

The equipment test verified the four live meshes, finishes and light placement once each, with zero remaining warmup viewports. The 1280 × 720 menu matched the previous hopper run in RGB. The Supercar gallery driving and indicator test passed.

## Framed sidelights

[Before and after](../verification/glasgarden-sidelights.jpg). The rows show the night approach, daytime threshold and view from inside. The [ASSA ABLOY slim framed system](https://www.assaabloyentrance.com/global/en/solutions/products/automatic-doors/sliding-doors/sliding-door-systems/slim-doors/assa-abloy-sl500-se) informed the continuous metal surround. [ADS window film](https://www.adswindowfilms.co.uk/window-films/manifestation-film/) illustrates paired rows of markings. The passage remains open. The separate shopping centre has automatic doors.

The old opaque blocks ended 165 mm above ground. Each new pane overlaps a sill, two jambs and the header. Deeper jambs meet the brick frontage and the header reaches the upper floor. The two translucent panes and markings are visible inside and outside. The existing collision barriers remain in place. The portal uses three meshes. The 27 timber slats and 17 floor joints use two more.

Provisional **55/100**. Shape 60, detail 65 for the joined frames and markings, colour 65, material 60 for the transparent sidelights and metal finish, likeness 55 because side elevations and display glass are still simplified, integration 65. The dim markings against bright paving need another contrast review.

Separate launches on pinned Godot NG 26443087b with Linux llvmpipe at 960 × 760, seed 74 and 52 m far plane. Compare 73955391 with this revision using six warm frames and twelve measured frames per camera. Some captures overlapped other local work. These are inspection samples with variable city draws, insufficient for an FPS claim.

| Camera | Draw calls | Mean ms |
| --- | ---: | ---: |
| Street | 929 → 835 | 63.41 → 57.09 |
| Rear | 1384 → 1294 | 66.91 → 70.24 |
| Night street | 483 → 437 | 63.18 → 67.34 |
| Night entrance | 312 → 254 | 60.56 → 57.96 |
| Day entrance | 658 → 553 | 57.88 → 59.16 |
| Inside looking out | 6453 → 6477 | 165.91 → 124.00 |

The shopping centre and building occlusion scenarios passed. The portal checks cover pane bounds, transparency, trim clearance, floor continuity and batched element counts.

## Side windows

[Before and after](../verification/glasgarden-alley.jpg). The two daylight alley views look from the street towards the rear, the night views in the opposite direction. The final rows show the street and rear. The [Marcusplatsen 1B photograph in Sickla](https://www.al.se/omraden/stockholm/sickla/marcusplatsen-1b-423-kvm/) informed the rhythm of divided industrial glazing and brick piers. The fictional arcade uses three upper bays above three smaller high windows on each side. The high sills clear the shop shelves. The last frame ends at local Z 4.475 m, clear of the pipe at 5 m.

Provisional **60/100**. Likeness rises from 55 to 60 because both former blank ends now repeat the local industrial window spacing and dark divisions. Shape 60, detail 65, colour 65, material 60 and integration 65 remain unchanged. The glazing still simulates reflections, the frames have no individual cast shadows and the shop interior remains simplified.

All 26 bays share two meshes. The added 288 triangles stay out of shadow passes along with the previous 336. The opaque shell casts the shadow. The shopping and building occlusion scenarios passed, including outward normals, display artwork placement, both side elevations and all six arcade occluders.

Compare b50afb20 and the new windows in one paused city on pinned Godot NG 26443087b Linux Compatibility, eight llvmpipe workers, seed 74, 960 × 760, far plane 52 m. Toggle in BAAB ABBA order with eight settling and eight measured frames per block. A is the original. The first inspection cameras entered neighbouring buildings. The final alley cameras use local X ±13.45 m and height 3.8 m. Mean frame time rose in the alleys despite fewer draw calls. No overall FPS or Windows conclusion follows.

| View | Draws old → new | Mean ms old → new |
| --- | ---: | ---: |
| East day | 801 → 797 | 78.20 → 80.06 |
| West day | 1071 → 1067 | 74.12 → 79.67 |
| East night | 1028 → 1026 | 75.00 → 77.89 |
| West night | 1133 → 1129 | 71.91 → 73.56 |
| Street | 839 → 837 | 62.18 → 59.13 |
| Rear | 1329 → 1327 | 71.84 → 71.36 |
