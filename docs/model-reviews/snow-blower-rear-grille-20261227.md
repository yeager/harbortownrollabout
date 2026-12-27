# Snow blower rear cooling grille · 27 December 2026

The playable snow blower's rear engine opening was a featureless dark rectangle in actual-city views. The [official ZAUGG Rolba 500 product page](https://www.zaugg.swiss/products/rolba/500) describes the engine bonnet and maintenance access and supplies an independent vehicle reference. The game's open cooling grille is a generic original detail, not a copy of a specific manufacturer panel.

Bob 1.3.1 now builds a single graphite grille mesh with a perimeter and seven shallow slats in `tools/snow_blower_rear_grille.pipe`. It replaces the existing solid rectangle at the same rear mounting point. The orange engine housing is visible between slats. The width and height, bumper, tail lamps, engine cover, collision and snow-clearing behavior are unchanged; the modeled slats increase depth behind the opening. Rebuild with:

```sh
bob eval --strict tools/snow_blower_rear_grille.pipe --out environment/snow_blower_rear_grille.glb
```

Strict Bob evaluation reports one watertight 176-face part; a repeated build is byte-identical. Pinned Godot NG imports one material surface, 252 triangles and a 1.32 × 0.65 × 0.143 m AABB. The previous box used one surface and 12 triangles. The fixed-part batch still keeps the grille within the existing graphite finish.

| Actual-city view | Before | After |
| --- | --- | --- |
| Rear daylight | ![Before rear daylight](../verification/snow-blower-rear-grille-control-rear-day-20261227.png) | ![After rear daylight](../verification/snow-blower-rear-grille-candidate-rear-day-20261227.png) |
| Oblique daylight | ![Before oblique daylight](../verification/snow-blower-rear-grille-control-oblique-day-20261227.png) | ![After oblique daylight](../verification/snow-blower-rear-grille-candidate-oblique-day-20261227.png) |
| Rear night | ![Before rear night](../verification/snow-blower-rear-grille-control-rear-night-20261227.png) | ![After rear night](../verification/snow-blower-rear-grille-candidate-rear-night-20261227.png) |
| Oblique night | ![Before oblique night](../verification/snow-blower-rear-grille-control-oblique-night-20261227.png) | ![After oblique night](../verification/snow-blower-rear-grille-candidate-oblique-night-20261227.png) |

## Verification and limits

Matched 1280×800 fixed-camera city views used current `main` baseline `2ede4de4`, pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`, AMD OpenGL Compatibility and fresh absolute XDG profiles. The slats remain visible from rear and oblique directions by day and night. Rear daylight held 687 draws and changed from 266,602 to 267,082 submitted primitives; rear night held 571 draws and changed from 221,166 to 221,646. These isolated counters are not an FPS result.

Pinned `snow_blower_job` cleared both runs, resumed partial progress and paid once per run; `steering_rake` also passed. Whole-game Linux FPS, native Windows performance and a 99/100 likeness score remain unverified.
