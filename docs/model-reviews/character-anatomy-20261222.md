# Character anatomy, gait and access review

The comparison uses the isolated 8e4b1a38 game and a second copy with this revision. The source is original procedural geometry. Identity, clothes, stature, profile colours and the existing rig follow the game's portraits and player walk artwork. No private photograph is included.

## Construction and references

Astra 6.3 authored the Bob lofts in `tools/character_joints.bob`. With Bob 0.1.5 on PATH, run the following under Blender 5.3.1 from the game root.

```sh
blender -b --factory-startup --python-exit-code 1 --python tools/build_character.py
blender -b --factory-startup --python-exit-code 1 --python tools/build_hands.py
```

The character builder checks Bob volumes and dimensions, welds and unwraps the parts and exports them alongside the tailored garments. It runs the portrait generator for both players and saves Characters.blend. Hand meshes are a separate build. Import with the project's pinned Godot build. The importer extracts small matching iris images per portrait and material. Keep the Pupil material addressable for cab sightline tests.

- [Blender Studio stylized character workflow](https://studio.blender.org/training/stylized-character-workflow/5da058f0e2e7bac4cc81bd56/) and [eye anatomy](https://www.proko.com/course-lesson/how-to-draw-eyes-anatomy-and-structure) informed the curved eye surface and shaped lid rims. The pupil and iris share the cornea's curvature. Upper and lower lid boundaries follow it.
- [Nasal planes](https://www.proko.com/course-lesson/how-to-draw-a-nose-anatomy-and-structure) and [ear folds](https://www.proko.com/course-lesson/how-to-draw-ears-anatomy-and-structure) informed the brow, cheek, tip, chin, helix and concha. The ear fits below the spectacles. The neck flares under the collar.
- [Hand anatomy](https://www.proko.com/course-lesson/how-to-draw-hand-bones-anatomy-for-artists/) informed the fused palm, knuckles and curved finger groups. Preserve Hand, Forearm and the local grip target. The trouser bridge keeps the vehicle seat datum. Sleeves and trouser cuffs keep the existing elbow, knee and ankle pivots.
- [Monmouth walk phases](https://animation.monmouth.edu/instruct/animation/walk-cycle/) and [Animation Mentor sitting](https://www.animationmentor.com/blog/tutorial-animate-characters-sitting-down/) informed weight transfer, stance release, toe-off and torso tilt. Support anchors use the moving deck frame on Lotten. Ambient actors keep the existing pose update policy and share the new geometry.

## Measured scope

Full-detail visible meshes in the isolated headless scene, before distance LOD and batching, gave these counts. Surfaces are potential submissions. Renderer draw counts and hardware FPS require their own measurement.

| Figure | Triangles before → after | Surfaces before → after | Locally moving transforms | Bones |
|---|---:|---:|---:|---:|
| Axel | 165348 → 77636 | 94 → 45 | 20 | 12 |
| Alma | 191484 → 103776 | 107 → 58 | 20 | 12 |
| Waiting medic | 151492 → 64788 | 32 → 31 | 17 | 12 |

Indexed trainer detail replaces individual eyelet and lace objects. One subdivision level keeps the rounded garments and reduces skinning work. In one 1000-update headless sample player pose updates took about 31–32 microseconds without anchor tracking and 36 with it. The original took about 30–31 microseconds. The added contact work is limited to the player. These are isolated samples.

- Blender game-profile audits passed all 18 imported component files. Random-colour and wire reviews cover the two heads, ear/neck, garments, sleeves and hands. Pivot-local components intentionally straddle zero. Remaining warnings include split edge vertices and stacked facial UVs, plus 35 back-to-back pairs on Alma's layered summer cap. The iris is deliberately mirrored. Do not use the stacked UVs for a unique light bake. Software Godot views cover front, three-quarter, profile, standing and side stride for both players and the medic.
- `tests/character_ground_contact.gd` measures flat heel and toe samples through turns at 90 Hz. Maximum frame slip dropped from 7.53 mm to 0.116 mm. Both avatars lift their feet during stationary turns. The existing player gait, grip equivalence, jump, quay walkers, wheelchair and boule tests passed.
- `tools/fleet_cabin_audit.gd` recorded 132 driver combinations. Seat measurements, visible driver state, recorded wheel offsets and shoulder reaches match the base. The 144 shell candidate ray checks had minimum sampled head clearance 19.58 mm. This samples face and hair bounds against cabin triangles and excludes a full accessory and limb collision proof. The AX40 seating test separately measured 106 and 200 mm headroom and 14 clear glazing rays for each player.
- `tests/character_shopper_pose.gd` compares the physical trike handlebar and boots at the rig handoff. The previous animation ended 220 mm ahead of the actual hip. Both seated boot targets now coincide within 0.001 mm and palms reach the bar within 0.019 mm. The shoe rests on the raised traction ribs 8 mm above the foot mat. The kiosk and shopper test also passed.
- `tests/character_lotten_contact.gd` follows both avatars up and down the ten treads. A lead toe can reach two risers ahead. Foot probes use the private deck triangles and the body still uses the original step tolerance. Only the marked companionway caps speed at 0.66 m/s. The changed timing exposed an inward gate striking a waiting passenger at 5.2 m from centre and pushing the walker into a bench. The gate now checks the swept leaf against the passenger, and button boarding uses a clear 4.12 m waiting point. The landing access test includes deliberate opening and closing obstructions. The ordinary boarding walk still traverses both gates, the saloon, stairs, promenade and wheelhouse. Both profiles passed passenger transfer and save/resume checks.

The measurements cover a bounded anatomy and contact pass. Hardware performance, full motion footage and exhaustive swept body clearance across every vehicle remain separate review work.

## Current-main integration review

Root composed the revised silhouettes, golf cart and character changes onto main 93ad46f5, preserving the separate wash. All 154 driver contracts (77 road vehicles × both avatars) matched the revised-car baseline for seat, visibility, steering offset and shoulder reach. The eleven added vehicles also passed sampled interior head rays, palms, painting, boarding and stable-key resume for both avatars. Actual AMD X11/OpenGL views covered both avatars in each added vehicle. The existing Alma jacket windowpane artwork is identical in both character variants. This does not establish exhaustive swept limb clearance.

The full prior 19-scenario composition check passed. On current main, eight additional checks passed: everyday_cars, golf_cart, wash_hall, workplace_selection, checkpoint_vehicle_ids, ferry_passenger, vehicle_audio and traffic_turn_indicators. All translated catalogs have 1,146 messages.

The current-main hardware ABBA was rejected when the third warm run lost focus throughout all 600 intervals. Its complete serial learning cycle had byte-stable shader caches; the first two warm runs passed their individual gates. Root graphical inspection also found differing traffic colours: the new traffic_colour_offset has its own randomized generator, independent of the existing fixture seeds. No frame-rate gain is claimed from those runs. A separate revised fixture now controls that input before city construction, verifies ten realized paint colours, and requires stable initial focus while retaining all existing per-interval focus and completed-draw gates. Actual headless colour traces match across A and B. A complete accepted hardware comparison remains open. Linux results cannot establish Windows performance.

The final canonical import and nine scenarios passed: everyday_cars, golf_cart, character_ground_contact, character_shopper_pose, character_lotten_contact, traffic_network_contacts, checkpoint_vehicle_ids, workplace_selection and wash_hall. All twelve Blender sources were checked for image datablocks: only the two procedurally generated HazelIris images were packed in Characters.blend; the eleven vehicle sources contain no images.

## Complexion-aware resident mouth finish, 2026-12-26

The procedural resident already varies skin, ears, neck and eyelids across four complexions, but `Portrait.glb` supplied the same bright lip material to every resident. The mismatch was clear in the darkest resident's [baseline close view](../verification/resident-dark-lips-before.png). [Proko's lip anatomy lesson](https://www.proko.com/course-lesson/how-to-draw-lips-anatomy-and-structure) informed review of the mouth planes and seam; no source image enters the game.

`scripts/main.gd::_make_walker` now reuses skin-derived lip and mouth-seam materials for ordinary resident complexion variants 1 and 3. Variants 0 and 2, Axel, Alma and other avatar labels retain the original materials. The existing five-surface facial mesh, node names, geometry, transforms, gait and seating contracts are unchanged. The darker resident's [matched after view](../verification/resident-dark-lips-after.png) reads more consistently with the surrounding skin. Pinned Godot NG AMD OpenGL front and three-quarter views under the same isolated light changed only the mouth/nostril region for variants 1 and 3; variants 0 and 2 and the avatar were pixel-identical to baseline in both views. The isolated head fixture remained at 12 draws and 13,810 primitives, or 14,962 primitives for variant 1's different hair.

Five fresh-XDG pinned-engine scenarios passed: `character_ground_contact`, `character_shopper_pose`, `character_lotten_contact`, `ambulance_seating` and `doctor_seating`. A current-game night close view of the variant-3 Villa resident showed the two intended facial surface overrides and no misplaced feature. This is a face-detail correction; city frame time, daylight city appearance and native Windows performance were not measured.

## Private gripping-hand contour trial, 2026-12-27

After the rejected Tripo anatomy pilots, an isolated Blender 5.3.1 copy of `tools/build_hands.py` revised only the active procedural gripping hand's finger joint and fingertip sections. The candidate kept the wrist/palm envelope nearly unchanged and produced 1,600 triangles versus 1,599 in the control. Neutral close views from the palm and side showed almost no silhouette improvement and slightly lumpier finger webs. The candidate was rejected before city, walking, seated steering, mirrored-hand or rig-contact checks. No active hand source or asset was changed, and no Tripo credits were spent. The private control/candidate images and build are in `/home/yeager/.cache/ht-hand-contour-trial/`; a more deliberate sculpt and full pose/contact validation are required for further anatomy work.

## Private eye-and-lid sculpt trial, 2026-12-27

An isolated Blender 5.3.1 copy of the active procedural portrait generator narrowed the eye patch and brought the existing upper and lower lid meshes closer around both Axel's and Alma's unchanged pupil centres. The [existing eye-anatomy reference](https://www.proko.com/course-lesson/how-to-draw-eyes-anatomy-and-structure) guided the trial; no external pixels entered the asset. Matched neutral front and profile views from both generated portrait scenes showed a clear change, but Axel looked drowsy and Alma's expression changed under her glasses without a convincing realism gain. The candidate was rejected before active source integration, city lighting, seated steering, gait or draw-cost checks. Private source, generated GLBs and paired renders are under `/home/yeager/.cache/ht-eye-sculpt-trial/`. A full expression and face-shape study needs neutral and animated acceptance gates before another integration attempt.

## Local walking aid grips, 2026-12-27

Both handles move with the resident. Solve the arms in the resident's coordinates and apply the rollator handle pitch within the final palm transform. Shoulders still move every step. Carried parcels and other world targets retain the world-space entry point.

AMD Linux, pinned Godot NG 26443087b, cores 6-7 and 22-23, fresh profiles, baseline 44b18cc7. Instantiate each version directly, seed 74, traffic colour offset zero, start the city with automatic processing disabled. Time both pushing residents together with _animate_steps at 1/60 s, repeating 180 steps of 0.019 m and 60 stopped steps ten times per block. Discard one warm-up block and take the median of eight blocks. Headless ABBA times were 23.43, 22.31, 21.98 and 23.22 microseconds per pair. This saves about 1.2 microseconds in this routine. It does not establish a frame-rate change or Windows performance.

Reviewed 1280 × 720 AMD Compatibility views of both residents before and after the change. Hands remained on the handles. The first graphical fixture replaced an instantiated script and reported leaked resources at baseline shutdown, so its timings were discarded. The four direct headless runs exited cleanly. The rollator test now checks the orientation of both palms during all 14 sampled turning frames. Player gait, pedestrian aid wheels and 270 grip equivalence states passed.

Ground contact, shopper pose and the 43-vehicle parking-based delivery test passed. The separate continuous parcel_trip drive with vehicle 44 and seed 2 stalled at stage 0 at (-3.975292, -0.02, 2.35) on both 44b18cc7 and the candidate. Neither a signal nor the intersection wait flag was active in the baseline trace. Investigate the two stopped turning cars separately.

## Current-main character rendering comparison, 2026-12-27

Two isolated copies of a5a9eb02 used the same gait, traffic, vehicle rigs and gameplay. B kept the shipping procedural characters. A used 93ad46f5 character OBJ, MTL and GLB files, avatar_details.gd and the original scripts/main.gd section from the AvatarDetails declaration up to _apply_reading_size. New-only resources remained available to current code. This isolates the revised character rendering in today's city. It does not evaluate Tripo replacements or the historical gait changes. Both copies passed character_ground_contact for Axel and Alma.

Pinned Godot NG 26443087b on AMD Linux, Radeon integrated graphics, X11 Compatibility, safe render thread, CPU cores 6–7 and 22–23. The Station benchmark used 960×600, fixed 60 Hz simulation, 600 measured intervals per drive, daylight, performance preset, adaptive graphics off, 130 m range, short sun shadows, 75% 3D scale, fixed traffic paint and no radio. Each launch had separate absolute XDG directories. Before measurement the harness required 30 focused frames. All accepted intervals retained focus and had exactly one completed draw. The ten material colours logged after assignment matched for IDs 66–75. Player and traffic trajectory checksums were 4289564612 and 2008661487. The Station comparison tool matched the route and graphics columns on every row.

The cold ABBA recorded 53.80 / 52.30 / 52.68 / 47.56 FPS. The pair direction reversed and p99 exceeded 120 ms throughout. Keep these separate from warm results. Starting with the first cold A cache, serial B/A/B learning changed one then zero then zero Godot shader files. Fresh profiles received copies of the same learned Godot and Mesa caches. All four warm runs retained byte-identical Godot shader files. Each passed 30 seconds of CPU and memory preflight and 35 seconds of monitoring covering the full route. One cold and six warm attempts exceeded the load limits and were excluded.

| Warm order | FPS | Median ms | p95 ms | p99 ms | Mean draws | Mean primitives |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A1 | 61.83 | 14.07 | 22.97 | 26.54 | 9038 | 844876 |
| B1 | 62.42 | 14.11 | 22.77 | 28.50 | 8927 | 766666 |
| B2 | 56.00 | 15.92 | 25.63 | 32.01 | 8929 | 766785 |
| A2 | 51.87 | 17.46 | 28.42 | 33.40 | 9041 | 844878 |

Across 1,200 warm frames per version, throughput rose from 56.41 to 59.03 FPS (+4.65%). Mean work fell by 111 draws and 78,151 primitives per frame. Pooled p95 fell from 26.66 to 24.91 ms while p99 rose from 31.38 to 31.63 ms. Both pairs favoured B for throughput, but substantial drift limits attribution. Do not extrapolate to other routes or Windows.

Reviewed all four warm finish views plus full-body and facial views of both avatars beside the ambulance. Repeated warm finish images differed at 15 pixels for A and 33 for B out of 576,000. The first A/B difference covered 963 pixels. The driving camera mostly shows distant figures. Close-ups confirm the revised eyes, ears and clothing, with angular hair and simplified hands still apparent. Local evidence is under ~/.cache/ht-udde/avatarsbench.UFz1, with warm/*.ok pointing to the accepted runs.
