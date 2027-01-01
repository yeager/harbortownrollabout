# Rymdhamnen whole-site audit, current main 2638ddee

This bounded audit scores the single imported space-exhibit hangar and its code-built forecourt in the playable city. Independent architectural context comes from the [Smithsonian's Steven F. Udvar-Hazy Center fact sheet](https://www.si.edu/newsdesk/factsheets/national-air-and-space-museum-s-steven-f-udvar-hazy-center), describing large aviation/space hangars, artifacts and elevated skywalks, and [PGAL's Space Center Houston Independence Plaza project](https://www.pgal.com/portfolio/space-center-houston-independence-plaza/), describing public stairs, viewing levels and an exhibit plaza. Neither is asserted to be this fictional hangar's exact original. No external images were copied.

## Game-view evidence

The sheet contains game-only front, rear and long-side near/far views plus entrance and interior views, paired by day and night. Captures used current main, pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The museum is scaled to 0.8 at `(-531, 0, -68)` and faces its paved forecourt.

![Space museum front, rear, side, entrance and interior in paired day and night city views](../verification/space-museum-whole-building-20261227.jpg)

The front identifies the exhibit with a large open portal, flanking glazed bays and Rymdhamnen marquee. The orbiter nose, tall steel trusses, gallery stair and railings are visible from the entrance; night lighting makes the exhibit legible. The forecourt and threshold drain lead into a walkable perimeter. From the rear and long side, however, the same large hangar becomes an almost uninterrupted pale wall with only a narrow clerestory band on the side. The exterior gives little indication of the interior display or the public route. The references' layered visitor circulation is present inside in simplified form; the all-around architectural treatment is much weaker.

The delivered [`rymdhamnen.glb`](../../environment/rymdhamnen.glb) contains 907 meshes, 925 primitives, 23 materials and one embedded image for the orbiter ceramic-tile pattern. It has no normal maps or metallic-roughness image maps. [`space_museum.gd`](../../environment/space_museum.gd) adds the forecourt, threshold drain, roof drainage, entrance lighting and physical gallery/rail boundaries. **The imported mesh count is not a measured city draw count or an FPS result.** Before adding exterior detail or changing mesh grouping, use a paused, same-process current-city hide/restore draw-owner test at fixed front and interior day/night cameras; record both baseline/hidden/restored submitted draws, camera/frustum, visible geometry and image checksums. Then require exact-view parity and guarded A/B frame timing for any candidate. Prior clinic facade/grouping trials failed image or timing gates, so this review makes no batching recommendation.

## Provisional six-axis site score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 60 | Clear large hangar mass and portal, but a very plain rear and long side. |
| Modeled detail (D) | 50 | Trusses, orbiter, stair, rail, glass and drain enrich entrance/interior; exterior rear and side have little articulation. |
| Color (C) | 55 | Pale industrial shell and blue sign are coherent, but the exterior palette is monotonous. |
| Material response (M) | 30 | Almost blank exterior panels remain flat in both periods; only one embedded orbiter-tile image and no normal/metal-rough maps in the GLB. |
| Likeness to cited exhibit class (L) | 50 | Hangar-scale exhibit and gallery circulation fit the class; complete visitor-facing shell is much simpler than the references. |
| In-game integration (I) | 70 | Forecourt, open entry, perimeter, threshold and gallery are walkable; exterior wayfinding beyond the marquee is limited. |

**Provisional overall: 30/100** (lowest axis). The gap to the user's 99 target remains 69. This is a conservative visual judgment, not measured similarity to a real space museum.

## Pinned verification and limits

`tests/space_museum.gd` passed on pinned Godot NG: entrance and forecourt route, orbiter tire contact, clear walking perimeter, blocking rails and walls, flush threshold drain, transparent entrance glazing and gallery surfaces. The paired captures establish sampled day/night appearance, not wet/snow material quality, moving performance or Windows rendering. No active source was changed.

## Roof draw audit

The [later cladding review](mill-and-hangar.md#space-museum) supersedes the earlier finish rating above. Current scores are S60, D50, C60, M45, L50 and I70. The overall estimate remains 45/100. Grouping the plates earns no visual points.

On main c7a458d5, one paused city used a 960 × 760 camera at 65° vertical field of view with 108 m far clip. Front offset (0,5,50) aimed at (0,7,18) and interior offset (12,2,17) aimed at (-3,9,-3), relative to the museum in world axes. Day and cycling light used modes 0 and 2. Each cell gives submitted draws, reported primitives and the first twelve hex digits of the PNG SHA-256. These include the scene and shadow passes. Each suppression hid only the named set, after six initial frames and four settling frames per state.

| View | Original | Hide 396 truss parts | Hide 76 gable seams | Restored |
| --- | --- | --- | --- | --- |
| Front day | 1643 / 286634 / 1150e2bf9c3e | 1115 / 261822 / 6d13835bccc1 | 1528 / 281788 / 2c76000b46b0 | 1643 / 286634 / 1150e2bf9c3e |
| Interior day | 1489 / 209050 / 2ae1bbf88753 | 831 / 174998 / dff4d125800b | 1393 / 204454 / 2ae1bbf88753 | 1489 / 209050 / 2ae1bbf88753 |
| Front cycle | 1306 / 246004 / 92c7e8ad4688 | 833 / 223612 / 94f4f4eb79b0 | 1209 / 241986 / dbf9b6ec4229 | 1306 / 246004 / 92c7e8ad4688 |
| Interior cycle | 950 / 143276 / bed653a71d42 | 585 / 123618 / 1307a185719c | 911 / 141566 / bed653a71d42 | 950 / 143276 / bed653a71d42 |

Suppressing the roof structure changes every image. Interior seam suppression leaves the images unchanged but the exterior loses detail. The revised museum preserves those parts. Nine MultiMeshes each hold the original 28 identical steel gussets on one span. The render test restores individual nodes temporarily for comparison. The museum scenario checks source arrays, materials, transforms, entrance, landing gear and walkable routes. Transform readback requires a graphical renderer because the headless dummy returns identity.

[Graphical comparison test](../../tests/space_museum_render.gd) on pinned Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers and warm shaders. Use a fresh absolute XDG data directory for the PNG files and separate config and cache directories. The close camera at (1,13,2.2) aims at (0,14.64,0). Alternating grouped and original nodes in BAAB ABBA order with four settling and twenty timed frames per block gave 80 measured frames per variant per view. Each row had identical image bytes in all eight captures.

| View | Original draws | Group draws | Original ms/frame | Group ms/frame | PNG SHA-256 prefix |
| --- | ---: | ---: | ---: | ---: | --- |
| Front day | 1643 | 1319 | 28.207 | 27.917 | 1150e2bf9c3e |
| Interior day | 1489 | 1102 | 38.117 | 37.912 | 2ae1bbf88753 |
| Front cycle | 1298 | 1020 | 28.685 | 28.092 | 4d2c7dc65775 |
| Interior cycle | 947 | 747 | 36.574 | 36.570 | 26fbe2e982b3 |
| Plate close-up | 286 | 182 | 24.898 | 25.304 | 01c73db76602 |

The entrance improved in both orders. The shorter nine-frame ABBA BAAB run had mixed interior results, including 40.74 to 42.25 ms in daylight. The overhead close-up was slower in both orders. The evidence supports lower draw counts and a local entrance improvement. It does not establish citywide, hardware GPU or Windows speedups.

## Gable finish

The [Breslau hangar photograph](https://www.controller.com/listing/for-sale/246708797/hangar-custom-hangars) shows pale folded cladding and a blue horizontal band. Both triangles now use the wall finish in place of 76 raised strips at runtime. The entrance has blue panels with metal edges and a narrow accent aligned with the sign palette. The GLB retains the original geometry. The shader loses real seam relief at grazing angles.

[Matched crops, original left and revised right](../verification/museum-gables-20261228.jpg) show the entrance, fascia, rear and gallery by day then cycling light. The rear still has a visible change in brightness at the base of the triangle. Provisional color rises from 60 to 65 and material from 45 to 50. Shape 60, detail 50, likeness 50 and integration 70 remain unchanged. The lowest axis gives **50/100**.

Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers, paused city, 960 × 760 captured pixels. The launch request was 900 × 720. Restored original strips and materials alternated with the installed finish in revised/original/original/revised then reverse-version order. Each block settled four frames and timed twelve. All four captures per state and view matched pixel for pixel.

| View | Original draws | Revised draws | Original ms/frame | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: |
| Entrance day | 1319 | 1204 | 41.97 | 37.59 |
| Fascia day | 980 | 888 | 38.90 | 39.38 |
| Rear day | 1932 | 1780 | 42.61 | 41.55 |
| Gallery day | 1102 | 1006 | 48.59 | 47.89 |
| Entrance cycle | 1018 | 922 | 35.68 | 36.34 |
| Fascia cycle | 616 | 539 | 37.25 | 34.89 |
| Rear cycle | 1187 | 1111 | 34.45 | 33.96 |
| Gallery cycle | 747 | 710 | 46.71 | 45.11 |

Draws fell in every view. Timing regressed at the daytime fascia and cycle-mode entrance. This measures a local Linux software render only. The museum route and surface test passed.

## Clerestory framing

[Day, close-up, interior and night comparisons, original left](../verification/space-museum-clerestory.jpg). The white inserts between the high windows interrupted the folded metal courses. All 16 piers now share the wall finish and its world-space fold spacing. The reference for the alignment is the adjoining original hangar wall from `tools/build_space_museum.py`. This repairs a local discontinuity. The rear elevation and visitor circulation still limit the building to 50/100.

The 56 mullions and 28 channels share four MultiMeshes, grouped by part and wall. All 42 translucent panes remain independently sortable. The source GLB has identical positions, normals and indices within each frame type. UV coordinates differ by up to 5.96e-8. Godot NG imports identical UVs but the greatest observed normal vector difference was 0.000108 and the greatest tangent component difference was 0.000072. The test allows 0.00012 only on those frame channels. Truss checks retain exact array equality.

Paused city on Linux Godot NG 26443087b Compatibility at 960 × 760 with eight llvmpipe workers. ABBA BAAB with four settling and twelve measured frames per block. The controls restore the original individual frame nodes and plain pier material.

| View | Draw calls | Mean ms/frame | Median block ms/frame |
| --- | --- | --- | --- |
| Long side | 2048 → 1948 | 41.92 → 42.59 | 42.05 → 42.85 |
| Pier | 1811 → 1717 | 42.55 → 45.16 | 41.54 → 44.88 |
| Interior | 144 → 115 | 23.02 → 22.96 | 22.99 → 22.90 |
| Night | 661 → 589 | 28.25 → 26.70 | 27.01 → 26.63 |

Draw calls fell in every view. Both daylight exterior views took longer. No general FPS gain is established.

## Solid wall occlusion

Dividing the four framing batches into 28 bay groups added 1,316 to 3,384 submitted primitives in all four clerestory views. That trial was discarded. Instead, the existing building occlusion setting now covers the four solid side courses and rear wall of the museum. Each box is inset 0.18 local units on every face. The window band, entrance and gables stay open. The building test checks the five opaque meshes and their box corners against the triangle planes.

[Seven matched views](../verification/space-museum-walls.jpg) with only the five new occluders toggled off on the left and on at right. Same paused Linux Compatibility configuration and ABBA BAAB protocol as the clerestory test, in a fresh launch. All seven final RGB pairs were identical before JPEG encoding. A separate run of `tests/space_museum_render.gd -- --check-hangar-walls` on desktop Compatibility with occlusion enabled matched every image byte off, on and off again.

| View | Draw calls | Primitives | Mean ms/frame | Median block ms/frame |
| --- | --- | --- | --- | --- |
| Long side | 1948 → 725 | 406028 → 331188 | 34.32 → 31.47 | 34.36 → 31.84 |
| Pier | 1717 → 768 | 257480 → 168658 | 40.15 → 38.38 | 40.26 → 38.37 |
| Interior | 115 → 115 | 47380 → 47380 | 22.59 → 22.45 | 22.56 → 22.46 |
| Night oblique | 589 → 203 | 121904 → 50270 | 26.67 → 22.52 | 26.39 → 23.04 |
| Rear | 1544 → 692 | 294778 → 89812 | 32.93 → 25.58 | 32.11 → 25.96 |
| Entrance | 1213 → 1212 | 273784 → 273700 | 38.81 → 37.66 | 38.57 → 37.50 |
| Night street | 1701 → 220 | 405650 → 246376 | 38.42 → 31.99 | 38.40 → 32.41 |

The strongest gains occur behind solid walls. The interior and entrance show little or no culling change, so their small timing differences are inconclusive. These fixed Linux software views do not establish moving gameplay, hardware GPU or Windows results.

## West avenue approach

[Six samples from the moving camera](../verification/space-museum-drive.jpg). The path crosses the west avenue and paved forecourt at Z −45.4, from X −492 to −545, with a 58° field of view, 3.6 m camera height and 220 m far plane. It looks toward the exhibit through the glass and portal. A first exploratory path beyond the road boundary was excluded.

The first five boxes cover the side and rear courses. Eight additional boxes now fit inside the four solid panels on either side of the entrance. The doorway, 24 clear entrance panes and 42 high windows remain uncovered. The same desktop Compatibility setting controls all thirteen. The shell check tests every corner against the imported geometry.

Run `tests/space_museum_render.gd` with `-- --hangar-drive-by` to toggle all thirteen, or add `--entrance-only` to hold the original five active. The test compares image bytes at all 54 camera positions before timing ABBA BAAB, six settling frames per pass and 54 measured frames. Linux Godot NG 26443087b Compatibility, 960 × 760, eight llvmpipe workers. Each row is an independent launch with other occluders unchanged.

| Coverage varied | Mean draws per pass | Mean ms/frame |
| --- | --- | --- |
| Side and rear only, before adding entrance coverage | 95282 → 60181 | 41.32 → 37.20 |
| Eight entrance panels only | 59648 → 58327 | 36.99 → 36.76 |
| All thirteen together | 95282 → 59100 | 40.30 → 35.96 |

All 54 frame pairs matched in each launch. All four enabled passes in the combined trial beat all four controls. Mean frame time fell by 10.8% with 38.0% fewer draws. Entrance panels alone saved 2.2% of draws and their timing change was inconclusive. The seven stationary checks also matched with all thirteen sections off, on and restored. Only the camera moves, so these results exclude traffic simulation, vehicle physics and live input. Native GPU and Windows performance remain unverified.

## Fire engine driving test

[Chase camera at the end of the drive](../verification/space-museum-fire-engine.png). This route advances the main game update at 1/60 s per frame. The fire engine starts at X −470 and Z −50.35, heading west with fixed throttle and the benchmark's steering inputs. The benchmark snaps the chase camera to the car after each update. The approach ends before the junction.

Four fresh launches used separate XDG data, configuration and cache directories, the same initial shader cache, eight llvmpipe workers on logical CPUs 0–7 and 16–23, Linux X11 under Xvfb, Godot NG 26443087b Compatibility at 1280 × 800. Each measured 150 frames following 38 warmup frames and a baseline frame. Each CSV records wall time independently of the simulated clock.

```sh
godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility --fixed-fps 60 \
  --resolution 1280x800 --windowed --script res://tools/station_frame_times.gd -- \
  --deck-window --museum-approach --drive --daylight --frames=150 --vehicle=2 \
  --no-adaptive-graphics --building-occluders --min-drive-progress=20 \
  --csv="$XDG_DATA_HOME/run.csv" --image="$XDG_DATA_HOME/view.png"
```

Append `--no-hangar-walls` for controls A1 and A2. B1 and B2 leave the thirteen museum walls enabled. Other building occlusion remains enabled in every launch.

| Run | Mean ms | Median ms | p95 ms | Mean draws | Mean primitives | Mean game update ms |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | 129.04 | 127.31 | 136.00 | 4657 | 2182237 | 5.03 |
| B1 | 136.47 | 134.43 | 153.32 | 4072 | 2093402 | 5.96 |
| B2 | 138.14 | 135.41 | 157.75 | 4072 | 2093402 | 5.97 |
| A2 | 132.32 | 130.31 | 140.39 | 4657 | 2182237 | 5.15 |

Every frame retained focus. Recorded path and settings matched across launches, as did the final RGB captures. The player travelled 20.401 m with path checksum 3349216269. All 16 traffic vehicles moved with trajectory checksum 2178687816. Negative graphical probes rejected missing drive mode, an unscoped control, a conflicting bakery route and the eastward warmup.

The four-launch comparison found 12.6% fewer draws and 4.1% fewer primitives, yet both enabled runs were slower. Mean frame time increased from 130.68 to 137.31 ms (5.1%). Update time also rose in the middle two launches. Independent launch timing cannot isolate the cause. The earlier paused camera benefit does not establish an active driving gain. Keep the discrepancy open for profiling with interleaved controls. These Linux software results do not predict Windows or hardware GPU performance.

## Interleaved traffic replay

Two additional 150-frame launches used the same settings, seed and drive as the fire engine test. A temporary copy of `tools/station_frame_times.gd` kept the thirteen museum walls in scope and reversed their initial visibility before preparing frames 16, 31, 46 and every subsequent 15 frames. The first launch started uncovered, the second covered. Player path, traffic checksums, focus, graphics settings and final RGB images matched the independent runs.

An enable request took nine frames to match the covered control's draw count. Disabling took one. We therefore compared only frames 10–15 of each block, including the first. Every retained sample matched the corresponding independent control at the same route position in both draw calls and primitives. The cutoff follows measured visibility, independent of timing. Each column gives mean wall time in ms/frame.

| Frames | Uncovered | Covered |
| --- | --- | --- |
| 10–15 | 120.88 | 116.44 |
| 25–30 | 125.97 | 119.80 |
| 40–45 | 128.85 | 116.81 |
| 55–60 | 156.29 | 125.41 |
| 70–75 | 130.56 | 123.32 |
| 85–90 | 128.72 | 126.41 |
| 100–105 | 125.46 | 115.64 |
| 115–120 | 122.24 | 114.64 |
| 130–135 | 123.54 | 111.81 |
| 145–150 | 121.34 | 110.81 |

All ten matched blocks favored coverage. Across 60 frames per state, mean frame time fell from 128.39 to 118.11 ms and median from 125.78 to 116.86 ms. Average draw calls fell from 4652 to 4058. Mean update time was 5.02 versus 5.00 ms. These settled samples show an 8.0% local benefit. They exclude transition frames and do not resolve the cause of the earlier independent-launch slowdown. Neither result predicts hardware GPU or Windows performance.

The graphical regression checks now settle for sixteen frames and require fewer rear-view draws with coverage enabled before accepting identical captures. The original six-frame settling interval could include transition frames.

The longer wait passed seven stationary views and all 54 moving image pairs. Rear draw counts were 1544, 692 and 1544 with coverage off, on and restored.

## Downpipe shoes

[Earlier outlets left and new outlets right](../verification/museum-outlets.jpg). A [rectangular aluminium shoe with top collar](https://www.drainagecentral.co.uk/101mm-x-76mm-Rectangular-Aluminium-Downpipe-Shoe-Swaged-Collar) informed the bend and sleeve. Dimensions follow the existing museum pipe. The original black panel was solid. The new mouth and angled throat are hollow, with a folded collar over the base of each pipe. The upstream pipe remains a solid visual model.

Bob 1.3.1 produced identical files on two runs of `bob eval --strict tools/hangar_shoe.pipe --out environment/hangar_shoe.glb`. The shared fitting has 82 triangles. The four collectors each share one mesh with their own four straps. The four corners remain independently cullable. The outlet score of **60/100** reflects a simple metallic finish with sharp edges and no environmental staining. The long rear wall and gallery circulation still leave the museum at **50/100**.

The museum route test verified pipe overlap, orientation, a clear segment inside every opening, and supported walking beside each corner. Seven graphical views matched exactly with occlusion disabled, enabled and restored. The rear view submitted 1524, 682 and 1524 draws.

The local drainage comparison used the original assembly from 0c71014e and the revised assembly in a paused city on pinned Linux NG 26443087b, Compatibility llvmpipe, 960 × 760. Four settling and twelve measured frames per block, ABBA BAAB and a separate launch reversing both view and version order. Times in ms/frame.

| View | Draws | Mean first | Mean reversed |
|---|---:|---:|---:|
| Outlet A | 631 → 624 | 25.71 → 25.16 | 24.25 → 24.24 |
| Outlet B | 177 → 171 | 24.40 → 24.48 | 24.25 → 24.25 |
| Wall | 807 → 798 | 31.49 → 31.65 | 30.91 → 31.47 |
| Collector | 910 → 899 | 39.54 → 42.05 | 38.82 → 39.29 |

Both launches reduced submissions but the wall and collector views took longer. Keep the modeled openings as a visual improvement. No frame-rate gain is claimed.

## Flat gable normals

[Original left and corrected right](../verification/museum-flat-gables.jpg). The loft in tools/build_space_museum.py produced a planar sheet with normals averaged across the roof edges. The cladding shader used those tilted directions to choose the fold axis as well as light the sheet. Both end meshes now use face normals. The museum test checks every triangle against the original imported positions and checks all three normals against its geometric plane.

The original 960 × 760 rear capture measured 110.26 mean greyscale above the join and 75.25 below it. The revised pair reads 75.37 and 75.25. Samples are eight rows starting at y 221 and 257, x 400 through 559 before JPEG encoding. The physical setback of the upper panel still leaves a narrow horizontal junction. Material response rises to 55. Detail and likeness remain at 50, holding the whole site at **50/100**.

Linux NG 26443087b Compatibility llvmpipe, paused city, 55 degree field of view, 95 m far plane. Swap both original and revised gable meshes on the same objects in ABBA BAAB order. Four settling frames and twelve timed frames per block. The entrance was slower and the differences are too small to establish a gameplay gain.

| View | Draws both | Original ms/frame | Revised ms/frame |
|---|---:|---:|---:|
| Rear | 545 | 23.30 | 23.13 |
| Join | 692 | 24.76 | 24.53 |
| Entrance | 1007 | 29.53 | 30.01 |
| Rear night | 119 | 19.80 | 19.20 |

The route test passed. All seven occlusion views matched with the thirteen walls off, on and restored. Rear draws were 1524, 682 and 1524.

## Folded roof occlusion

The two opaque sloped sheets now hide geometry behind them when building occlusion is enabled. Each box inherits its sheet transform and occupies the middle half of the 0.35-unit thickness, with 0.18 units of clearance around the perimeter. The existing museum wall switch still controls only the thirteen walls.

A paused Linux Compatibility trial used the pinned engine on llvmpipe at 960 × 760. With the walls active, alternate roof coverage off and on in ABBA BAAB order. Allow 16 frames to settle, then measure 12 frames per block. The last RGB pair matched exactly in all four views.

| Local camera | Draws off → on | Mean ms off → on |
| --- | ---: | ---: |
| Rear above (8,42,38) | 1200 → 746 | 48.44 → 47.92 |
| Side above (-34,32,1) | 1255 → 808 | 47.41 → 41.36 |
| Entrance above (3,47,-24) | 1152 → 746 | 44.11 → 41.99 |
| Entrance at night (0,3,-48) | 645 → 645 | 42.43 → 41.33 |

The control also fluctuated, so the small rear timing change is inconclusive. The clearest gain was above the side wall. Driving performance and Windows remain unverified for this change. The daylight captures show little surface definition on the bright roof. Keep that material issue open and the visual score unchanged.

Run `tests/building_occlusion.gd` to check all corners against the actual mesh planes and `tests/space_museum_render.gd -- --check-hangar-walls` to compare seven wall views and three elevated roof views with coverage off, on and off again.

## Standing seam roof

The two existing slopes now share a zinc finish. The 560 mm seam pitch falls within the range described in [VMZINC roofing guidance](https://www.vmzinc.com/en-gb/technical-support/general-technical-recommendations/roof-and-wall-build-ups). The long courses are a visual simplification with no transverse joints. World-space shading aligns the folds across the ridge and fades their normal and roughness variation as they approach pixel size. The underside retains the pale lining. Its captured mean absolute RGB differences were 0.26, 0.22 and 0.20 levels out of 255, with a peak of 34.

![Original left and zinc right, rear, side, ceiling and night approach](../verification/museum-zinc.jpg)

Paused Linux llvmpipe Compatibility, pinned engine at 960 × 760, field of view 55°, far plane 95. Alternate imported and revised materials in ABBA BAAB order. Each block settled for five frames before timing twelve. The three exterior views aim at local (0,12,0) and the ceiling view at (0,21,0).

| Camera | Draws in both | Mean ms original → revised |
| --- | ---: | ---: |
| (8,42,38) | 746 | 39.78 → 36.20 |
| (-34,32,1) | 808 | 32.65 → 30.04 |
| (0,7,-14) | 274 | 24.63 → 23.47 |
| (-36,38,-42) at night | 493 | 28.90 → 27.49 |

The brighter slope now retains visible folds. The night ridge remains conspicuous. These samples cover stationary software rendering only. The sparse rear elevation and limited resemblance to the architectural references still constrain the whole building to 50/100.

## Orbiter mural

The original [flight emblem](../../environment/orbiter_mural.svg) uses the delta wing and dark nose of the [museum's own orbiter](../../tools/build_space_museum.py). Its blue disc and orange sun identify the exhibit from across the quay. A single mipmapped texture colors the outside face of the rear wall, preserving the metal folds and opaque silhouette. The ceiling and adjoining gable remain unpainted.

![Plain left and painted right, rear, oblique, inside and night](../verification/museum-orbiter-mural.jpg)

Compared to the plain shader at 4c8562c8, the first mural variant cost 0.25–0.44 ms per frame in four stationary views. Moving the world normal calculation to the vertex stage and reusing world position for projection gave mixed results below. No general speedup is established. The interior RGB images matched exactly before JPEG compression.

| Camera | Draws in both | Mean ms plain → painted |
| --- | ---: | ---: |
| (0,7,70) | 606 | 21.95 → 21.65 |
| (-32,4,50) | 678 | 24.85 → 25.28 |
| (8,7,14) | 183 | 19.85 → 19.97 |
| (4,9,65) at night | 143 | 16.93 → 16.83 |

Paused Linux llvmpipe Compatibility on the pinned engine at 960 × 760. Aim at local (0,10,26), field of view 55°, far plane 95. Alternate materials in ABBA BAAB order with five settling frames and twelve timed frames per block. Windows and moving gameplay were outside this comparison.

Detail rises to 55 for the integrated exterior artwork. The side walls and visitor circulation remain simpler than the architectural references. S60 D55 C65 M55 L50 I70, overall **50/100**.

## Panel direction trials

Two vertex shader trials assumed each triangle could use a single direction for the corrugation. The first interpolated a projected coordinate. The second kept world coordinates and passed a flat axis. Both changed pixels around the bevels. On the second trial the near side view differed at 7,696 pixels, by up to 86 channel levels. Inspection of the imported rear panel found different vertex normals on individual triangles along its rounded edges. The flat gables do not establish that the other walls are flat. Reject both variants.

A third trial kept interpolated normals. It selected world Z and camera column 2 for side panels, world X and column 0 otherwise. All eight final image pairs matched exactly. The close side view was slower in both runs. Keep the current dot product and matrix multiplication.

Pinned Godot NG on Linux llvmpipe Compatibility at 960 × 760. The same 31 panels shared two materials in each variant. Paused city with 108 m far plane, ABBA BAAB by day and reversed at night. Four settling frames and ten measured frames per block. Mean milliseconds per frame follow. A slow night block affected the side mean, but the median block also increased from 31.30 to 32.47 ms.

| View | Day original → trial | Night original → trial |
|---|---:|---:|
| Front | 31.12 → 31.24 | 28.15 → 28.25 |
| Side | 27.75 → 28.47 | 31.12 → 35.82 |
| Rear | 29.79 → 29.71 | 24.28 → 22.94 |
| Interior | 42.34 → 42.11 | 37.98 → 37.66 |

## Vertical roof braces

The earlier suppression trial showed the trusses contribute to both interior and entrance views. The nine spans now share one MultiMesh per transverse position for the vertical webs. Each of the seven positions retains its original web length. Chords and diagonal webs remain independent. Grouping all 144 members changed 291 pixels in the day interior comparison. Grouping only the 117 vertical and diagonal webs still changed two. The vertical-only trial matched all five views.

Run `tests/space_museum.gd` graphically to read the 63 transforms and check each against the original GLB. The headless run checks geometry and materials without transform readback. The imported normal and tangent channels use the existing 0.00012 tolerance for packed frames. Positions, indices and UVs are compared exactly.

Run `tests/space_museum_render.gd -- --check-truss-members` with fresh XDG paths. The existing gusset comparison remains the default. Linux llvmpipe Compatibility at 960 × 760 with pinned Godot NG, the same five viewpoints and BAAB ABBA order as the plate test. Four settling frames per block. The pilot timed twelve frames per block and the longer test timed twenty.

| View | Original → grouped draws, longer run | Pilot ms/frame | Longer run ms/frame |
|---|---:|---:|---:|
| Front day | 1007 → 953 | 27.67 → 27.83 | 30.29 → 28.92 |
| Interior day | 951 → 864 | 37.62 → 37.57 | 37.90 → 38.01 |
| Front cycle | 880 → 840 | 27.07 → 26.54 | 27.05 → 27.09 |
| Interior cycle | 890 → 819 | 34.98 → 34.45 | 35.49 → 35.39 |
| Overhead | 185 → 154 | 21.66 → 21.94 | 22.43 → 22.69 |

All 40 longer-run frames saved at block boundaries matched the corresponding reference image. The reduction of 31–87 draw calls per view held in both trials. The overhead view slowed slightly in both. The results establish fewer submissions, not an overall FPS improvement. The unchanged appearance leaves the site rating unchanged.

## Exterior visitor route

[West approach, east wall and rear passage by day and night](../verification/museum-visitor-route.jpg). Six enamel markers guide visitors from the dead end beside the east wall, around the rear mural and along the west wall to the rink paving. Turn at the paved junction into the museum forecourt. The first proposed east arrow would have sent walkers along the connecting street.

[Queensland Museum wayfinding](https://minaletattersfield.com/post/1752/queensland-museum/) and the [Norton Simon Museum exterior project](https://www.nortonsimon.org/about/exterior-improvement-project) informed the repeating arrows, contrasting metal panels and continuous pedestrian approach. The [Queensland entrance reference](https://minaletattersfield.com/images/minale-tattersfield-queensland-00-20130716141558l.jpg) uses an architectural sign system. The game uses its own walking figure, amber door and arrow without text. No external artwork was copied.

Rebuild the chamfered blank with Bob 1.3.1 using `bob eval --strict --scene tools/hangar_marker.pipe --out environment/hangar_marker.glb`. The two plates on each wall share one surface. Their height above the path keeps the protruding edge above pedestrians. The museum test checks the arrow orientation against the route on all three walls, then checks walking clearance, support and grade at intervals of at most 40 cm.

Pinned Linux llvmpipe Compatibility at 960 × 760. ABBA BAAB toggled the path and sign meshes together in a paused city with four settling and ten measured frames per block. The eight views added two to four draws. Mean milliseconds follow.

| View | Day before → after | Night before → after |
|---|---:|---:|
| West | 25.26 → 25.31 | 26.87 → 26.86 |
| East | 28.16 → 27.39 | 22.61 → 21.66 |
| Rear | 23.34 → 24.52 | 21.21 → 22.10 |
| Interior | 38.85 → 39.68 | 35.82 → 35.35 |

Both interior captures matched exactly. The narrow rear view was slower in both runs. No general speedup is implied. The new visitor circulation raises functional likeness to 55 and integration to 75. The basic shell and lack of elevated viewing levels still limit the comparison to the cited exhibit sites. S60 D55 C65 M55 L55 I75, provisional **55/100**.

## Gallery staircase

The earlier review missed the existing overlook and 30 treads. Only the exhibit side had rails. The [Smithsonian skywalks](https://www.si.edu/newsdesk/factsheets/national-air-and-space-museum-s-steven-f-udvar-hazy-center) informed the two-level route. [PGAL's Independence Plaza](https://www.pgal.com/portfolio/space-center-houston-independence-plaza/) and its [stair photograph](https://www.pgal.com/wp-content/uploads/2025/10/NASA-2-22_ppt-1024x767.jpg) informed the blue steel supports and guarded landings. The yellow handrails and step markings are a game visibility choice.

The deck and its exhibit rail moved inward along one edge by 0.60 m to keep the original aisle clear. The ground route now stays below the 4.976 m deck. The stair backing and both columns block walking. The museum scenario checks every rise and both sides of each tread, 40 paired upper and lower samples and the original aisles. At 60 simulation steps per second the walker reached the far rail, descended to the floor, crossed under the gallery and stopped behind the staircase. The largest vertical step was 0.184 m.

The 76 orbiter barrier pieces now share two MultiMeshes. Two more hold the gallery steel and yellow paint with direct colour, normal and roughness maps. The hangar shell remains plain and the gallery needs more exhibit detail. S60 D65 C65 M60 L60 I75, provisional **60/100**.

[Before and after, left and right](../verification/museum-gallery.jpg). Linux llvmpipe Compatibility on Godot NG 26443087b, 960 × 760, eight threads, paused city. Each camera alternated old and revised geometry in ABBA BAAB order. Four settling frames preceded each eight-frame block. Medians below compare draws and milliseconds per frame. Both states used current collision code.

| View | Draws before → after | Frame time before → after |
|---|---:|---:|
| Stairs from aisle | 541 → 502 | 187.57 → 177.59 |
| Looking up | 441 → 410 | 186.16 → 175.45 |
| Landing | 630 → 598 | 139.90 → 167.84 |
| Orbiter from deck | 982 → 915 | 146.43 → 147.99 |
| Entrance | 1063 → 925 | 205.83 → 190.33 |
| Stairs at night | 254 → 230 | 74.65 → 76.94 |
| Rear rail at night | 85 → 89 | 82.81 → 80.05 |

Frame times varied by camera. These results do not establish a general frame rate improvement or Windows performance.

## Entrance fascia joints and visibility

The blue band above the main entrance used one row of full-height panels with painted vertical lines. The [Ruukki Liberta Original 102 drawing, page 2](https://www.ruukki.com/docs/default-source/system-products-pdfs/united-kingdom-ruukki/liberta-original-102-en-gb.pdf#page=2) shows folded returns around both axes. The fictional hangar now has three rows of twenty panels with a 24 mm reveal at site scale, between the illustrated 20 and 25 mm sizes. A filtered recess darkens each joint and changes its roughness. The normal turns inward at the lips and flattens at distance. These details use the existing surface and add no geometry. There is no physical parallax or hardware inside the joints.

[Original, revised and OpenCV difference](../verification/space-museum-fascia.jpg) shows four daylight benchmark views, a grazing angle, a distant approach and two night views. The cyan strip and silver cap remain continuous along the elevation except for panel breaks in the strip. The side view shows the highlight along the folded edge. The entrance, glazing and exhibit silhouettes remain visible. Detail rises from 65 to 68, material response from 60 to 63 and likeness from 60 to 62. The simple hangar silhouette still limits the whole building to 60/100.

### Local rendering check

A single box inside the opaque fascia uses the existing 0.18 model-unit inset on every face. The building test checks all eight corners against the imported bevels, checks the shader for transparency, and counts 160 occluders. The museum scenario checks the walkable entrance, drain, gallery route and glass.

Godot NG 26443087b on Linux, Ryzen 9 9950X3D integrated Radeon, native Wayland, 960 × 760, vsync off, fixed 60 Hz simulation, paused daylight, seed 74, UI hidden. Aim at the fascia center from each world offset with 55° field of view and 95 m far plane. Warm for 16 frames per block. Move right in 8 cm steps to 32 cm and return four times in 32 timed frames. Discard the first off/on pair. Take median block means from off/on/on/off/on/off/off/on and invert the order in a second process.

With the original material, toggling only the box in Compatibility gave identical return frames in each view across both orders (80 captures). Exterior and interior elevated median times fell by 1.9% and 5.9% in the first run and 4.4% and 4.8% in the reverse run. A separate game startup overlapped the last part of the reverse run. At the two lower angles the draw change was under one draw per frame. Timing there varied and gives no reliable evidence of improvement.

The full change includes the new material. Each column compares the original and revised versions within one process in milliseconds per frame. Compatibility used dfd5d230 and the reverse-order Forward+ run used a8d25fb1 after the vehicle mesh update. The two renderer columns have different baselines.

| Offset in metres | Compatibility | Forward+ |
| --- | ---: | ---: |
| Front (0, 0, 6) | 13.60 → 13.04 | 23.40 → 22.93 |
| Ground (0, −10, 12) | 12.66 → 12.11 | 17.84 → 16.83 |
| Oblique (4, −6, 9) | 11.31 → 11.55 | 18.79 → 17.43 |
| Inside (−5, 1, −7) | 12.36 → 12.13 | 24.30 → 23.64 |

For the combined change, after warmup the order was on/off/off/on/on/off/off/on in Compatibility and the inverse in Forward+. [Forward+ comparison](../verification/space-museum-fascia-forward.jpg). Elevated exterior and interior draws dropped from 724 to 592 and 412 to 185 respectively on Forward+. Those two views also showed lower frame times in both renderers. The oblique Compatibility view took 0.24 ms longer. The four additional angles are visual checks only. These local Linux results do not establish citywide or Windows performance.
