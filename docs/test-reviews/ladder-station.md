# Ladder truck at the open station bay

The [station approach](sedan-station-route.md#station-draw-cost) attributed 1,793 draws to the parked ladder truck. The open lattice above the cab, basket railings and separate lockers are visible in the [Stockholm delivery photograph](https://www.magirusgroup.com/de/en/serving-heroes/deliveries/detail/delivery/fifth-of-six-m32l-as-for-stockholm-04-2024/). Keep these details, the existing materials and the independent rescue assemblies.

## Grouping the ladder

Use the [focused replay setup](sedan-station-route.md#controlled-replay) with the current sports sedan and only steps 250 and 310. The private X11 server has no input method. Both trials use scripted input. In the first experiment, prepare the parked ladder truck with `tools/ladder_structure_candidate.gd` and alternate the 90 original nodes with the 11 matching groups through their visibility flags. This isolates the moving section from the [small fittings experiment](fire-truck-fittings-20261227.md). Each arrow shows original → grouped. See the [32 measured blocks](ladder-structure.csv).

| Order | End step | Mean wall ms | Median block ms | Mean GPU ms | Mean draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Forward | 250 | 21.820 → 20.862 | 21.792 → 20.955 | 14.632 → 14.654 | 10,187.9 → 10,088.1 |
| Forward | 310 | 22.044 → 20.376 | 21.903 → 20.720 | 13.449 → 13.374 | 9,162.8 → 9,037.1 |
| Forward | all | 21.932 → 20.619 | 21.903 → 20.720 | 14.041 → 14.014 | 9,675.3 → 9,562.6 |
| Reverse | 250 | 22.444 → 21.028 | 22.024 → 21.048 | 14.447 → 14.224 | 10,188.7 → 10,087.5 |
| Reverse | 310 | 16.907 → 18.444 | 16.796 → 19.698 | 11.960 → 11.912 | 9,164.4 → 9,035.4 |
| Reverse | all | 19.675 → 19.736 | 21.122 → 20.715 | 13.203 → 13.068 | 9,676.6 → 9,561.4 |
| Both | all | 20.804 → 20.177 | 21.305 → 20.715 | 13.622 → 13.541 | 9,676.0 → 9,562.0 |

Grouping saved about 114 draws per frame. It won 12 of 16 adjacent comparisons but mean wall time increased slightly in the reverse run. Both orders matched the same transforms. In each order four of six image pairs matched and two showed one or two background pixels changing. Those same frames differed across processes with the same representation.

Run `tests/pancake_rescue.gd` with `--instanced-ladder --audit-vertices --capture-dir=<absolute directory>`. Both rescue cycles passed. Comparing the grouped image against the original in each pose gave 5 and 7 changed pixels raised, 3 and 3 stowed. The largest channel change was 127/255. Restoring the original nodes restored every pixel. Keep grouping diagnostic only.

## Backface culling

The first trial included the windscreen and two side panes. The game makes them transparent in `_fit_ladder_truck` after import, so the opaque-material check alone missed them. An approach capture changed 1,032 pixels around the cab. Exclude all three panes in the importer and check them explicitly in `tests/closed_vehicle_surfaces.gd`.

Apply the existing closed-shell test after assigning the shutter and tyre finishes. Check every imported detail level. An independent directed-edge and component-volume check passed on 3,236 index buffers. The 814 eligible surfaces account for 112,040 of 153,190 full-detail triangles. The other 132 surfaces remain double-sided, including all six tyres and the 50 main red enamel surfaces. All 938 imported mesh nodes match the previous import in local transforms, surface arrays, detail indices, material names and albedo.

Use the [isolated camera test](station-fleet-backfaces.md#alternating-isolated-views) with a 1.84 m target and camera offsets scaled by 2.05 for the truck. The close offset before scaling is (−2.8, 1.65, 1.9) m. Alternate double-sided rendering with culling on 17 materials in the same scene. Linux llvmpipe median block times follow.

| View | Double-sided ms | Culled ms | Draws in both | Changed pixels at 960 × 760 |
| --- | ---: | ---: | ---: | ---: |
| Front | 53.466 | 60.319 | 2,844 | 20 |
| Side | 64.086 | 63.460 | 1,993 | 2 |
| Rear | 72.484 | 60.982 | 1,892 | 12 |
| Deck | 87.117 | 77.386 | 1,923 | 1 |

The front median rose on the software renderer. Submitted primitives stayed constant. Sparse edge differences remain on the lattice and body, up to 150 levels in a channel.

Repeat on the integrated Radeon with 12 settling frames and 32 timed frames per block, reversing the sequence in a second process. All eight paired images matched pixel for pixel on this hardware. Median block means in milliseconds follow.

| View | First order | Reverse |
| --- | ---: | ---: |
| Front | 2.624 → 2.863 | 1.752 → 1.502 |
| Side | 2.167 → 2.315 | 1.788 → 1.659 |
| Rear | 2.281 → 2.118 | 1.594 → 1.378 |
| Deck | 3.502 → 3.275 | 3.136 → 2.936 |

## Radeon replay

Use the same two approach segments and toggle only backface culling, with the original individual ladder parts. Discard a pilot that toggled 931 surfaces including unrelated runtime cab details. In the retained trials, match by mesh identity in the imported scene, then collect the active single-sided materials in the parked truck. This covers 812 surfaces with 19 active materials. The parked representation differs from the raw import. Each arrow shows double-sided → culled. See the [measured blocks](ladder-closed.csv).

| Order | End step | Mean wall ms | Median block ms | Mean GPU ms | Mean draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Forward | 250 | 32.187 → 32.553 | 31.948 → 33.434 | 19.641 → 19.337 | 10,187.9 → 10,188.7 |
| Forward | 310 | 30.419 → 32.376 | 31.489 → 33.762 | 17.431 → 19.483 | 9,162.8 → 9,164.4 |
| Forward | all | 31.303 → 32.465 | 31.829 → 33.762 | 18.536 → 19.410 | 9,675.3 → 9,676.6 |
| Reverse | 250 | 29.948 → 29.883 | 29.651 → 28.321 | 20.225 → 20.035 | 10,188.7 → 10,187.9 |
| Reverse | 310 | 29.670 → 27.715 | 31.168 → 29.450 | 18.407 → 17.160 | 9,164.4 → 9,162.8 |
| Reverse | all | 29.809 → 28.799 | 30.542 → 28.337 | 19.316 → 18.598 | 9,676.6 → 9,675.3 |
| Both | all | 30.556 → 30.632 | 31.489 → 31.290 | 18.926 → 19.004 | 9,676.0 → 9,676.0 |

Both comparisons used the same transform digest `cfa331027adaeb3129f61b80c2bc2317095b385b650a294a1c3e27e48964a268` in both orders. All 1,024 measured frames per comparison retained focus. Comparing adjacent warmup blocks again showed up to two background pixels changing. At identical warmup offsets all 12 captures with the revised import matched the ungrouped captures from the original import pixel for pixel. Culling won 6 of 16 adjacent comparisons. The pooled mean increased by 0.076 ms while the median decreased by 0.199 ms. Timing moved in opposite directions between processes under variable workstation load. There is no consistent station frame time benefit. These are Linux results only.

## Repeatability and gameplay

Repeat the isolated Radeon comparison in four more fresh processes with alternating test order. All 24 image pairs across the [six runs](ladder-radeon.csv) matched exactly. For each run compare the median of four culled block times against the median of four double-sided block times. Negative changes are faster.

| View index | View | Faster runs | Median relative change |
| ---: | --- | ---: | ---: |
| 0 | Front | 3/6 | −3.6% |
| 1 | Side | 2/6 | +6.3% |
| 2 | Rear | 4/6 | −4.9% |
| 3 | Deck | 6/6 | −6.4% |

Keep the closed-shell change for the repeatable close deck improvement, with a possible side-view penalty. The deck view improved by 4.6–9.3% across runs. Recheck the side view before extending this treatment to more trucks.

The pinned Linux engine passed closed_vehicle_surfaces, ladder_finishes, ladder_lockers, parked_vehicle_lod, pancake_rescue and vehicle_gallery_drive filtered to Ladder truck. All four original-node rescue captures across two cycles matched the original import exactly at 960 × 600. The [paired images](../verification/ladder-station.jpg) show double-sided rendering on the left and culling on the right, with four isolated software views followed by the first raised and stowed Radeon views. The rating remains 60/100.

## Side view follow-up

The earlier side-view comparison changed the render state on the same materials. It did not measure the effect of splitting a shared material between closed and open parts. Compare the actual imports and include a third control.

Use the [side profile](../../tools/ladder_side_profile.gd) in the same private 960 × 760 X11 setup with Godot NG 26443087b and Compatibility. Start from the imported scene at 74335942. The baseline is the local PackedScene saved with `ResourceSaver.save(load("res://vehicles/ladder_truck.glb"), path)` before reimporting, at 847353ff. Supply a local absolute path outside the game.

```sh
godot-4.8 --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility \
  --resolution 960x760 --windowed --disable-vsync --script res://tools/ladder_side_profile.gd \
  -- --baseline="$BASELINE"
```

A uses the original import. B uses the new import with culling disabled, preserving the material split. C uses the new import with culling enabled. Warm up each mode, require equal pixels in all three stills, then run all six permutations twice per shadow setting. Allow 16 settling frames before each block of 64 moving frames. Use six fresh processes, appending `--reverse` on runs b, d and f to reverse the permutations and shadow order. The [432 measured blocks](ladder-side.csv) retained focus throughout. The stills matched in every process. Each shadowed frame ended its block with 1,993 draws and 218,794 primitives. With shadows off those counts were 946 and 105,818.

Compute each relative change within one permutation, then take the median across 72 permutations. Negative is faster. CPU and GPU times are viewport counters and can overlap.

| Shadows | Comparison | Wall | CPU | GPU | Lower wall time |
| --- | --- | ---: | ---: | ---: | ---: |
| On | A → C | −7.07% | +2.00% | −6.76% | 55/72 |
| On | A → B | +1.38% | +0.53% | +2.33% | 26/72 |
| On | B → C | −8.54% | +1.34% | −9.79% | 57/72 |
| Off | A → C | −8.56% | +0.96% | −9.39% | 60/72 |
| Off | A → B | −0.74% | −2.09% | +0.28% | 41/72 |
| Off | B → C | −6.45% | +1.93% | −8.60% | 55/72 |

The median paired wall and GPU times for C were lower than A in each of the six processes with either shadow setting. The material split alone had a small cost with shadows on. The isolated side-view slowdown did not recur under this longer balanced protocol. The test cannot attribute the earlier variation to any single cause. It leaves the city result unchanged.

## Stowed player ladder

The new local chassis exposes 174 moving and supporting parts previously covered by the fixed exterior. Removing the entire assembly for diagnosis saved about 350 draws, but also removed the working ladder. Suppressing render-server visibility on 822 already masked stock pieces saved no draws and did not improve mean frame time. Neither control is a gameplay change.

The earlier 90-part station experiment included section guides with several native detail levels and moved groups through the rescue. This test instead targets the driven truck. Share the 20 identical rungs and the 42 matching braces in two groups under their existing parent while stowed. Each mesh has 24 vertices and no detail levels. Compare the full geometry, surface format and finish before sharing. Leave six slightly different braces, guides, rails, joints and the basket alone. Switch to individual pieces before reparenting for a rescue. After restoring their original transforms, show the two groups again. Parked trucks and older local shells with a fixed ladder are excluded.

### Driving replay

Run [the probe](../../tools/stowed_ladder_profile.gd) in fresh data, config and cache directories, with the same warm Mesa shader cache. Use Godot NG 26443087b on Linux with Radeon integrated graphics, Compatibility, private Weston GL and Xwayland, 960 × 760, dummy audio, VSync off and a fixed 60 Hz simulation step. Use the local body directory and then an empty one, each first in default order and then with `-- --reverse`. The timing run saved images outside the timed blocks. The checked-in probe compares them in memory.

Seed 74. Freeze gameplay after startup, disable adaptive resolution and use a 65 m far plane. The two fixed cameras look at the same moving truck from opposite quarters. For each view alternate individual A and grouped B as ABBA BAAB six times or in reverse. Each block resets the pose, warms up for 12 frames, then rotates the truck by 0.003 radians and translates it by 22 mm per step for 48 frames. The last step is 47. Measure elapsed wall time between rendered frames. This tests close driving views with the surrounding scene present. It does not measure city simulation, the standard camera range or Windows performance.

[Raw timing blocks](stowed-ladder.csv) include total draws per 48-frame block. All 18,432 timed frames were in focused blocks. FPS is 1000 divided by mean frame time in milliseconds. Each pair compares adjacent blocks from the same view. The camera, movement, render settings and mesh resources remain fixed between modes.

| Body | Order | Mean ms, A → B | FPS, A → B | B faster |
| --- | --- | ---: | ---: | ---: |
| Local | Forward | 6.831 → 6.774 | 146.39 → 147.63 | 23/48 |
| Local | Reverse | 7.093 → 6.926 | 140.98 → 144.38 | 25/48 |
| Stock | Forward | 9.193 → 8.547 | 108.78 → 117.00 | 31/48 |
| Stock | Reverse | 9.925 → 9.427 | 100.75 → 106.08 | 22/48 |

The two groups saved 120 draws per frame in every pair. Start and end images from the first block of each mode matched in all 16 comparisons. Combined throughput rose 1.64% for the local body and 6.37% for stock. Timing was noisy. The local front-quarter mean in the forward run increased from 6.995 to 7.043 ms. Across both orders the stock 95th percentile of block means increased from 14.218 to 14.435 ms.

For a sensitivity check, resample six eight-block cycles with replacement within each order and view, retaining paired timings. Over 10,000 resamples with NumPy default_rng seed 744, local first then stock, the middle 95% of FPS changes ranged from −2.81% to +6.25% and −2.36% to +16.12% respectively. The draw reduction is consistent. These measurements do not establish a reliable FPS gain beyond the captured runs.

Stock and local rescues passed, including the separate instanced rescue test over two cycles. Three local rescue frames matched pixel for pixel before, during and after deployment on llvmpipe. Mixer grouping, locker clearance, finishes and all 25 local driving checks passed. The checked-in replay completed 96 blocks with its image assertions enabled.

### Hidden bar notifications

Keep both stowed groups active in the driving replay. Toggle only the 62 hidden sources with `part.set_notify_transform(not disabled)` before settling each block. On Linux with Godot NG 26443087b and AMD integrated graphics at 960 × 760, repeat ABBA BAAB three times per view and reverse the order in a second process. Allow 12 settling frames and measure 48 moving frames per block. [All 96 blocks](ladder-notifications.csv) have equal draw totals within each view. Start and end captures matched byte for byte.

| Run and view | Normal mean ms | Disabled mean ms | Faster pairs out of 12 |
|---|---:|---:|---:|
| First 0 | 13.345 | 13.315 | 8 |
| First 1 | 18.698 | 18.192 | 7 |
| Reverse 0 | 34.838 | 35.736 | 5 |
| Reverse 1 | 44.157 | 53.217 | 3 |

The reverse run overlapped other local work and had much higher variance. Neither view showed a repeatable gain. Keep notifications unchanged. This test used the stock truck and gives no Windows result.

## Shared imported fittings

Reimport the unchanged ladder_truck.glb with Godot NG 26443087b after changing the import script. Compared with 74ce6d6e on Linux, the imported scene shrank from 4,707,894 to 2,185,055 bytes. Its 938 independent mesh nodes now use 343 meshes. Comparing by node path found identical transforms, surface arrays, material names, albedo colours and decoded LOD indices. Both versions have 153,190 triangles, including 112,040 with backface culling.

With both scenes resident to warm dependencies, time 12 cycles per block of CACHE_MODE_IGNORE PackedScene load, instantiation, counting all 938 mesh nodes and freeing. On CPUs 0–7 and 16–23, headless median milliseconds per cycle fell from 41.266 to 16.876 in ABBA BAAB order and 40.381 to 16.157 in BAAB ABBA order. This measures isolated loading. Gameplay FPS and Windows performance remain unverified.

Compatibility on Linux llvmpipe with five workers, seed 74 and traffic colour offset zero gave identical pixels, draws and primitives after five settling frames at 960 × 760. Capture each wheel and two wide shots by day and night. Of 16 pairs, 14 show the vehicle and one wide angle shows only the garage wall. Ladder finishes, fire engine driver, ladder lockers, pancake rescue and closed vehicle surfaces passed.

Rejected batching 60 wheel nuts into 12 groups under the six wheel pivots. After eight warmups, use both orders above with two settling frames and five timed frames per block. The unobstructed whole truck dropped from 5,038 to 4,942 draws but median frame time rose from 138.68 to 142.55 ms and 122.14 to 123.72 ms. Wheel 4 alone improved from 1,095 to 1,037 draws and 101.25 to 99.73 ms and 105.15 to 104.32 ms. Keep individual mounts.

## Parked rungs and braces

Rejected on 72edf0bf. The shared import now permits two groups on the parked truck without reading mesh arrays during play. After rigging the parked wheels, pass only the ladder rungs and webs to StaticMeshInstances.build with a minimum count of 20. This combines 20 rungs and 42 braces, leaving six different braces separate. The graphical check confirmed all 62 local transforms, matching materials and no native detail levels. Godot's dummy renderer returned identity even for a test instance translated by (1, 2, 3), so headless readback cannot establish placement.

Repeat the [sports sedan approach](sedan-station-route.md#controlled-replay) with local bodies, Godot NG 26443087b, Compatibility, private Xwayland, 960 × 760 and Linux llvmpipe with seven workers. The Radeon was at 100% utilisation before the test. Replay every fourth pose from the last 48 at each stop, starting at index 3. Restore camera, player, wheels, traffic, tram cars and pedestrians, then refresh the camera guard. Allow four settling frames and measure the next eight through frame_post_draw. Exclude the initial grouped and loose capture blocks. The remaining blocks use ABBA BAAB with A loose and B grouped. All measured frames retained focus.

| End step | Mean draws A → B | Mean primitives A → B | Mean wall ms A → B | Median block ms A → B |
| --- | ---: | ---: | ---: | ---: |
| 250 | 8,178 → 8,104 | 1,280,952 → 1,281,543 | 213.26 → 216.53 | 214.04 → 216.31 |
| 310 | 8,168 → 8,079 | 1,248,757 → 1,250,588 | 182.82 → 192.06 | 186.56 → 205.98 |

OpenCV found five of six road pairs identical at indices 19, 31 and 47. Two pixels differed by at most two channel levels in the other pair. The station wall obscures much of the ladder from the road. An unobstructed side view saved 108 draws and matched exactly at noon and midnight. Exclude the camera inside the wall. Replacement views along the ladder from both ends with stock vehicles matched exactly in all four day and night comparisons and saved 119–131 draws. The larger group bounds submitted more primitives on approach. Neither section showed a wall-time improvement. These software timings cannot establish Radeon or Windows performance.

### Radeon follow-up

When GPU utilisation fell to zero, repeat with the integrated Radeon on the same local build. Build the two groups after scene setup. Replay every pose at the two stops with 16 settling and 32 measured frames per block. Exclude two capture blocks, then run ABBA BAAB twice and invert the order in a fresh process. Both processes replayed the same transform trace and matched the software image comparisons within each pair.

| End step | Wall ms A → B | Reverse wall ms A → B | GPU ms A → B | Reverse GPU ms A → B |
| --- | ---: | ---: | ---: | ---: |
| 250 | 26.46 → 24.47 | 26.20 → 28.32 | 18.91 → 18.63 | 19.34 → 21.14 |
| 310 | 28.74 → 26.67 | 37.06 → 38.61 | 21.26 → 19.24 | 21.24 → 22.45 |

The machine became busy again during the experiment. Another graphics process was running by the reverse trial and GPU utilisation reached 100%. The timing advantage changed sign in both segments. Keep the candidate out of the game pending a quieter test.

## Parked chassis fittings

Baseline 8e160d24. At noon from (24.85, 1.74, 9.39) facing the central library, branches obscure the sign. Of 7,137 draws, disabling just normal shadow casters on the parked ladder truck removed 1,092. Restoring those casters restored the original count. The other fire engine accounted for 963 in a separate toggle. This diagnostic is not a proposed change to shadows.

The current ladder import shares identical meshes. Group 144 fixed suspension, driveline and step parts into 13 MultiMeshes under their original parents. Retain the source nodes for bounds and leave the wheels, shutters, lights, working ladder and player model alone. This differs from the earlier wheel nut and rung trials. The fire engine does not have the same shared geometry.

### Close inspection

Godot NG 26443087b, Linux Radeon integrated graphics, Compatibility, private Wayland display, 960 × 760, CPU affinity 8–15 and 24–31, fixed 60 Hz simulation. Alternate individual and grouped geometry in ABBA BAAB order and its inverse. Each block used eight settling and 28 measured frames with the camera moving 12 mm per step. Median block means in ms and approximate draw savings follow.

| View | Original / grouped | Reverse order, original / grouped | Fewer draws |
| --- | ---: | ---: | ---: |
| Library through branches | 19.804 / 18.923 | 18.589 / 18.723 | 135 |
| Open bay | 13.754 / 13.617 | 13.524 / 13.223 | 262 |
| Rear wheel pair | 15.132 / 14.993 | 14.804 / 14.769 | 167 |

Five of eight static image pairs matched exactly in both launches. The low front view changed seven pixels by at most 3/255. The rear underside changed eight pixels at noon and seven at midnight. The largest differences were 54 and 41 near the edge of a small suspension fitting. Enlarged crops showed no missing hardware. The test in parked_vehicle_lod checks all transforms with the graphical renderer. Both Linux engines (26443087b and 84f437b4b) passed the headless checks for shared meshes, materials, parentage, wheel exclusions, distance switching and collision bounds. The pinned engine also passed ladder_finishes, ladder_lockers, fire_engine_driver, the fitted ladder gallery drive and pancake_rescue with stock and fitted models.

### Station replay

Use the [sedan protocol](sedan-station-route.md#controlled-replay) with fitted bodies enabled and end steps 250 and 310. Record transforms with drawing disabled. Replay them with the rest of the simulation paused. Compare original fittings (A) with instances (B) before and after the integration. Each segment starts with four warmup blocks. Measure frames 16–47 of each 48-frame replay, excluding the geometry switch and gameplay logic. The first two launches used eight measured blocks per segment, ABBA BAAB and its inverse. Mean frame times in ms were 25.115 → 24.645 and 25.973 → 19.680 at step 250, then 26.291 → 25.685 and 20.500 → 23.768 at step 310.

[Integrated replay samples](ladder-chassis.csv) use ABBA BAAB BAAB ABBA then its inverse per segment. Each version has 512 frames per segment. The frame timer includes transform submission through frame post-draw. Mean draws include the rest of the street.

| End step | Draws A / B | Mean ms A / B | Median ms A / B | p95 ms A / B |
| --- | ---: | ---: | ---: | ---: |
| 250 | 8156 / 7993 | 24.445 / 24.273 | 25.422 / 25.260 | 32.473 / 31.786 |
| 310 | 7986 / 7817 | 23.300 / 23.546 | 24.458 / 24.207 | 32.352 / 32.654 |

All three launches reproduced the same image differences. Four of six pairs matched exactly. At step 250 offset 16 one pixel changed by one level, and at step 310 offset 32 two pixels changed by one level. The reduction in draw calls was repeatable. Frame time varied by block order, with a higher mean at step 310 in the longer run. These figures do not establish an overall FPS improvement or Windows performance.

## Blender geometry audit

Imported the saved ladder truck and sleeper cab GLBs separately into empty Blender 5.3.1 scenes. Used the [Blender asset QA game profile](https://github.com/EL4CTEO/blender-skills/blob/b41afe28b202d88502666979493aaf093e3fccef/skills/blender-asset-qa/scripts/qa_check.py) at 1 mm plane distance and 2 mm contact tolerance. Both checks ran without automatic skips and both reported errors. No rating increase.

- Ladder truck, 938 meshes and 153,190 triangles. No coplanar overlap reported. Eleven suspected detached groups include the grille recess, windscreen gasket, universal joint pin and basket markings. Inspect them against the delivery photograph and raised rescue pose before moving parts. Many of the 969 warnings concern coincident vertices, which can carry split normals.
- [Sleeper tractor](../model-reviews/local-bodies.md#sleeper-tractor), one imported mesh and 54,607 triangles. Three suspected detached groups, five suspected overlapping pairs and 883 back-to-back candidates need inspection. The cab alone sits 0.1635 m above ground because the game supplies the wheels.
- The sleeper UV report counted 6,702 zero-area faces. Direct GLB inspection found 1,370 glass triangles with a constant material and 5,277 lining triangles with vertex colours. Neither primitive uses texture coordinates. Of the 47,960 textured exterior triangles, 55 have exactly zero UV determinant. Check those patches before repacking. Comparing sorted position triplets also found 41 repeated exterior triangles and four repeats on the lining. Check winding and material intent before removing any.

## Parked pumper detail range

With the ladder truck grouped, the other fire engine still submitted small fittings in the library shadow pass. The current pumper GLB has 705 meshes and no byte-identical duplicates. Joining the whole body would affect the working locker. Instead, use native distance culling for parked hardware up to 25 mm across, with a 26 m range and 2 m hysteresis. The test vehicle qualified 32 instrument markings, 12 mud flap bolts and 52 fasteners on the deck, steps and kick panels. The driven model retains the original ranges.

### Radeon comparison

Linux Godot NG 26443087b, Compatibility, private Wayland display, 960 × 760, 52° vertical field, 55 m far plane, fixed 60 Hz simulation, seed 74. Freeze gameplay with the default parked engine, before the distant fleet settles. Alternate unlimited and limited ranges in BAAB ABBA order with B limited. Allow six frames per switch and record 28 frames. Values are median block means for elapsed time and median block medians for GPU time.

| View | Draws | Primitives saved | Wall ms | GPU ms | Changed pixels |
| --- | --- | ---: | --- | --- | ---: |
| Library branches | 7,001 → 6,905 | 3,074 | 44.134 → 44.292 | 35.115 → 34.405 | 0 |
| Street, 32 m | 8,943 → 8,751 | 6,148 | 56.818 → 54.085 | 55.727 → 49.338 | 1 |

The first run included views obscured by station walls and hung on shutdown after writing all frames. For the completed run, keep the library setup, then move the parked vehicle to z = 2.35 m for the street comparison only. Aim from 32 m west and 2 m above a point 1.8 m above the vehicle origin. The change in the street image was one pixel near the cab step. The machine was busy, so the timings do not establish an FPS improvement.

[Image crops](../verification/parked-pumper.png) show original, limited and absolute difference from left to right. Below the street view are three frames of an isolated approach at 32.5, 24 and 23.5 m. Move the vehicle above the city and approach along normalized (−1, 0.58, 0.41) from 34 to 17 m in half-metre steps, three frames per step. [All 35 pairs](parked-pumper.csv) changed at most seven pixels each, with individual channel differences up to 219/255. Images matched from 23.5 m inward. All draws returned by 21.5 m. The separate close view and midnight front view matched exactly. The isolated overhead view changed nine pixels.

Both Linux builds (26443087b and 84f437b4b) passed parked_vehicle_lod, parked_far_models and fire_engine_locker. Each built 79 distant vehicles from 19,672 parts in 815 surfaces. Both work lights and the opening shutter remained functional.
