# East quay residents, 28 December 2026

[Three residents in blue, rust and green](../verification/quay-residents-20261228.jpg). Each row shows the initial stance, face, side and rear. The last two columns sample a controlled 17-step animation update at 0.021 m per frame. Linux Compatibility on llvmpipe with Godot NG 26443087b. These are the game's existing procedural adults.

[Jookpub standing reference 136](https://commons.wikimedia.org/wiki/File:Jookpub_pose_reference_-_Standing_136.jpg) provides a clothed adult comparison for shoulder slope, weight distribution and arm placement. It shows a turned standing pose. Likeness here concerns general human proportions. The three fictional residents do not have individual photographic originals.

- Blue coat. The longer hair reads well in profile but forms a solid mass at the neck. The shoulders sit high and the resting arms are very straight. A sharp shadow under the nose weakens the facial contours.
- Rust coat. Windowpane fabric and shoe contrast help separate the limbs. The light hairline has a hard triangular peak. Foliage crossed the face and body at the initial position before the correction.
- Green coat. The jacket and dark trousers separate well from the water. Hair and eyebrows lack fine variation. The stance shares the same rigid shoulders as the other two residents.

[Before and after, then two promenade distances](../verification/quay-clearance-20261228.jpg). The ten grates retain their tree positions, widths and collision radii. Independent vertical scale brings the lowest measured leaf vertex to 2.235 m above the walking surface. Perches and the distant card follow the taller trees. The far view is partly screened by the bridge. Wind moves leaves horizontally. The clearance check does not measure every branch.

Before gait initialization each of the six shoes sat 21.098 mm above the actor origin. The rest offset now uses the actual trainer bounds. The quay test checks that each sole starts within 1 mm of that origin, checks all ten trees and exercises passing and off-camera restarts. The three integration scores now reflect the corrected poses and route. Facial material response and repeated body shapes still limit overall quality.

The separate character_ground_contact regression covered both player avatars walking and turning. tree_audio passed with 99 perches. No frame rate claim.

## Rest posture and facial shadows

The [before and after crops](../verification/quay-posture-20261228.jpg) pair shoulders in the first two columns and facial shading in the last two. The standing photograph above informed the slope from collar to sleeve. The sleeve cap previously reached about 1.441 m while the jacket at the shoulder pivot reached about 1.406 m. Lowering the three residents' pivots by 30 mm before rig initialization reduces the bump. They now start in the walking rig's zero-speed pose with bent elbows and planted shoes, replacing the shoe-only rest adjustment.

The full head still casts shadows. For non-avatar walkers the lip, facial detail and eyelid meshes now receive light without projecting thin dark streaks across the chin and cheeks. The camera test toggled these two mesh nodes alone off/on/on/off, settling three frames per state at 960 × 760, Linux Compatibility llvmpipe on Godot NG 26443087b. The two samples per state agreed at each face. Close-up draws with shadows enabled versus disabled were 524 → 517, 544 → 537 and 526 → 519. These are isolated draw counts. No FPS inference.

The shoulder contour and facial finish improve the shape and material estimates by five points. The blue and green residents are now limited by detail, material and likeness at 55. The rust resident still has an angular hairline and scores 50 for likeness. The under-nose shadow and similar body shapes remain visible. Review additional clothing and lighting before extending the stance adjustment.

The final full-city comparison captured six views and exited cleanly. An earlier isolated scratch harness left renderer resources at shutdown and was excluded. The quay_walkers, character_ground_contact and character_shopper_pose scenarios passed in fresh profiles.

## Short hair

[Daylight comparison](../verification/quay-crop-20261228.jpg) shows the previous fringe, revised matching angle, front, profile and rear. The [Forte Series side-swept fringe](https://cdn.shopify.com/s/files/1/0029/0868/4397/files/side-swept-fringe-straight-hair-men.webp?v=1768222652) shows an asymmetric sweep with small broken ends. The new curve removes the triangular peaks, clears both eyebrows and retains ear clearance. The edge still looks too uniform and the back lacks strand definition. Rust likeness rises from 50 to 55. Green stays at 55.

In Blender run `build_portrait(root, hair_only=True, resident_crop=True)` from tools/build_portrait.py in an empty scene. Resident variants 2 and 3 use the new mesh except Santa. The avatars retain their original meshes. Bob inspection and Blender game QA passed with 4,608 triangles and a head-local origin warning. Reviewed wire and random material views. Eight full-city captures used the Linux setup above. The quay_walkers test passed.

## Chin-length bob

The [Capello Point side view](https://www.capellopoint.it/post/6-tagli-di-capelli-che-ringiovaniscono.html) informed the continuous side locks, jaw-length ends and rounded crown. [Paired views](../verification/resident-bob.jpg) show the original on the left of each pair. The first two rows isolate the head. The last two show the child, jogger, walking neighbour and first quay resident after 300 driving steps. The new shape covers the ears from both sides. Simply removing the ears from the old style exposed bare patches. The replacement is limited to fixed street hairstyles. Avatar and optional Tripo models retain their own heads.

Rebuild in Blender 5.3.1 with `build_portrait(root, hair_only=True, resident_bob=True)` from `tools/build_portrait.py`. Run `python3 tools/bake_resident_hair.py` to recreate the strand colour and alpha roughness map. The original drawing and texture use no photograph pixels. Bob 1.3.1 reported a watertight mesh. Blender's triangulated BVH check found nine intersections at the first crown cap and zero after replacing the final ring with an ellipse. The hair and two ear meshes previously totalled 7,424 source triangles. The replacement uses 3,168.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe at 960 × 760. For each isolated view, ABBA BAAB alternated old and new heads, with four settling and 32 measured frames per block. The second pass reversed both view and version order. The table gives median block times in milliseconds per frame. Draws fell from 11 to 9. Most views were faster, but the oblique result varied and the distant view changed little. This does not establish city-wide or Windows FPS.

| View | Original → new | Reverse order |
| --- | --- | --- |
| Right | 5.90 → 5.62 | 4.50 → 4.18 |
| Left oblique | 3.29 → 3.90 | 3.81 → 3.43 |
| Front | 3.98 → 3.62 | 6.45 → 5.96 |
| Rear | 6.63 → 5.48 | 6.56 → 6.01 |
| 1.25 m | 5.29 → 4.67 | 6.42 → 4.83 |
| 3.42 m | 3.92 → 3.92 | 2.59 → 2.49 |

For the first quay resident, detail and material response rise from 55 to 60 for the shaped ends, strand definition and changing sheen. Overall likeness remains at 55. The front hairline is still abrupt and the face and expression remain stylised. The 300-step driving trace and driver view matched the baseline. The park visitor comparison differed within a small background region. Quay walking, grip equivalence and local portrait checks passed.

## Swept short cut

[Before and after](../verification/resident-crop.jpg) pairs the standard rust and green residents at the quay. The [side-swept fringe](https://therighthairstyles.com/textured-fringe/) and [tapered back](https://uk.pinterest.com/pin/442267625925072947/) informed the uneven tips, changing lock direction and shorter neckline. The map is procedural. Rebuild as in Short hair above and run `python3 tools/bake_cropped_hair.py` for the colour and roughness texture. The smaller shell uses 3,072 triangles, down from 4,608. Bob found no open or non-manifold edges. Blender's triangulated intersection test found no crossings between non-adjacent faces.

On pinned Godot NG 26443087b with Linux llvmpipe Compatibility at 960 × 760, the isolated head retained 11 draws. ABBA BAAB used four settling and 32 measured frames per block with four blocks per version and six views. Only the right profile was consistently faster across both orders (median 6.04 to 5.76 ms and 5.73 to 4.98 ms). The other five views changed direction when reversing view and variant order. No general FPS claim.

The driving frame matched after 300 steps. Nine portrait views checked the quay pair and parent including brows and ear clearance. Standard quay walking, grip and local portrait checks passed. Both residents gain five points for detail and five for material response. Likeness remains 55 given their shared face contours and relatively rigid expressions. These estimates apply to the standard meshes only.
