# Road milling machine engine enclosure · 27 December 2026

The playable road milling machine's engine enclosure was an unshaped rectangular box. The official [Wirtgen W 100 Fi / W 120 Fi / W 130 Fi brochure, cover](https://www.wirtgen-group.com/binary/full/o191933v77_W_brochuredatasheet_W100FiW130Fi_1121_V3_EN.pdf#page=1) shows a formed rear engine housing with sloped upper shoulders and a rounded front profile. The game machine remains an original stylised design, not a branded or dimensional replica.

Bob 1.3.1 now lofts a single closed white housing with a rising crown and rounded front/rear shoulder. The replacement keeps the original 2.27 × 1.18 × 2.55 m envelope, position and white enamel; the six side vents, operator station, canopy, tracks and conveyor stay in place. `tools/road_mill_engine_housing.pipe` is the editable source:

```sh
bob eval --strict tools/road_mill_engine_housing.pipe --out environment/road_mill_engine_housing.glb
```

Strict Bob evaluation reports one valid closed part, 57 polygon faces and the intended local bounds. The imported GLB has one mesh, one surface and 128 triangles, versus one mesh, one surface and 12 triangles for the replaced box. The change therefore adds 116 source triangles without adding a mesh surface. The side vents remain against the vertical panel below the new shoulder; the crown remains within the old height limit.

![Original side in daylight](../verification/road-mill-enclosure-control-side-day-20261227.png)
![Formed side in daylight](../verification/road-mill-enclosure-candidate-side-day-20261227.png)
![Original rear in daylight](../verification/road-mill-enclosure-control-rear-day-20261227.png)
![Formed rear in daylight](../verification/road-mill-enclosure-candidate-rear-day-20261227.png)
![Original side at night](../verification/road-mill-enclosure-control-side-night-20261227.png)
![Formed side at night](../verification/road-mill-enclosure-candidate-side-night-20261227.png)
![Original rear at night](../verification/road-mill-enclosure-control-rear-night-20261227.png)
![Formed rear at night](../verification/road-mill-enclosure-candidate-rear-night-20261227.png)

## Verification and limits

The trial started from `main` revision `96d3c5c9`; while it ran, the parent integrated unrelated documentation at `6de63bf3`. Matched, fixed-pose actual-city AMD Linux views show a clearer formed silhouette in day and night lighting, without visible interference with the vents, operator or conveyor. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the model and passed `tests/road_milling_resume.gd` and `tests/steering_rake.gd` with fresh XDG data. The city-wide render counters changed with streaming between captures and are unsuitable for an FPS conclusion. Whole-game frame time, Windows performance and a 99/100 likeness score remain unmeasured.
