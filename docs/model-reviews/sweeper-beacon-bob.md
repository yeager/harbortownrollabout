# Street sweeper warning beacon

Bob 1.2 generated the domed amber lens from `tools/sweeper_beacon.pipe`. The shape uses the rounded top, circular mounting edge and horizontal lens divisions visible in the [HELLA heavy vehicle lighting brochure](https://www.hella.com/salesapp/production/7560/HELLA%20Australia%20-%20Heavy%20Vehicle%20Lighting%20Brochure%202023_FINAL.pdf#page=16) as reference. No manufacturer markings are included.

Rebuild with `bob eval --strict tools/sweeper_beacon.pipe --out vehicles/sweeper_beacon.glb`. Two independent exports produced identical SHA-256 hashes. The watertight mesh has 408 triangles and replaces the previous beacon with one mesh instance per sweeper.

The pinned Godot NG sweeper scenario checks the imported mesh dimensions and passes the driving and clearing tests. An AMD OpenGL close view confirmed the lens sits on the roof. Full-scene frame cost and likeness against a specific machine remain unmeasured.
