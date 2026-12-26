# Tripo resident pilot — 2026-12-26

## Scope and provenance

The two fictional adult residents were generated from original text prompts in the user's private Tripo Pro workspace. No real-person photograph was uploaded or copied into the game. The first is a blonde woman with a teal jacket; the second is a dark-haired man in an ordinary sweater and trousers. This is an isolated asset study. Neither person is included in the running game or a release.

Independent visual references used for proportions, stance, clothing and deformation review:

- [Standing figure pose](https://commons.wikimedia.org/wiki/File:Jookpub_pose_reference_-_Standing_136.jpg)
- [Seated figure pose](https://commons.wikimedia.org/wiki/File:Jookpub_pose_reference_-_Sitting_032.jpg)
- [Sweater and jeans on a standing person](https://commons.wikimedia.org/wiki/File:Man_wearing_sunglasses_and_a_black_coat_stands_by_a_stone_building_entrance.jpg)

Tripo's current [terms](https://www.tripo3d.ai/terms) were consulted for the paid/private output. These external images are review references only; no source pixels enter the assets.

## First resident: measured asset results

Tripo job `c51b618f-5c2c-4f03-8a91-b7e00955ca39` produced an H3.5 T-pose model. Smart Mesh P2.0 retopology yielded 12,840 quad faces. The Mixamo export has 65 bones, one mesh material/surface, three 2K PBR textures and 23,443 triangles. Blender 5.3.1 found eight detached knee/shin fragments. An isolated repair removed their 43 triangles from both unrigged and rigged GLBs without changing the retained rig weights, image payloads or material. Front, side, rear, bent-knee and seated-like views show the spikes gone; lower-leg seams remain. The repaired 65-bone GLB imports and renders with pinned Godot NG `26443087b` on AMD Vulkan in one draw at 23,400 triangles. This is an isolated fixture, not a city frame-rate measurement.

A Blender middle-distance pilot reduces the repaired mesh to 4,211 triangles and all three PBR maps to 1024². Pinned Godot imports/renders it in one draw at 4,211 primitives. Close views show facial and jacket faceting; it is unrigged and unsuitable for close character use.

The original procedural person contract in `scripts/main.gd::_make_walker` and `characters/walking_gait.gd` depends on named jacket, trouser, limb and hand nodes. Mission and ferry code also use that gait. A direct replacement would break existing actors. A separate ambient-resident adapter is required, with locomotion, turning, foot contact and distance LOD checked in the city.

## Acceptance status

The pilot does not meet the requested near-perfect model quality. Remaining gates: repair shin seams, validate sustained walk/turn/seat and steering deformation, confirm contact shadows and day/night/winter appearance, and run memory-guarded matched fixed-paint city graphics/frame-cost comparisons before adding any Tripo person. Linux results cannot establish Windows performance. The second resident's retopology and rigging remain under review.
