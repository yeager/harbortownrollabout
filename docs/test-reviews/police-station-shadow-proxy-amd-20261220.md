# Police station imported-building shadow proxy feasibility — AMD X3D

An isolated `git archive` of current game main was imported and run with pinned Godot NG `a1e61e917` under fresh absolute XDG data/config/cache paths. The active game and engine trees were not edited. The cache-only diagnostic in `game/tools/station_frame_times.gd` kept the police yard and runtime details unchanged, disabled shadow casting only for the 148 imported building geometry instances under `Polisstationen/Polisstation`, and added one 13 × 9.4 × 9 m `BoxMesh` with `SHADOWS_ONLY` at local `(0, 4.7, 0)`. It took two baseline images, a proxy image and a restored image after eight completed draws at each phase, with rain particles hidden and simulated time stopped. All runs used the pinned Compatibility renderer, safe render thread, 960 × 600, fixed 75% 3D scale, 24 m sun shadows, 130 m view, adaptive graphics off, focused X11 and completed with exit 0. The near 220 m probe had otherwise similar graphics settings but is not used for a route comparison.

| Frozen view | Draws base → proxy → restored | Shadow primitives base → proxy | Changed RGB pixels / 576,000 | Difference bounds (x0,y0,x1,y1) |
| --- | ---: | ---: | ---: | --- |
| Bakery drive frame 150, existing forward camera | 13,301 → 13,153 → 13,301 | 735,050 → 723,708 | 233 | (1,169,257,258) |
| Station front, camera (-34,3.2,0) looking at (-34,4.5,-15) | 2,943 → 2,795 → 2,943 | 250,948 → 238,682 | 5,389 | (142,101,956,551) |
| Station side, camera (-17,3.2,-15), same target | 1,355 → 1,175 → 1,355 | 291,985 → 277,761 | 11 | (955,447,960,450) |
| Station rear, camera (-34,3.2,-32), same target | 14,811 → 14,663 → 14,811 | 161,680 → 149,426 | **58,132** | (0,94,759,489) |

Both baseline images were pixel-identical and the restored image matched the baseline in every view. The side view's 180-draw difference exceeds 148 due to shadow-map/culling interactions; therefore draw deltas are not guaranteed additive. Visible-primitive counts were unchanged within each view. Rear image changes cover much of the facade and yard/vehicle shadows; this fails the visual parity gate. The simple box proxy is rejected before timing ABBA. Draw savings are diagnostic submissions, **not an FPS result**. No product change, engine change, commit or push was made. This local Linux test establishes no Windows performance.

Evidence: `near130.log`, `front.log`, `side.log`, `rear.log` and the respective image folders beside this report. Cache-only script: `game/tools/station_frame_times.gd`. The first 220 m exploratory view is `near.log` / `near/` (15,380 → 15,232 draws, 330 changed pixels), but it has a different camera and view range and is excluded from the comparable table.
