# Komodo dragon

[San Diego Zoo](https://animals.sandiegozoo.org/animals/komodo-dragon) and the [Leipzig Zoo photograph](https://www.lvz.de/lokales/leipzig/deutschlands-einziger-komodowaran-lebt-jetzt-im-leipziger-zoo-gefaehrdete-tierart-RWJNLPDHAW2E2WXB5YQ2UJ2JBU.html) informed the review of the heavy taper, dark scale pattern and low stance.

![Original, hidden and revised animal at the crossing, then two isolated views and opposite turns](../verification/komodo-tail.jpg)

Replaying step 900 of the [blocked approach](../test-reviews/traffic-lane-scan-20261227.md#lane-filtering-on-a-blocked-approach) with the animal hidden isolated the apparent spike beside the pedestrian. The original tail ended in an open ring of 2 mm radius, 65 mm above the pet origin. The closed rounded end now curls behind the handler and the tail comes within 5 mm of flat ground. The walking wave still follows stride phase. The lower views isolate the runtime animal with the unattached lead and tongue hidden. The crossing uses the ordinary game scene.

The first assembled score is **55/100**. Shape 65 for the low profile and tapered tail, detail 55 for simplified toes and jaw, color 60 for the dark body and light throat, material 55 for the repetitive scale pattern, likeness 55 for the rounded muzzle and narrow legs, integration 60 for the crossing pose. The harness arches clear of the shoulders in the front view. Improve the fit and shoulder anatomy next.

Godot NG 26443087b on Linux, Compatibility llvmpipe. The komodo_tail test checked 768 triangles, unchanged from the open mesh, nonzero UV area, opposing edge pairs across the seam, rest bounds and 4.96 mm minimum clearance. Bob found closed positive-volume geometry with no non-manifold edges for the generated mesh and three CPU reconstructions of the shader at phase 2.8 with bends 0 and ±0.95. Blender game checks passed separately on all four GLB snapshots with a placeholder material for the shader. Each retained seam and ground-offset warnings. The in-game shader was checked visually. The foot_item_audio scenario passed. No frame-rate change was measured.

## Jaw, harness and gait

The [Roger Williams Park Zoo photographs](https://fotospot.com/attractions/rhode-island/roger-williams-park-zoo), [foot detail](https://www.pinterest.com/pin/327073991665497350/) and San Diego reference above informed the muzzle, jaw line and curved claws. The orange strap is a game accessory.

[Four matched views](../verification/komodo-fit.jpg) compare 8ff10d09 on the left with the new model on the right. The throat now flows into the lower jaw. A separate upper profile carries the nostrils, with the eye set against the widening cheek. Scale size and roughness vary slightly across the skin. A wide chest band behind the shoulders supports a lead eye. The isolated comparison hides the lead and tongue.

| View | Draws before → after | Primitives before → after | Median ms before → after |
|---|---:|---:|---:|
| Side | 105 → 73 | 34824 → 24664 | 26.39 → 24.81 |
| Head | 70 → 54 | 27534 → 18174 | 25.07 → 18.57 |
| Foot | 72 → 48 | 24052 → 15620 | 24.48 → 21.68 |
| Strap | 74 → 56 | 25336 → 17336 | 28.90 → 24.60 |

Pinned Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers at 960 × 760. Each view used ABBA BAAB, six settling frames then sixteen timed frames per block. Mean time across blocks dropped from 26.84 to 22.06 ms. The host was busy and this isolates one stationary animal. City FPS and Windows performance remain unmeasured.

Bob inspected the runtime geometry exported at rest. The two jaws have 280 and 320 triangles, each five-toe assembly 480, the band 640 and the eye 256. Baking fixed dimensions and dropping collapsed polar triangles left 400 triangles per oval. Each leg segment has 120. Blender game checks went from 43 errors to zero. The 34 duplicate-vertex warnings are retained to preserve UV and normal seams. The diagnostic GLB used a solid proxy for the scale shader and excluded the flexible lead and hidden tongue. Random-color and wireframe checks covered four angles.

[Crossing and hand attachment](../verification/komodo-crossing.jpg) at step 900 exposed the old lead dipping through the body. The Komodo lead now limits sag by the height difference between hand and harness. The shepherd keeps its previous curve. The stride test checked 129 poses, 264 planted feet within 1 mm of the flat ground, no buried claw points, and both lead endpoints. The rear feet intersected a raised strip across the crossing. The [central kerb revision](central-kerbs.md) clears that approach. The lead follows a fixed hand position in the stride fixture.

Revised score **60/100**. Shape 65, detail 65, color 60, material 60, likeness 60 and integration 60. The jaw, foot silhouette and response to light are improved. The eyes remain too round, the limbs need softer transitions and scale density still varies across joints.
