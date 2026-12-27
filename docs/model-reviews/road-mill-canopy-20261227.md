# Road milling machine canopy · 27 December 2026

The playable milling machine used a perfectly square, thin white box over its operator. The [official Wirtgen W 100 Fi / W 120 Fi / W 130 Fi brochure, cover](https://www.wirtgen-group.com/binary/full/o191933v77_W_brochuredatasheet_W100FiW130Fi_1121_V3_EN.pdf#page=1) and [operator comfort page](https://www.wirtgen-group.com/binary/full/o235635v77_W_brochuredatasheet_W100FiW130Fi_USA_0922_V2_US.pdf#page=6) show a formed overhead protective canopy, an open operator platform and controls below it. This game machine remains an original generic design, not a dimensional copy.

Bob 1.3.1 now forms rounded canopy corners and a shallow rolled rim within the original 2.26 × 1.88 × 0.13 m envelope. The existing white enamel, position, beacons, front work lamps, canopy supports, operator, conveyor and collision remain in place. `tools/road_mill_canopy.pipe` is the editable source:

```sh
bob eval --strict tools/road_mill_canopy.pipe --out environment/road_mill_canopy.glb
```

Strict Bob evaluation reports one watertight 82-face part; a repeated build is byte-identical. Pinned Godot NG imports one mesh, one material surface and 196 triangles, versus the previous box's one surface and 12 triangles. The segment count was reduced after a first trial to keep the visual benefit while limiting the increase to 184 source triangles.

| View | Before | After |
| --- | --- | --- |
| Side daylight | ![Before, side daylight](../verification/road-mill-canopy-control-side-day-20261227.png) | ![After, side daylight](../verification/road-mill-canopy-candidate-side-day-20261227.png) |
| Top daylight | ![Before, top daylight](../verification/road-mill-canopy-control-top-day-20261227.png) | ![After, top daylight](../verification/road-mill-canopy-candidate-top-day-20261227.png) |
| Rear daylight | ![Before, rear daylight](../verification/road-mill-canopy-control-rear-day-20261227.png) | ![After, rear daylight](../verification/road-mill-canopy-candidate-rear-day-20261227.png) |
| Side night | ![Before, side night](../verification/road-mill-canopy-control-side-night-20261227.png) | ![After, side night](../verification/road-mill-canopy-candidate-side-night-20261227.png) |
| Rear night | ![Before, rear night](../verification/road-mill-canopy-control-rear-night-20261227.png) | ![After, rear night](../verification/road-mill-canopy-candidate-rear-night-20261227.png) |

## Verification and limits

Matched fixed-pose actual-city AMD Linux views were captured from current `main` baseline `ee5568a3`, before and after the edit, with pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`. Side, top and rear day/night views show rounded corners, no lost beacon or support, and no operator/conveyor overlap. `tests/road_milling_resume.gd` completes the eight-metre milling, loading, resurfacing, rolling, marking and checkpoint cycle; `tests/steering_rake.gd` also passes. Both used fresh absolute XDG directories after the final asset build.

The matched side daylight capture remained at 11,620 draws, with submitted primitives 1,403,379 → 1,403,931. The top daylight capture remained at 5,025 draws, 681,687 → 682,239 primitives. City streaming and other scene work dominate these counters; they are not a frame-time benchmark. Whole-game Linux FPS, native Windows performance and a 99/100 likeness score remain unverified.
