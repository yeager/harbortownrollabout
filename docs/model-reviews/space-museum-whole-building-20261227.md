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
