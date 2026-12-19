# Stroller canopy side panels — 2026-12-19

[Allt Om Barnvagnar's 2020 Emmaljunga NXT Twin review](https://ombarnvagnar.com/2020/04/emmaljunga-nxt-twin/) shows a carrycot hood with fabric sides that narrow toward the padded rim. The [side views](https://ombarnvagnar.com/wp-content/uploads/2020/03/Emmaljunga-NXT-Twin-liggdel-scaled.jpg) show the diagonal leading edge and the [detail photographs](https://ombarnvagnar.com/wp-content/uploads/2020/03/Emmaljunga-NXT-Twin-liggdel-detaljer-scaled.jpg) show the bound opening and inner fabric. The game retains its own single stroller, proportions and green colour scheme.

The old curved canopy stopped at its left and right roof edges. The outer cloth and lining now extend to the rim on both sides, with the existing seam pattern continuing down toward the folds. The opening faces the person pushing the stroller. These are static visual panels. No folding animation is implied.

## Verification

Blender 5.3.1 built only the stroller. The previous editable file had 28 mesh objects. The rebuilt source and reimported GLB each contain 112, matching the prior game asset. The canopy changed from 752 to 760 triangles, bringing the model to 28,636 triangles. Both finishes remain on the same closed mesh. A topology check counted 382 vertices, 810 edges and 430 faces with two incident faces per edge. The other 111 GLB mesh nodes retain their positions, transforms, indices, normals and material assignments. Their UVs differ by at most 0.00000012 after re-export.

Asset QA found zero errors in the new source and GLB. The canopy has no source warnings. The 46 source warnings concern n-gons on other parts, which are triangulated on export. Each imported mesh reports split vertices at seams with zero loose vertices, the same warning categories as the original GLB. Blender random-color and wireframe sheets were inspected from four angles.

Pinned Godot NG `a1e61e917` imported the candidate in a cache copy and the source checksum matched. The editor regenerated ten unrelated tool UIDs from cache there. With fresh profiles, `pedestrian_aid_wheels` passed wheel motion, rolling sound, crossing and kerb contact checks. `player_aids` passed all 48 collision cases. `stroller_idle` confirmed zero stationary ground fits and one on the first rolling step. `tram_full_length_start` passed, including clearance of both stroller bays. The running X11 city close-up shows the seams meeting the rim, the clear front opening and both hands on the handle. The opposite camera saw the pedestrian through a fence. No frame-rate or Windows claim is made. Local evidence is under `~/.cache/stroller-hood19/`.

![Stroller side panels in the running city](../verification/stroller-hood-20261219.png)
