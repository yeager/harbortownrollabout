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

## School surface revision

[Stockholm's Ellen Key school](https://grundskola.stockholm/hitta-grundskola/grundskola/ellen-key-skolan) provided a [winter courtyard reference](https://grundskola.stockholm/optimized/serviceunitspage/filer/hitta/1266a64a-a679-4f55-a272-7939b632fa16.jpg) for the value contrast between warm plaster, darker stonework and painted joinery. The clock, roof profile and green patina remain those of the game school.

The imported model keeps its original materials. Instance overrides separate the response of all 18 surfaces by authored name. The plinth is darker, the plaster more diffuse and the windows smoother with zero metallic response. Oxidized copper has a lower metallic fraction than the exposed seams. The window openings still lack interior depth and the roof has no fine-scale weathering. Provisional scores S 70, D 65, C 70, M 45, L 60, I 60. The weakest axis rises from 40 to **45/100**.

![Original and revised finishes in the courtyard in daylight and cycle mode](../verification/school-finishes.jpg)

Each camera switched the same mesh between original, revised, revised and original finishes. Three settling frames and six recorded frames per block on pinned Godot NG 26443087b with Linux software OpenGL at 900 × 720. Camera positions relative to (136,0,17) were (2,7,-21) and (-7,2,-9), aimed at offsets (0,4,-3) and (-4,3,-3). Left column shows the original.

| Camera | Original ms/frame | Revised ms/frame | Draws for either |
| --- | ---: | ---: | ---: |
| Day wide | 65.23 | 64.75 | 3159 |
| Day near | 60.69 | 60.87 | 1094 |
| Cycle wide | 61.64 | 62.91 | 2585 |
| Cycle near | 61.33 | 62.69 | 639 |

Rejected triplanar texture detail after all four views took longer. A second trial using the model's own UVs for normal and roughness sampling cost about 7% in close views. The retained scalar settings leave the number of texture samples unchanged. Night frame times in this small sample still rose about 2%. No hardware or Windows performance conclusion.

The school_finishes test checks the delivered surface names, material separation and selected optical properties. Street addresses, localized world signs and the six-stop bus route passed.

## Classroom glazing

The [Ellen Key courtyard photograph](https://grundskola.stockholm/optimized/serviceunitspage/filer/hitta/1266a64a-a679-4f55-a272-7939b632fa16.jpg) informed the daylight contrast between glass, frames and plaster. The blind heights and evening lighting pattern are artistic choices. The shader uses the existing pane geometry and three measured sill levels. It fades selected rooms and the entrance with the city night factor. The gradient suggests sky brightness without a reflection pass. The first trial made panes almost black in Compatibility, so the final shader uses colour-managed tints.

![Earlier glazing on the left and updated panes on the right, daylight then forced midnight](../verification/school-classrooms.jpg)

The dial now uses one group for all 60 marks. The two hands still rotate independently. The finish test checks 18 material assignments and the glass height assumptions. The graphical weather test checks all tick widths and directions, both hands and the glass night factor over five phases.

The paired run in the paused city used pinned Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760. A restored the earlier dial and scalar glass, B used the revised ones. Each block settled for six frames and timed fourteen. Earlier labels on the prior finish trial have been corrected to cycle mode. The new midnight captures use forced night.

| Camera | Draws A → B | ms/frame A1, B1, B2, A2 |
|---|---|---|
| Day wide | 3133 → 3109 | 75.51, 71.24, 70.82, 69.99 |
| Day near | 1094 → 1070 | 62.62, 62.75, 63.30, 65.10 |
| Midnight wide | 2585 → 2561 | 65.24, 64.63, 68.92, 65.98 |
| Midnight near | 654 → 628 | 68.65, 66.81, 66.85, 68.70 |

All four controls matched independent pre-edit captures pixel for pixel. Only the close midnight camera improved in both orders. The other timings were mixed. This does not establish a general GPU or Windows speedup. The provisional material score rises from 45 to 50 for visible variation in the previously uniform glazing. Flat plaster and opaque interiors still limit realism. S70 D65 C70 M50 L60 I60 gives **50/100**.

## Weathered copper

[Original left and revised right](../verification/school-copper.jpg). The previous highlights formed a pale grid across the green roof, especially above the west classrooms. The new patina darkens the lower folds and varies the shade between standing seams. The [standing seam photograph](https://www.pinterest.com/pin/3-3-3-copper-roof-patina--37928821847212657/) provided a visual reference for the spacing and longitudinal contrast. The [Copper Development Association design handbook, page 31](https://live.copper.org/publications/pub_list/pdf/A4050-Architectural-Handbook.pdf#page=31) describes variation with slope and orientation. No external texture was copied.

The vertex shader uses the roof rings in `tools/build_school.py`. It interpolates the taper before dividing the surface into panels. There are twelve raised seams over the central bay, five per stair tower and seven per outer wing. The entry canopy uses 0.56 m spacing. This mapping must be checked again if the roof geometry changes. The weathering is an artistic approximation, with metallic response from 0.036 to 0.21 below the exposed seam value of 0.24. The shader adds no textures or geometry.

The roof now has a distinct material response at the folds and a clearer panel pattern. Flat plaster, opaque rooms and uniform aging within each sheet remain limitations. Shape 70, detail 65, color 70, materials 55, likeness 60 and integration 60 give a provisional **55/100**.

Linux Godot NG 26443087b Compatibility at 960 × 760 with eight llvmpipe workers. A paused city alternated the original scalar copper settings and the installed shader in ABBA BAAB order. Four settling and twelve measured frames per block.

| View | Draws in both | Mean ms/frame | Median block ms/frame |
| --- | --- | --- | --- |
| Front | 1596 | 59.37 → 57.34 | 59.30 → 57.04 |
| Roof | 926 | 80.68 → 75.80 | 80.84 → 75.84 |
| Canopy | 2460 | 72.25 → 72.58 | 72.35 → 72.91 |
| Night | 1714 | 92.77 → 90.75 | 92.26 → 90.72 |

The restored controls differed from independent pre-edit captures by less than 0.001 mean absolute levels per 8-bit channel. The entrance close-up cost slightly more. This sample does not establish a general gameplay gain. The school material check verified 18 surfaces and the taxi test completed five fares including the pupil.

## Plaster and limestone

The [City of Stockholm photograph of Katarina södra skola](https://grundskola.stockholm/hitta-grundskola/grundskola/katarina-sodra-skola) informed the contrast between warm render and horizontal trim. The fictional school keeps its own layout and colors. The first experiment duplicated the existing limestone course and showed a regular grain pattern up close. It was discarded.

[Before on the left and after on the right](../verification/school-plaster.jpg). The final wall treatment reuses the mineral, normal and roughness maps assigned by the import script. Each vertical wall samples them in its own plane instead of blending three projections. The finish darkens above the 0.68 m stone base and under the existing limestone ledge on the front and back. The ledge shading is fixed, so direct light cannot erase it. No geometry changed. The entrance sign and illuminated panes remain readable. The plinth transition and rendered wall now have distinct responses at close range. Provisional material score 60, overall 60/100. The limited yard detail and simplified masonry still constrain the result.

[Timing blocks](../verification/school-plaster.csv) used Godot NG 26443087b on Linux Compatibility with eight llvmpipe workers and a paused city at 960 × 760. Set the 55° camera relative to (136,-0.12,17). Alternate original and revised materials in ABBA BAAB order. Allow four settling frames and time six drawn frames per block. Capture after timing.

| View | Eye | Aim | Draws both | Median block ms before → after |
| --- | --- | --- | ---: | ---: |
| Front | 2,7,-21 | 0,4,-3 | 1293 | 152.98 → 140.41 |
| Wing | -9.4,1.65,-6.7 | -9,1.7,-3 | 1239 | 136.13 → 107.56 |
| Entrance | 2,4.7,-8 | 0,2.7,-4 | 561 | 145.16 → 136.49 |
| Night | 6,4,-14 | 0,3,-3 | 378 | 173.41 → 150.97 |

The front baseline ranged from 66 to 180 ms. These stationary samples cannot establish a general gameplay or Windows speedup.

## Entrance canopy draw calls

![Entrance, forecourt and oblique views at noon and midnight](../verification/school-soffit.jpg)

Group the 26 static boards and trims by material and exact box size in ten MultiMeshes. Positions remain local to the school. Keeping dimensions on the mesh preserves the scale of wood grain. The backing, two lamps and their diffusers remain separate. The graphical comparison matched all 26 transforms, sizes, material properties and shadow flags. The weather test captures the submitted transforms because the dummy renderer returns identity. It checks clearance at both lenses. Street address and weather scenarios passed.

Linux Radeon Compatibility, Godot NG 26443087b, paused city, seed 74, 960 × 760, 55° field of view, 55 m far plane, shadows on. Compare original A and grouped B in ABBA ABBA BAAB BAAB order. Each block settled for four frames (12 initially) then timed 12 frames. Captures from the first four blocks per view gave 12 pixel-identical pairs. The isolated software-rendered school also matched across all six views.

| View | Draw calls A → B | Median ms A → B |
| --- | ---: | ---: |
| Entrance day | 295 → 263 | 53.27 → 52.70 |
| Forecourt day | 520 → 478 | 54.59 → 55.19 |
| Oblique day | 370 → 338 | 41.41 → 46.08 |
| Entrance night | 174 → 134 | 56.66 → 54.37 |
| Forecourt night | 222 → 190 | 53.51 → 54.69 |
| Oblique night | 199 → 151 | 52.38 → 51.58 |

The wider group bounds submitted 72 extra primitives during the daytime forecourt and nighttime entrance views. The other four totals were unchanged. Draw calls fell across all views. Three median times increased and three decreased with concurrent GPU workloads. A consistent frame-rate improvement remains unverified.
