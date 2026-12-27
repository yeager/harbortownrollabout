# Road grader rear cab window · 27 December 2026

The playable generic road grader had a solid painted rear cab bulkhead, concealing the operator and making the enclosure look like a box. The [official Volvo G930B series brochure, cab photographs on page 10](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_22_20025743-c.pdf#page=10) shows a glazed grader cab with large framed windows. The game retains its original generic shape and no manufacturer mark.

Bob 1.3.1 forms a closed, round-cornered painted rear frame with a 1.45 × 1.08 m opening. The existing rear bulkhead mesh receives that frame before the grader's fixed-part batching and native LOD generation. A single pane uses the cab's existing transparent glazing material. The outer 1.78 × 1.67 × 0.08 m bulkhead envelope, roof, pillars, operator seat, steering wheel, side glazing, collision and boarding positions remain unchanged. `tools/road_grader_rear_frame.pipe` is the editable source:

```sh
bob eval --strict tools/road_grader_rear_frame.pipe --out environment/road_grader_rear_frame.glb
```

Strict Bob evaluation reports a valid closed frame with one through-opening; the rebuilt GLB is byte-identical to the delivered asset. Blender 5.3.1 imports one 72-triangle frame mesh. The replacement adds one 12-triangle transparent pane; the original box had 12 triangles. The model's opaque parts remain batched while the new pane adds one visible surface/draw.

![Original rear daylight](../verification/road-grader-rear-cab-control-rear-day-20261227.png)
![Glazed rear daylight](../verification/road-grader-rear-cab-candidate-rear-day-20261227.png)
![Original oblique daylight](../verification/road-grader-rear-cab-control-oblique-day-20261227.png)
![Glazed oblique daylight](../verification/road-grader-rear-cab-candidate-oblique-day-20261227.png)
![Original rear night](../verification/road-grader-rear-cab-control-rear-night-20261227.png)
![Glazed rear night](../verification/road-grader-rear-cab-candidate-rear-night-20261227.png)
![Original distant daylight](../verification/road-grader-rear-cab-control-far-day-20261227.png)
![Glazed distant daylight](../verification/road-grader-rear-cab-candidate-far-day-20261227.png)
![Original distant night](../verification/road-grader-rear-cab-control-far-night-20261227.png)
![Glazed distant night](../verification/road-grader-rear-cab-candidate-far-night-20261227.png)

## Verification and limits

The isolated source copy used exact active `main` revision `e02341a9`. Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` imported the GLB and passed `tests/road_grader_job.gd`, `tests/road_grader_steering.gd`, `tests/road_grader_coverage.gd` and `tests/road_grader_completion.gd` with fresh XDG profiles. These cover boarding, steering-wheel hand contact, machine pose/collision, soil/sand/snow grading, and checkpoint completion. Matching actual-city AMD Linux day/night rear, oblique and distant views show the operator and cab structure through the opening. The distant LOD does not restore the old opaque wall.

At the same camera positions the isolated viewport changed by exactly **one draw call** and **144 submitted primitives** in the close rear/oblique and distant daylight views; distant night added one draw and 72 primitives after LOD. The first runtime-only preview appeared opaque because cached anonymous LOD proxy nodes still contained the old batch. Rebuilding the model from source before LOD generation resolved that issue. These single-frame counters are not an FPS measurement, and Linux does not establish Windows performance or 99/100 likeness.
