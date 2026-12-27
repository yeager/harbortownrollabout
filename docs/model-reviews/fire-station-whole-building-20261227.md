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

![Old finish on the left and painted boards on the right, rear and approach by day and night](../verification/fire-station-siding.jpg)

Provisional axes S 65, D 50, C 70, M 45, L 60, I 70. Overall **45/100**, previously 35. The walls now show board relief and a contrasting base. The night highlight on the side is much weaker. The empty rear elevation, tower grain pattern, plain roof and lack of physical board edges still limit the result.

Godot NG 26443087b on Linux, Compatibility llvmpipe 900 × 720, fire engine selected. Paused scene, camera offsets (13,6,16) and (13,4,-12) from station center aimed at offsets (1,4,5) and (1,4,-4). Switched the same four materials in original/new/new/original order. Three settling frames then six measured per block.

| View | Original ms/frame | Revised ms/frame | Draws for either |
| --- | ---: | ---: | ---: |
| Day rear | 234.20 | 223.68 | 31,787 |
| Day approach | 229.25 | 221.70 | 32,709 |
| Night rear | 218.82 | 211.11 | 25,721 |
| Night approach | 191.51 | 190.86 | 23,688 |

Separate launches had mixed timing. The short paired run shows no draw increase. Hardware GPU, moving camera and Windows performance remain unverified. Both fire_engine_driver and building_occlusion passed, including the new check that all four shell sections use one finish.
