# Road grader windshield wipers · 27 December 2026

The playable grader's broad front glazing had no exterior cleaning detail. The [official Volvo G930B series brochure, cab photographs on page 10](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_22_20025743-c.pdf#page=10) supplied an independent reference for the glazed cab and operator sightline. The game machine remains a generic, stylised grader; the paired low-profile wipers are original geometry, not an exact reproduction of the brochure machine.

Bob 1.3.1 builds two compact rubber blades, arms and mounts in `tools/road_grader_wipers.pipe`. The cab builder imports their shared mesh at the lower front glass and gives it the existing dark finish. Its fixed opaque-part batch includes the wipers, while the source node remains inspectable. The windshield, divider, steering wheel, operator, collision, boarding point and blade mechanics are unchanged. Rebuild with:

```sh
bob eval --strict tools/road_grader_wipers.pipe --out environment/road_grader_wipers.glb
```

The strict Bob result has one part, 48 polygon faces, two watertight connected pieces and a 1.415 m total width. Rebuilding produces a byte-identical GLB. Pinned Godot NG imports one mesh, one material surface and 120 triangles. The small arms sit against the lower glass rather than covering the operator's face.

| View | Before | After |
| --- | --- | --- |
| Front daylight | ![Before, front daylight](../verification/road-grader-wipers-control-front-day-20261227.png) | ![After, front daylight](../verification/road-grader-wipers-candidate-front-day-20261227.png) |
| Oblique daylight | ![Before, oblique daylight](../verification/road-grader-wipers-control-oblique-day-20261227.png) | ![After, oblique daylight](../verification/road-grader-wipers-candidate-oblique-day-20261227.png) |
| Front night | ![Before, front night](../verification/road-grader-wipers-control-front-night-20261227.png) | ![After, front night](../verification/road-grader-wipers-candidate-front-night-20261227.png) |
| Distant daylight | ![Before, distant daylight](../verification/road-grader-wipers-control-far-day-20261227.png) | ![After, distant daylight](../verification/road-grader-wipers-candidate-far-day-20261227.png) |

## Verification and limits

Matched fixed-camera actual-city AMD Linux views were captured from the active `main` baseline `843180f2`, before and after the edit, using pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`. Front, oblique and distant views at day and night were inspected; the operator, wheel and front glass remain visible, and the wipers do not reappear as an oversized opaque LOD slab. The four pinned tests `road_grader_job`, `road_grader_steering`, `road_grader_coverage` and `road_grader_completion` pass with a fresh absolute XDG profile after the final mesh revision.

Matched front daylight stayed at 220 draws and rose from 50,386 to 50,746 submitted primitives; oblique daylight stayed at 493 draws and rose from 84,850 to 85,210. Distant daylight stayed at 272 draws and rose from 47,612 to 47,852. These are isolated view counters, not a frame-time result. Whole-game Linux FPS, native Windows performance and a 99/100 likeness score remain unverified.
