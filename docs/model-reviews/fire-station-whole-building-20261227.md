# Core fire station whole-site audit, current main ec93fd67

This bounded audit scores the single fire station in the playable city, including its runtime-built apparatus bays and apron. Independent architectural context comes from [Kalmar County Museum's fire-station study, page 27](https://kalmar.se/download/18.4ba83d73161b2972117289/1519305370741/Kulturhistorisk_utredning_Brandvakten.pdf#page=27), whose elevation has repeated glazed garage doors and a composed upper facade, and [the Greater Gothenburg Fire Station Museum's Torslanda station account, page 1](https://brandmuseet-storgoteborg.se/wp-content/uploads/2024/04/Torslanda.pdf#page=1), showing multiple bays, a marked public identity and a vehicle apron. Neither is asserted to be this fictional model's exact original. No external images were copied.

## Game-view evidence

The sheet contains game-only front, rear, side and apron-oblique near/far views, paired by day and night. Captures used current main, pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800.

![Fire station front, rear, side and apron in paired near and far day and night city views](../verification/fire-station-whole-building-20261227.jpg)

The front reads immediately as a three-bay fire station: numbered openings, red fire appliances, broad concrete apron, high-contrast nameplate, flame blade sign and a roof tower with louvres. The open bays and lighting remain legible at night. The rear is an almost entirely blank red wall, and the side is a broad red plane with four small, repetitive windows. The rooftop is a flat grey slab around the tower and simple equipment housings. These elevations lack the facade layering and material variation visible in the cited references. The apron connects directly to the street, while the nearby parked vehicles and pedestrian route establish a working city site.

The delivered [`brandstation.glb`](../../environment/brandstation.glb) contains 221 meshes, 221 primitives and 17 materials, with no image textures, normal maps or metallic-roughness maps. [`main.gd`](../../scripts/main.gd) hides the imported station foundation, brick shell, garage and roller-door parts, then builds the visible bay shell, doors, floor, apron, signs, fixtures and equipment at runtime. The bay floor and apron use separate procedural shaders; the broad red rear/side shell still reads flat in the captured views. The imported GLB inventory therefore cannot stand in for the final rendered structure or prove a frame-time change.

## Provisional six-axis site score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 65 | Distinctive three-bay frontage and tower, but a simple box-like rear and roof slab. |
| Modeled detail (D) | 50 | Bay controls, signs, louvres, lighting and appliances enrich the front; rear and side have little detail. |
| Color (C) | 65 | Strong rescue red and dark trim distinguish the station, though large red planes lack variation. |
| Material response (M) | 35 | Procedural floor/apron treatment is localized; broad exterior walls and roof remain flat, and the GLB has no image-based PBR or normal maps. |
| Likeness to cited fire-station class (L) | 60 | Repeated apparatus bays and apron fit the class; complete facade and roof treatment is substantially simpler than the references. |
| In-game integration (I) | 70 | Vehicle and foot access, bay controls and appliance return work; the rear and side do not contribute much to the surrounding streetscape. |

**Provisional overall: 35/100** (lowest axis). The gap to the user's 99 target remains 64. This is a conservative visual judgment, not measured similarity to a real fire station.

## Pinned verification and limits

`tests/fire_engine_driver.gd` passed on pinned Godot NG: bay controls and apron alignment, pumper/ladder/ambulance clearance and exit/return, and walking through all three doors to the workshop with appliances parked. The matched captures establish day/night appearance at the sampled viewpoints, not winter/wet material quality or frame-rate performance. No active source was changed; Linux captures do not establish Windows performance.

## Painted timber revision

[Kod Arkitekter’s Liden fire station](https://kodarkitekter.se/projekt/brandstation-liden/) and its [oblique exterior photograph](https://kodarkitekter.se/wp-content/uploads/2022/08/Kod-Sundsvall-Liden-Juli-2025-346.jpg) informed the subdued red timber and pale concrete contrast. The game retains its own three-bay plan and uses a low concrete plinth. One shared shader supplies 18 cm vertical boards with varying tone, recessed seams and distance filtering on the four working shell sections. The imported shell stays hidden. No geometry or collision change.

![Old finish on the left and painted boards on the right, rear and approach in daylight and cycle mode](../verification/fire-station-siding.jpg)

Provisional axes S 65, D 50, C 70, M 45, L 60, I 70. Overall **45/100**, previously 35. The walls now show board relief and a contrasting base. The cycle-mode highlight on the side is much weaker. The empty rear elevation, tower grain pattern, plain roof and lack of physical board edges still limit the result.

Godot NG 26443087b on Linux, Compatibility llvmpipe 900 × 720, fire engine selected. Paused scene, camera offsets (13,6,16) and (13,4,-12) from station center aimed at offsets (1,4,5) and (1,4,-4). Switched the same four materials in original/new/new/original order. Three settling frames then six measured per block.

| View | Original ms/frame | Revised ms/frame | Draws for either |
| --- | ---: | ---: | ---: |
| Day rear | 234.20 | 223.68 | 31,787 |
| Day approach | 229.25 | 221.70 | 32,709 |
| Cycle rear | 218.82 | 211.11 | 25,721 |
| Cycle approach | 191.51 | 190.86 | 23,688 |

Separate launches had mixed timing. The short paired run shows no draw increase. Hardware GPU, moving camera and Windows performance remain unverified. Both fire_engine_driver and building_occlusion passed, including the new check that all four shell sections use one finish.

## Rear clerestory

[DeWees Design's Fullerton Fire Station 6](https://www.deweesdesign.com/project/6-fullerton-ca/) uses clerestories under a sloping metal roof. The game places one high pair of panes behind each bay. The spacing follows the existing apparatus stalls. The window dimensions and the frosted finish are design choices. Sills slope away from the cladding. These opaque exterior panels simulate diffused interior light. The wall remains solid inside and the panels do not cast light into the garage.

The first version used office glass, which left one half of a shared window dark at midnight. The revised finish follows the city night factor across all six panes. Locker enamel and handles have separate finishes. The rear detail raises D to 55 and material response to 50. The tower grain and flat roof remain visible limitations. S65 D55 C70 M50 L60 I70 gives a provisional **50/100**.

![Previous left and revised right, rear, entrance, lockers and two midnight views](../verification/fire-station-clerestory.jpg)

The same paused scene switched between 36 original individual boxes with the original colours and roughness, and five groups plus two clerestory draws before shadow and lighting passes. The fire engine was selected. Each ABBA block settled for four frames and measured ten at 960 × 760 with a 64 m far plane, Linux Godot NG 26443087b Compatibility and eight llvmpipe workers. Separate launches had different traffic and were excluded. The earlier siding study used cycle mode. This comparison forces midnight.

| View | Draws A → B | ms/frame A1, B1, B2, A2 |
|---|---|---|
| Rear day | 14801 → 14768 | 130.12, 106.20, 108.48, 108.63 |
| Bays day | 8644 → 8577 | 92.76, 85.84, 85.25, 85.86 |
| Lockers day | 6987 → 6973 | 68.38, 68.54, 68.48, 67.06 |
| Rear midnight | 3350 → 3346 | 69.80, 70.20, 71.40, 69.41 |
| Bays midnight | 5045 → 4994 | 76.24, 73.79, 75.56, 73.66 |

The two daylight exterior views improved in both orders, with a large first sample on the rear camera. Lockers and the midnight rear view were slower. The midnight entrance was mixed. The reduced draw count does not establish a general frame rate gain on Linux hardware or Windows.

The graphical fire engine regression verified all three parking manoeuvres, visitor access, track supports and window bounds. The occlusion test now checks the actual opaque clinic plaster shader. It passed for 37 default occluders and 42 with the police and station sign options.

## Siding coordinate experiment

At 62117329 the station shell and bakery walls share fire_station_siding.gdshader. The tower uses separate bevelled boards. A local experiment moved the wall coordinate dot product and view-space relief direction into the vertex stage. A second variant also used flat interpolation for the direction.

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760. One 15.16 × 7.08 × 13.63 m box with a directional light, four ABBA rounds per view, four settling and sixteen measured frames per block. Camera offsets from the centre were (0,0,13), (12,1,14) and (21,3,7). The last box was translated to (−331,3.54,−100) to expose precision issues. Values are mean ms per frame.

| Variant | Front baseline → trial | Corner | Translated side |
| --- | --- | --- | --- |
| Vertex | 1.128 → 1.144 | 0.635 → 0.649 | 0.545 → 0.547 |
| Flat direction | 1.185 → 1.157 | 0.635 → 0.639 | 0.527 → 0.543 |

Reject both. The translated capture differed by up to 47 red levels out of 255 although the mean absolute red difference stayed below 0.001. Keep the existing per-pixel course calculation. These are isolated shader results. Tower grain, roof edges and interior windows require separate review.

## Drying tower

[Original left and revised right](../verification/fire-tower-grain.jpg). The source geometry in tools/build_environment.py supplies the bevelled vertical boards, two vent openings and three paint shades. The runtime finish takes the grain direction from those boards and uses the existing wood texture, fine grain normal and roughness maps. The three meshes share one surface with sRGB vertex colours. An earlier linear tint trial darkened the paint excessively. A common roughness of 0.76 replaces three base values from 0.72 to 0.78. The roof slab remains plain, so the whole building stays at 50/100.

Isolated brandstation.glb under Linux Godot NG 26443087b Compatibility at 960 × 760 on eight llvmpipe workers. Four ABBA rounds per angle with five settling and ten measured frames per block. The test compares the imported station with and without the runtime tower finish. It excludes loading and mesh preparation.

| View | Draws | Mean ms |
| --- | --- | --- |
| Vent side | 181 → 175 | 31.03 → 29.41 |
| Rear | 357 → 351 | 33.36 → 30.23 |
| Dim roof overview | 587 → 581 | 23.67 → 23.73 |

Both close views improved in all eight pairs. The overview was slightly slower. No citywide gain established.

## Garage-side glass

[Day and midnight, original left and revised right](../verification/fire-bay-inside.jpg). The six exterior panes were invisible from the garage because their backs ended outside the solid wall. Each now uses two opposing quads instead of a box. The exterior face remains at local z = −6.923 m. The inner face at −6.48 m simulates diffuse daylight. Both fit inside extended frames. These are opaque frosted windows with simulated lighting. Collision and occlusion remain solid. The metal rail crosses the elevated interior sightline.

Six instances now submit 24 glass triangles instead of 72. Linux Godot NG 26443087b Compatibility, llvmpipe eight workers, 960 × 760, paused city, camera far 32 m. Separate launches on 571dc19a and revised code with six settling frames then twelve timed frames. Mean ms changed from 58.95 to 58.77 inside and 86.75 to 87.37 outside by day, 53.90 to 50.22 inside and 61.41 to 60.92 outside at midnight. Exterior day draws varied from 8063 to 8121. The other three views had unchanged counts. One sample per view cannot establish an FPS improvement.

[Standing view at 1.65 m, daylight and midnight](../verification/fire-bay-eye.jpg). The cross rail also partially obscures this sightline. The lower glass remains visible. The graphical driver test passed the face orientation and frame bounds checks, three parking manoeuvres and visitor access.

## Garage ceiling

[Before left and after right](../verification/fire-ceiling.jpg). Day and midnight from 1.65 m, then 3.80 m. The crossbars were structural beams centred at 4.65 m under a roof whose underside is at 7.04 m. Their centres now sit at 6.90 m. Nine strip lights mount beneath three beams, with the six track hangers reaching the fourth. The extraction ducts remain at their original height. The beams no longer obscure the glass at either camera position. The side ducts still cross part of the elevated view.

The dimensions follow the shipped station shell and equipment in tools/build_environment.py and scripts/main.gd. Each door, beam and strip now has a distinct name so Godot cannot replace duplicate names with anonymous mesh IDs during the clearance test. The regression checks roof contact, fixture attachment, track support and a clear band above the window frames.

Linux Godot NG 26443087b Compatibility on llvmpipe with a 32 m far plane. The revised run overlapped a second graphical test, so the recorded timings are unsuitable for performance comparisons.

## Roof flashing

[Original left and revised right](../verification/fire-roof-flashing.jpg). The exposed slab now has a graphite cap, turned-down apron and narrow projecting galvanized lip. The [GAF commercial drip edge](https://www.gaf.com/en-us/roofing-materials/commercial-roofing-materials/perimeter-edge-metal/everguard-tpo-drip-edge) informed the profile. Dimensions and colours follow the fictional station. The main roof field still lacks membrane seams, so material response remains 50.

The three static smoke vents share the perimeter materials. Roof hardware falls from 24 meshes to three, retaining the original 4,512 vent triangles and adding 144 for the folded edges. The larger batches lose independent component culling. The comparison uses the imported station with tower grain on both sides, excluding runtime bay additions and preparation cost.

Linux Godot NG 26443087b Compatibility on eight llvmpipe workers at 960 × 760. Four ABBA rounds per view, five settling frames and ten measured frames per block.

| View | Draws | Mean ms | Faster pairs |
| --- | --- | --- | --- |
| Front roof | 999 → 907 | 39.84 → 37.50 | 8/8 |
| Hinge side | 366 → 338 | 34.52 → 34.64 | 4/8 |
| Dim overview | 597 → 548 | 21.31 → 20.52 | 3/8 |

Only the front roof view improved consistently. No general frame rate gain established.

## Front ventilation

[Paired game views](../verification/fire-station-grilles.jpg) show the original on the left. The two grilles above the vehicle bays use six MultiMeshes for 58 static parts. The imported blades, screws, backing, wire and frame sections retain their original meshes. The fire engine test compares triangle positions, materials and part counts against the imported station. The graphical comparison also checks every local transform. This work preserves the existing design and score.

Two earlier trials included the tower blades. Joining by material slowed three views. Using seven MultiMeshes kept the visible surfaces within one RGB level at one pixel across four captures, but the tower close-up increased from 78.67 to 84.89 ms. The final version leaves the tower alone.

Paused city on Linux with Godot NG 26443087b Compatibility, eight llvmpipe workers and 960 × 760. ABBA BAAB per view, four settling and twelve timed frames per block. The comparison switches between the original vent nodes and the live groups in one scene. Other activity on the machine varied between runs. Compare times within rows only.

| View | Draw calls | Mean ms/frame | Median block ms/frame |
| --- | --- | --- | --- |
| Street | 9355 → 9251 | 152.39 → 138.93 | 138.65 → 139.37 |
| Grille | 3072 → 3026 | 100.01 → 107.24 | 101.36 → 101.94 |
| Tower | 3390 → 3390 | 82.41 → 82.38 | 80.71 → 81.69 |
| Night | 3112 → 3008 | 104.46 → 106.30 | 105.81 → 106.81 |

All four final image pairs matched at every RGB pixel before JPEG encoding. The first street control block averaged 205.39 ms, skewing the mean. Median times increased slightly throughout, including the unchanged tower control. Only the reduction in draw calls and node count is established. The fire engine and building occlusion tests passed.

## Mineral roof

[Original left and revised right](../verification/fire-felt.jpg). The exposed deck uses staggered mineral felt with grain, roughness and normal maps. [Mataki UnoTech](https://mataki.se/yttertak/svetsbara-tatskikt/unotech) informed the choice of exposed roof membrane. The 0.90 by 7.5 m repeat is a design estimate. The material darkens when wet and accumulates snow. Vent housings and the drying tower cap still lack modeled drifts. Drainage details and side-wall variation remain open. Material response rises from 50 to 55 and the lowest axis is now tied with detail at **55/100**.

A first trial affected the entire slab and darkened the ceiling. The final implementation partitions the original triangle indices at the crown, retaining the imported finish on the underside and bevels. The graphical driver test checked the material, deck heights, total geometry count, bounds, visitor access and three vehicle manoeuvres. The headless weather scenario passed. The garage control changed by less than 0.001 mean absolute levels on each 8-bit RGB channel.

Compared against 201279cd in the paused city with pinned NG 26443087b on Linux Compatibility, eight llvmpipe workers, 960 × 760, far plane 32 m. Alternate original and split meshes ABBA BAAB per view, four settling and twelve timed frames per block. Other tests overlapped part of the run. The roof cost two or three additional draws. These local means do not predict Windows or driving performance.

| View | Draws | Mean ms/frame | Median block ms/frame |
|---|---:|---:|---:|
| Dry deck | 8313 → 8315 | 78.69 → 75.43 | 77.15 → 75.26 |
| Wet vent close-up | 4878 → 4881 | 74.94 → 68.71 | 75.05 → 68.65 |
| Snow | 5711 → 5713 | 72.50 → 70.95 | 71.74 → 71.01 |
| Garage | 1593 → 1596 | 43.84 → 43.55 | 43.67 → 43.45 |

## Side windows

The [Olympia Fire Station 4 apparatus bay](https://www.mortarr.com/photo/view/images/project_gallery_images/rice-fergus-miller-architecture-city-of-olympia-fire-station-4-modern-fire-tuck-bay-design-1/34314) provided interior context. The [aluminium sill profile](https://guttercentre.co.uk/aluminium-trims/10067-aluminium-window-cill-profile-x-3m-length.html) informed the outward slope and drip edge. The eight opening positions come from the game model. No reference textures were imported.

[Original left and revised right](../verification/fire-side-glass.jpg). The original exterior glass ended outside the solid timber walls. A visitor inside saw blank siding. Each new opening has a pair of opposed frosted faces, a central mullion, through-frame and a sloped sill. Warm light faces the street at night and cool daylight faces the garage. This is simulated diffusion across the existing opaque shell. The exhaust duct partly masks the view from the right bay. A trial with an overlapping lip left a broken highlight on the sill, so the final sill uses a continuous sloped top.

Bob inspected all 32 imported components at 188 triangles each. Godot checked winding, unit face normals and nonzero triangle area on the replacement. The eight assemblies use 608 full-detail triangles against 6,016 previously. Two groups per wall replace 32 individual renderers. The graphical driver test checks world-facing direction in station coordinates, pane depths and alignment. The visitor and vehicle routes remain unchanged.

Pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. The paused city used a 22 m far plane, daytime on the positive local X side and fixed midnight on the opposite side. Each view alternated original and revised windows in ABBA BAAB order with four settling and ten measured frames per block. The driver scenario ran on a different CPU set during part of this test. The isolated test used just the window assemblies under a fixed directional light with the corresponding glass night parameter, four settling and 100 measured frames per block, uncapped. The second pass reversed camera and variant order. Values are median block averages in milliseconds.

| Camera | City draws | City ms | Isolated ms | Reverse ms |
| --- | --- | --- | --- | --- |
| Street, day | 2467 → 2427 | 140.50 → 112.80 | 6.61 → 2.36 | 3.99 → 1.23 |
| Garage, day | 159 → 144 | 100.94 → 107.32 | 8.28 → 4.80 | 3.13 → 1.80 |
| Close, day | 1909 → 1897 | 143.41 → 136.84 | 6.66 → 2.46 | 9.18 → 2.07 |
| Street, night | 568 → 542 | 71.60 → 62.59 | 4.43 → 2.00 | 10.61 → 5.69 |
| Garage, night | 236 → 217 | 95.58 → 99.13 | 8.62 → 3.68 | 6.89 → 4.03 |
| Close, night | 358 → 356 | 71.23 → 69.59 | 4.03 → 1.38 | 7.43 → 2.99 |

Both isolated passes were faster in all six views. In the city the four outside views improved, while the two garage views took longer despite fewer draws. The original garage lacked visible side glass. The ladder and duct still partially obstruct these views. Timings vary between passes and establish no general city or Windows speedup.

The headless and graphical fire engine scenarios passed visitor access and manoeuvres for all three appliances. The building occlusion check passed for the unchanged wall layout. Detail and materials rise from 55 to 60 for the fitted interior frames, drainage profile and direction-dependent light. The provisional site score is now S65 D60 C70 M60 L60 I70, overall **60/100**. Roof drainage, the plain wall bases and simplified frame edges remain open.
