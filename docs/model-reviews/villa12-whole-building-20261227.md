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
