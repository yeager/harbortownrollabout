# Road grader dual mirrors · 26 December 2026

## Reference and change

The [official G930B series brochure, equipment table on page 26](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_22_20025743-c.pdf#page=26) lists left and right outside dual rear-view mirrors. Its [cab photographs on page 10](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_22_20025743-c.pdf#page=10) also show how the mirrors sit beside the large glazed cab. The game model remains a generic road grader without manufacturer marks.

The previous single plain box on each side became an upper and lower housing with separate mirror faces and a narrow lower stay. Bob 1.3.1 authored the two closed eight-corner housings in `tools/road_grader_mirrors.pipe`. Rebuild their GLB with `bob eval --strict tools/road_grader_mirrors.pipe --scene --out environment/road_grader_mirrors.glb`. Blender 5.3.1 reimported both named mesh nodes at their intended dimensions, each with 28 triangles. Godot loads these exact exported meshes into the existing cab. The supports, cab, driver, wheels, blades and contact surfaces retain their placement.

![Previous single mirror](../verification/road-grader-mirrors-before-20261226.png)

![Dual mirrors](../verification/road-grader-mirrors-after-20261226.png)

## Verification and limits

Pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` passed `road_grader_job`, `road_grader_steering`, `road_grader_coverage` and `road_grader_completion` with fresh absolute XDG profiles. Matched 960 × 540 AMD Linux OpenGL Compatibility previews were inspected from the front, both sides, rear and a cab close view. The mirror pair is distinct in the close view; the straight rear view is largely hidden by the engine hood.

The visible `Operator cab` after fixed-part batching changed from 13 meshes / 13 surfaces / 1,684 triangles to 14 / 14 / 1,844. The matched side view changed from 96 draws / 10,200 submitted primitives to 97 / 10,360; the other views also add exactly one draw and 160 primitives. A normal-city capture attempt failed in the private Wayland compositor with a protocol/cross-thread error, so the visual verdict is limited to the isolated, pinned-engine grader previews. No timed frame comparison, native Windows/macOS check or 99/100 likeness result is implied. The mirror faces are static metallic material, not working real-time reflections.
