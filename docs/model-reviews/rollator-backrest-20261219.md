# Rollator backrest — 2026-12-19

[Spagat's Topro product photograph](https://spagat.eu/wp-content/uploads/2026/08/ryggband_topro_olympos_ATR.jpg) shows a broad dark padded band that tapers toward the mounting points. [Topro describes its use as a backrest when seated](https://topromobility.com/nb/produkt/backrest-long-75-cm/). The game's rollator keeps its own support tubes and frame. The old rectangular pad now curves away from the seat, rises at the centre and narrows toward both ends. The profile uses the existing seat and edge materials. Its shape and 83 mm bow are visual estimates. No manufacturer's markings were reproduced.

The previous editable file had 24 meshes and one detached frame component reported by Asset QA. The previous game GLB already contained 152 meshes and passed QA. Blender 5.3.1 regenerated only the rollator, bringing its source back in sync with the game. Both new assets have 152 meshes and 37,232 triangles. The backrest changed from 188 to 500 triangles and gained a second material surface for the binding. All other GLB mesh positions, indices, normals, transforms and material assignments match. The maximum difference in other mesh UVs was 0.00000006.

Source and reimported GLB passed Asset QA with zero errors and 75/160 warnings respectively. The two planar backrest caps are rigid and triangulated on export. Other hard-surface n-gons, eight existing hidden contact pairs around the hubs, tubing, zip and seat, and GLB vertex splits at seams remain. No performance or final model rating is inferred.

Four-view random-color and wireframe Blender sheets were checked. In an isolated copy with fresh profiles, pinned Godot NG `a1e61e917` passed `pedestrian_aid_wheels` including wheel motion in both directions, grip during a turn, kerb contact, separate rolling sounds, speed, distance and pause. `player_aids` passed 48 collision cases. The editor regenerated ten unrelated tool UIDs from cache in that copy. The scenarios logged no warnings or errors.

X11 Compatibility rendered both materials in the running city. The first capture preceded the pedestrian's first walking update. The reviewed close-up and full walker view followed twelve pedestrian updates, with the hands on the grips. No audio files changed and the sound assertions do not assess perceived sound quality. Local QA reports, images, import and game logs are under `~/.cache/rollator-back19/`.

![Curved rollator backrest and walking grip](../verification/rollator-backrest-20261219.png)
