# Road grader instrument pedestal · 27 December 2026

The playable grader cab had a seat and steering wheel but little equipment below them. The [official Volvo G930B series brochure, cab page 10](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_22_20025743-c.pdf#page=10) describes an adjustable pedestal centered in front of the operator, short-stroke controls, a familiar steering wheel and clear sightlines. This game addition is an original generic approximation, not a branded or dimensionally exact cab.

Bob 1.3.1 now builds a small rounded console with an integral support stem in `tools/road_grader_console.pipe`. A muted instrument insert sits on its operator-facing side. The console is mounted below the existing wheel and above the cab floor, behind the lower windshield; it does not move the wheel, seat, operator, hands or gameplay collision. The opaque fixed-part batch includes both console finishes without adding an isolated draw. Rebuild with:

```sh
bob eval --strict tools/road_grader_console.pipe --out environment/road_grader_console.glb
```

Strict Bob evaluation reports one watertight 98-face part. A repeated build is byte-identical to the delivered GLB. Pinned Godot NG imports one console mesh with one material surface and 220 triangles. The small inset is built by the cab code from its existing steel finish.

| View | Before | After |
| --- | --- | --- |
| Front daylight | ![Before, front daylight](../verification/road-grader-console-control-front-day-20261227.png) | ![After, front daylight](../verification/road-grader-console-candidate-front-day-20261227.png) |
| Oblique daylight | ![Before, oblique daylight](../verification/road-grader-console-control-oblique-day-20261227.png) | ![After, oblique daylight](../verification/road-grader-console-candidate-oblique-day-20261227.png) |
| Front night | ![Before, front night](../verification/road-grader-console-control-front-night-20261227.png) | ![After, front night](../verification/road-grader-console-candidate-front-night-20261227.png) |
| Distant daylight | ![Before, distant daylight](../verification/road-grader-console-control-far-day-20261227.png) | ![After, distant daylight](../verification/road-grader-console-candidate-far-day-20261227.png) |

Additional candidate close views: [day](../verification/road-grader-console-close-day-20261227.png) and [night](../verification/road-grader-console-close-night-20261227.png). These inspect the operator's wheel and hands but are not paired baseline comparisons.

## Verification and limits

Matched fixed-camera actual-city AMD Linux views began on active `main` revision `45b43538`. Front, oblique and distant views at day and night were captured with pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`. The operator and windshield remain visible; the new console is low enough to leave the wheel and palms clear. `road_grader_job`, `road_grader_steering`, `road_grader_coverage` and `road_grader_completion` all pass with a fresh absolute XDG profile after the final model build.

Matched front daylight remained at 220 draws, with submitted primitives 50,746 → 51,430. Oblique daylight remained at 493 draws, 85,210 → 85,906 primitives. Distant daylight remained at 272 draws, 47,852 → 48,316 primitives. These counters do not establish a frame-time change. Whole-game Linux FPS, native Windows performance and a 99/100 likeness score remain unverified.
