# Road grader tandem wheel guards · 27 December 2026

The playable grader used a flat yellow bar across each rear wheel pair. The [official Volvo G930B series brochure, cover vehicle](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_22_20025743-c.pdf#page=1) supplied an independent reference for the tandem layout and curved bodywork above the tyres. The game guard is an original, generic approximation.

`tools/road_grader_tandem_guard.pipe` builds one shared closed guard with two shallow arches. The two instances replace the original rectangular guards and retain the same yellow finish, fixed-part batch and rear wheel centers. The guards sit above the tandem tyres and do not alter the wheels, suspension, steering, collision or blade mechanics. Rebuild with:

```sh
bob eval --strict tools/road_grader_tandem_guard.pipe --out environment/road_grader_tandem_guard.glb
```

Bob 1.3.1 strict evaluation reports one watertight 74-face part. A repeated build is byte-identical to the delivered GLB. Pinned Godot NG imports one surface, 148 triangles and a 0.32 × 0.35 × 2.60 m mesh AABB. Two original 12-triangle boxes become two instances of the 148-triangle mesh. The wheel arches remain visible at close distance without a separate material surface.

| Actual-city view | Before | After |
| --- | --- | --- |
| Side daylight | ![Before side daylight](../verification/road-grader-tandem-guard-control-side-day-20261227.png) | ![After side daylight](../verification/road-grader-tandem-guard-candidate-side-day-20261227.png) |
| Rear daylight | ![Before rear daylight](../verification/road-grader-tandem-guard-control-rear-day-20261227.png) | ![After rear daylight](../verification/road-grader-tandem-guard-candidate-rear-day-20261227.png) |
| Side night | ![Before side night](../verification/road-grader-tandem-guard-control-side-night-20261227.png) | ![After side night](../verification/road-grader-tandem-guard-candidate-side-night-20261227.png) |
| Rear night | ![Before rear night](../verification/road-grader-tandem-guard-control-rear-night-20261227.png) | ![After rear night](../verification/road-grader-tandem-guard-candidate-rear-night-20261227.png) |

## Verification and limits

Matched 1280×800 fixed-camera city views use current `main` baseline `dc24862b`, pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`, AMD OpenGL Compatibility and fresh absolute XDG profiles. Both guards retain wheel clearance in the inspected side and rear day/night poses. Side daylight retained 1,485 draws and increased submitted primitives 1,827,348 → 1,828,164; rear daylight retained 2,803 draws and increased 2,004,142 → 2,004,958. These isolated counters are not an FPS result.

Pinned `road_grader_job`, `road_grader_steering`, `road_grader_coverage` and `road_grader_completion` all passed after the final mesh. Whole-game Linux FPS, native Windows performance and a 99/100 model quality score remain unverified.
