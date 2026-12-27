# Core school whole-site audit, current main b8a54622

This bounded audit scores the single imported school and its code-built courtyard in the playable city. Independent architectural context comes from [C.F. Møller Architects' Tiunda School in Uppsala](https://www.cfmoller.com/p/New-Tiunda-School-i3273.html), whose robust facade and schoolyard are deliberately welcoming, and [AIX's Rudboda School in Lidingö](https://www.aix.se/en/project/rudboda-school/), whose facade and setting give a distinct school identity. Neither is asserted to be this fictional model's exact original. No external images were copied.

## Game-view evidence

The sheet contains game-only front, rear, side and courtyard near/far views, paired by day and night. Captures used current main, pinned Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. The ordinary rear and side camera positions are obstructed by the neighboring apartment buildings; the elevated `rear_gap_high` pair reveals the school rear roof and window composition, while the obstructed pairs document a real visibility limit. They do not prove every side surface at street level.

![School front, rear, side and courtyard in paired near and far day and night city views, with apartment occlusions shown](../verification/school-whole-building-20261227.jpg)

The front has several green copper-like roof volumes, a large clock, regular framed windows, downpipes, entrance canopy and a full paved forecourt. The school name and street pickup sign remain legible at the sampled views; the entrance light provides a clear night focal point. The rear visible from the high gap repeats the windows, stepped roof and downpipes but has no comparable entrance or outdoor use. The courtyard is a broad paved pickup space with little play or seating detail. Tall neighboring apartments visually crowd the school and restrict ordinary rear/side views. Compared with the cited schools, the building offers a recognizable school face but a simpler public realm and material treatment.

The delivered [`school.glb`](../../environment/school.glb) has one mesh with 18 primitives/materials, no image textures, normal maps or metallic-roughness maps. All 18 delivered materials use roughness factor 0.5. [`main.gd`](../../scripts/main.gd) adds the school name, clock, entrance soffit/light, taxi pickup sign and paved courtyard. The paving is a separate procedural finish. These material and geometry facts do not establish frame time or native Windows appearance.

## Provisional six-axis site score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette/proportions (S) | 70 | Distinct roof volumes and clock make a clear school front; neighboring blocks dwarf the low building. |
| Modeled detail (D) | 65 | Windows, roof seams, downpipes, clock, canopy and trim enrich front and rear; courtyard and hidden sides have less. |
| Color (C) | 70 | Pale plaster, green roof and red joinery form a coherent identity. |
| Material response (M) | 40 | Delivered materials all share one roughness value and have no PBR image/normal maps; the roof and plaster read stylized despite modeled seams and separate paving. |
| Likeness to cited school class (L) | 60 | Clear educational entrance and forecourt cues; the cited schoolyards and facade depth are more developed. |
| In-game integration (I) | 60 | Address, entrance light, clock and taxi pickup connect the site to play; courtyard use is sparse and adjacent blocks obscure much of the rear and sides. |

**Provisional overall: 40/100** (lowest axis). The gap to the user's 99 target remains 59. This is a conservative visual judgment, not measured similarity to a real school. Full side review needs a viewpoint or controlled scene inspection that does not confuse neighboring buildings with the school.

## Pinned verification and limits

`tests/street_addresses.gd` passed on pinned Godot NG, including school address-plaque placement and 76 unique property addresses. `tests/weather_transition.gd` passed, including day-cycle school clock hands and broader seasonal/day-night transitions. These tests do not establish an interior school route or playground function. The original audit made no active source or frame-rate change; Linux captures do not establish Windows performance.

## Courtyard waiting benches, main `67615eb4` follow-up

The paved pickup courtyard now has two timber-and-steel waiting benches, reusing the existing [`arcade_bench.glb`](../../environment/arcade_bench.glb) geometry in one two-instance MultiMesh. Their placement and material are informed by the public Tiunda and Rudboda school references above, without treating either building as an exact replica. The benches flank the school entrance, face the pickup area, and use two static box colliders. They do not alter the imported school GLB or the provisional 40/100 whole-site score; broader courtyard use, material response, and the 99/100 goal remain open.

Actual-city [day](../verification/school-courtyard-benches-day-20261227.png), [night](../verification/school-courtyard-benches-night-20261227.png), [snowy winter](../verification/school-courtyard-benches-winter-20261227.png), and [close seat](../verification/school-courtyard-bench-close-20261227.png) captures use pinned Godot NG `26443087b` at 1280 × 800. The legs meet the paving at y=-0.03; the benches remain visible under winter snow and leave the entrance signage and pickup signs clear. In a headless walking probe, both bench centers block the player, points 1.4 m to either side clear, and the central path at x=136 clears from the curb through z=12.5. The pre-existing school building bound blocks z=13.0; this change does not make the interior walkable.

Same-process fixed-camera hide/show captures observed +4 draws and +544 primitives where both benches and shadows were visible. Other poses ranged +2 to +6 draws because visibility and culling varied. This is draw ownership, not a measured frame-time or Windows performance result. On the active source, `tests/street_addresses.gd`, `tests/weather_transition.gd`, and the focused walking/collider probe passed with fresh XDG paths. The original owner and reference photos were not used or copied.
