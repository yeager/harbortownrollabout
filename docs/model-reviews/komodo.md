# Komodo dragon

[San Diego Zoo](https://animals.sandiegozoo.org/animals/komodo-dragon) and the [Leipzig Zoo photograph](https://www.lvz.de/lokales/leipzig/deutschlands-einziger-komodowaran-lebt-jetzt-im-leipziger-zoo-gefaehrdete-tierart-RWJNLPDHAW2E2WXB5YQ2UJ2JBU.html) informed the review of the heavy taper, dark scale pattern and low stance.

![Original, hidden and revised animal at the crossing, then two isolated views and opposite turns](../verification/komodo-tail.jpg)

Replaying step 900 of the [blocked approach](../test-reviews/traffic-lane-scan-20261227.md#lane-filtering-on-a-blocked-approach) with the animal hidden isolated the apparent spike beside the pedestrian. The original tail ended in an open ring of 2 mm radius, 65 mm above the pet origin. The closed rounded end now curls behind the handler and the tail comes within 5 mm of flat ground. The walking wave still follows stride phase. The lower views isolate the runtime animal with the unattached lead and tongue hidden. The crossing uses the ordinary game scene.

The first assembled score is **55/100**. Shape 65 for the low profile and tapered tail, detail 55 for simplified toes and jaw, color 60 for the dark body and light throat, material 55 for the repetitive scale pattern, likeness 55 for the rounded muzzle and narrow legs, integration 60 for the crossing pose. The harness arches clear of the shoulders in the front view. Improve the fit and shoulder anatomy next.

Godot NG 26443087b on Linux, Compatibility llvmpipe. The komodo_tail test checked 768 triangles, unchanged from the open mesh, nonzero UV area, opposing edge pairs across the seam, rest bounds and 4.96 mm minimum clearance. Bob found closed positive-volume geometry with no non-manifold edges for the generated mesh and three CPU reconstructions of the shader at phase 2.8 with bends 0 and ±0.95. Blender game checks passed separately on all four GLB snapshots with a placeholder material for the shader. Each retained seam and ground-offset warnings. The in-game shader was checked visually. The foot_item_audio scenario passed. No frame-rate change was measured.
