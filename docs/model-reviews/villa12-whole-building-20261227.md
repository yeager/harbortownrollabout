# Villa 12 whole-building audit, current main 4ed3b2f3

This is a read-only review of the playable city. Independent Scandinavian residential references are [Vaxholm municipality's Stegesund 1:149 building inventory, page 108](https://www.vaxholm.se/download/18.69a0eaa216d6ce0ef0e285d7/1569999218881/Kulturhistorisk_byggnadsinventering_-_Stegesund_2010.pdf#page=108), showing a red wooden house with white trim, pitched roof and porch, and [Skanska's Vilma elevation drawings, page 37](https://bostad.skanska.se/siteassets/a.-projekt/soder-om-allen/pdf/informationsbroschyr-kedjehus-vidar-och-vilma.pdf#page=37), used only for Scandinavian facade and roof composition context. Neither is claimed as the exact Villa 12 original. No private photograph was used or copied.

## Game-view evidence

The Villa 12 sheet pairs actual-city front/rear/side near/far day and night views, captured with pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The variant sheet compares the front of Villas 14, 16 and 18 in day and night. All are game captures, not copied references.

![Villa 12 front, rear and side in paired near/far day/night game views](../verification/villa12-whole-building-20261227.jpg)

![Villas 14, 16 and 18 in paired day/night game views](../verification/villa-variants-20261227.jpg)

Villa 12 at X=−405 is a single-storey red timber house with a steep dark gable roof, white verge/corner/window trim, blue-grey shutters, a small gabled porch, chimney, flower beds, driveway and parked car. The front reads clearly at close and ordinary street distances; porch lighting and window emission make it legible at night. The rear gable is nearly blank, with no rear door and little facade articulation. The left side has one window and vertical battens; the roof is a broad, visually flat dark plane with little shingle/seam response. The front proportions are plausible as a compact Swedish house, but the rear and roof keep the whole-building finish below the photo reference.

The other three villas are genuinely distinct in the current code and views: Villa 14 is yellow, two-storey, hipped-roofed with a balcony; Villa 16 is green, single-storey, with a mono-pitch metal roof, projecting bay and birdbath; Villa 18 is pale, two-storey, steep-gabled with horizontal laps and a wider porch. Their roof pitches, footprints, setbacks, paths, driveway surfaces and front details differ. This is a Villa **12** rating only; the other three need their own whole-building rear/side checks and scores.

## Provisional Villa 12 six-axis score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 70 | Compact red pitched-roof house and porch read well, but roof and rear mass are plain. |
| Modeled detail (D) | 55 | Door, shutters, trim, porch, chimney and side battens add detail; nearly blank rear lowers the whole-building result. |
| Color (C) | 75 | Red/white/dark-roof palette evokes the cited Swedish house class, with restrained yard colors. |
| Material response (M) | 45 | Walls use flat-color StandardMaterial3D; the roof shader changes color/roughness with snow but has no normal or tile texture. Day/night views remain stylized. |
| Likeness to cited house class (L) | 65 | Core red-house cues match the Vaxholm reference; rear, roof and porch construction are simpler. No exact real-world original is claimed. |
| In-game integration (I) | 70 | Street-facing path, driveway, seasonal displays, lit porch and parked car establish a home; the rear lot is sparse. |

**Provisional overall: 45/100** (lowest axis). Gap to the user's 99 target: 54. This is a conservative visual judgment, not measured geometric similarity; Villa 14/16/18 remain unscored.

## Pinned verification and limits

- `tests/suburban_villas.gd` passed on pinned Godot NG: four driveways, two free approaches, two solid parked cars, four door finishes, aligned three-step entrances and seasonal displays.
- `tests/winter_facade_lights.gd` passed: day/night and winter/summer lighting transitions, roof snow response and decoration visibility.

The doors are static per the existing [Villa door review](villa-door-20261220.md). The night captures are not a full winter/snow close review. No frame-rate change, native Windows performance or 99/100 claim is implied.

## Rear gable siding battens, 27 December 2026

On current main `74ca97d3`, the formerly blank Villa 12 rear elevation gained narrow red vertical timber battens that rise with the gable pitch. This continues the existing side-wall language rather than introducing a new finish. The independent [Vaxholm Stegesund inventory, page 108](https://www.vaxholm.se/download/18.69a0eaa216d6ce0ef0e285d7/1569999218881/Kulturhistorisk_byggnadsinventering_-_Stegesund_2010.pdf#page=108) remains the architectural class reference for red timber cladding and a pitched roof; it is not asserted to be this fictional house's exact original. No reference photograph was copied into the game or repository.

The 40 original side battens were emitted as separate box instances. They now occupy two facade-local meshes, one per side, while 24 rear battens occupy a third mesh. All three use the existing red siding finish; no shader, texture or collision envelope was added. The rear batten local AABB is x −5.8125…2.5125, y 0.28…5.664237, z −7.634…−7.600. Its frontmost edge meets the rear wall plane at z −7.600, the bottoms overlap the foundation, and a per-vertex pitch check kept the tops at least 0.02 m below the roof surface. Sampled rear walking points retained the same clear/blocked results as the baseline.

These are **integrated playable-city** rear-near captures on pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The scratch trial also compared matching front, rear and side near/far views in day, night and roof-snow winter conditions. The side battens, windows, front entrance and seasonal roof response remained visually coherent in those views.

![Villa 12 rear gable with timber battens by day](../verification/villa12-rear-battens-day-20261227.png)

![Villa 12 rear gable with timber battens at night](../verification/villa12-rear-battens-night-20261227.png)

![Villa 12 rear gable with timber battens and snow-covered roof](../verification/villa12-rear-battens-winter-20261227.png)

On the active source, `tests/suburban_villas.gd` and `tests/winter_facade_lights.gd` passed, including driveway, parked-car, entrance and seasonal checks. The fixed front-near daytime view submitted **74 fewer draws and 576 more primitives**. The side-near daytime view matched that difference; the rear-near active capture differed by 72 draws and 668 primitives because surrounding visibility varied between runs. Night views varied with visibility as well. These are render-counter observations, not guarded frame-time or Windows results. The rear wall reads less blank, but the broad roof, flat materials and wider site remain limiting, so the conservative whole-building rating stays **45/100** and the 99/100 goal remains open.

## Roof course relief, 27 December 2026

The two existing Villa 12 gable roof panel meshes now include shallow, upward-facing course ridges. They keep the same roof material, shader, mesh instances, collision and snow parameter; no new texture or pixel-shader operation was added. This is a restrained roof-row cue informed by [Benders' official Palema roof-tile product sheet](https://www.benders.se/globalassets/c4-assets/document/PB-SE-2026-TAK-Palema-2kupig-0200-HU.pdf), not a claim that the fictional villa has a measured Palema tile pattern. The source [Vaxholm building inventory](https://www.vaxholm.se/download/18.69a0eaa216d6ce0ef0e285d7/1569999218881/Kulturhistorisk_byggnadsinventering_-_Stegesund_2010.pdf#page=108) remains the independent red-house context. Neither external image was copied into the game or repository.

The following captures are from the **integrated playable city**, pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The scratch baseline and candidate used matching front, rear and side near/far cameras in day, night and snowy winter. An initial rectangular-rib pilot was rejected because its side faces made dark marks through winter snow; the integrated shallow profile keeps the snow-covered roof light.

![Villa 12 with shallow roof courses by day](../verification/villa12-roof-courses-day-20261227.png)

![Villa 12 with shallow roof courses at night](../verification/villa12-roof-courses-night-20261227.png)

![Villa 12 roof courses under winter snow](../verification/villa12-roof-courses-winter-20261227.png)

The two panel meshes gained 120 triangles in total. In the fixed front-near view, day draws/primitives stayed at **2724** draws and changed **612608 → 612848** primitives; the matched night view stayed at **950** draws and changed **382742 → 382922** primitives. The active `tests/suburban_villas.gd` and `tests/winter_facade_lights.gd` passed. These are local render counters, not a guarded FPS result or Windows performance result. The roof remains a stylized single-color material without individual tile geometry or PBR maps. The provisional Villa 12 rating remains **45/100** and the 99/100 goal stays open.

## Rear gable window, 27 December 2026

Villa 12 now has a small upper rear-gable window. The [Skanska Vilma elevation drawings, page 37](https://bostad.skanska.se/siteassets/a.-projekt/soder-om-allen/pdf/informationsbroschyr-kedjehus-vidar-och-vilma.pdf#page=37) provide independent context for gable fenestration on a compact Swedish house; this is an original game-scale arrangement, not a measured copy. The frame and sill are one batched mesh, and the pane reuses the villa's existing day/night window finish. Four rear battens are split around the window, retaining one rear-batten mesh. The upper placement avoids implying a walk-in rear door; the house collision and paths are unchanged.

![Integrated Villa 12 rear gable window in day, night and winter, with unchanged front](../verification/villa12-rear-gable-window-20261227.jpg)

Exact-main scratch and integrated playable-city captures paired front, rear and side near/far views by day, night and snowy winter with pinned Godot NG `26443087b` at 1280 × 800. The rear frame clears the adjacent battens by about 0.06 m vertically and sits more than 1 m below the roof plane at its outer edge. No roof intersection, floating trim or front/side regression was visible. `tests/suburban_villas.gd` and `tests/winter_facade_lights.gd` passed again on the integrated source with a fresh profile. Two new mesh owners and 120 source triangles yield **+4 draws / +240 submitted primitives** in the fixed front-near daytime view; the fixed front-near night view showed **+2 / +120**. A rear-near pair also changed unrelated culling, so those counters are not an FPS result. The whole-building score remains **45/100** pending a broader material and site improvement; the 99 target remains open.
