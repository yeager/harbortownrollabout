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

## Second resident: delivered mesh review

Tripo job `85780dc2-01cb-40a7-83f9-9a2a3707c4b7` was generated from a separate fictional adult prompt and retopologized with the same Smart Mesh settings. Studio reported 13,882 quad faces and 12,343 vertices. Both the unrigged and Mixamo-rigged 2K GLBs import in Blender 5.3.1 and pinned Godot NG on AMD Vulkan. The delivered base mesh has 24,472 triangles, one material/surface/draw, three 2K PBR textures and 65 bones; all 14,487 imported Blender vertices carry weights. Pinned Godot displayed 12,236 primitives at the 2 m inspection camera through automatic import LOD, so that draw is not a full-resolution city-cost measurement.

This model has a cleaner knee silhouette than the first one. Bent-leg and seated-like static poses show no detached knee spikes or new visible holes. The mesh still has 24 open edges in the knee band, one zero-area triangle and 25 overused edges globally. A gray rear-hair patch seen in Blender Workbench did not reproduce in pinned Godot Vulkan; it disappeared when Workbench specular highlights were disabled, and disconnecting the normal map left that diagnostic image unchanged. The source albedo texels there are dark. Godot instead shows conspicuously white highlights on the upper curls. Extreme close hand review shows four separate fingers and a thumb with three weighted joints per finger. Front foreshortening made them appear merged; rounded fingertips and weak knuckle anatomy remain. A trial finger grip did not reveal holes, but steering contact is untested. These quality gaps and missing gait/city checks keep it outside the game.

A local metallic/roughness texture pilot reduced saturated highlights in a matched pinned-Godot rear-head crop from 227 to 51 pixels while preserving one draw and the 24,472-triangle base. At full-image scale the upper curls still looked too white. That candidate stays in scratch; the delivered GLB above is unchanged. The Workbench ablation provides no reason to repaint dark albedo or remove the normal map.

## Acceptance status

The pilot does not meet the requested near-perfect model quality. The first resident's detached Mixamo gait adapter reduces analytic planted-ankle fore-aft slide during the main stance interval from about 153 mm to less than 0.001 mm, but that bone probe does not establish mesh contact. A subsequent 24-second pinned-Godot AMD Vulkan route sampled CPU-skinned shoe-sole vertices through 15 seconds of walking, a three-second 180° turn and six seconds back. The first planted shoe slid 0.261 m during startup; three later planted steps slid 0.0356–0.0364 m. Planted sole height was about −2.35 to +6.56 mm relative to the fixture floor. A focused startup compensation reduced first-stance slide to 0.0235 m and the worst of all 50 measured stance segments to 0.0372 m, with unchanged floor range. That candidate puts the visible model about 0.33 m behind the actor origin while walking, which risks collision and interaction alignment. Arms and knee motion remain stiff and the stepping-in-place turn is awkward. No city NPC was added. Remaining gates: preserve foot planting while restoring actor alignment, add a planted turn, repair shin seams, refine the second resident's curl highlights and close hand anatomy, validate sustained walk/turn/seat and steering deformation, confirm contact shadows and day/night/winter appearance, and run memory-guarded matched fixed-paint city graphics/frame-cost comparisons before adding any Tripo person. Linux results cannot establish Windows performance.
