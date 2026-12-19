# Hospital vestibule beam seating · 19 December 2026

[Hudson metal beam seating](https://www.ukhealthcarechairs.co.uk/hudson-metal-beam-seating) gives a width of 1,405 mm for a three-seat unit and a 50 mm square beam. The [green product photograph](https://www.ukhealthcarechairs.co.uk/images_products/3-seat%20beam%20seat%20with%20green%20perforated%20metal%20seats_6802_19669.jpg) shows four places, a rolled front edge and a large opening under each perforated back. The game uses three places, a 504 mm depth and eight enlarged vents per back to keep the silhouette readable through tinted glass. The pan remains solid.

## Rebuild

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) generates the entire bench from [hospital_beam.pipe](../../tools/hospital_beam.pipe). With Bob on PATH, run from the project root.

```sh
bob eval --json --scene --out /tmp/bench.glb tools/hospital_beam.pipe
bob render --size 580x340 --spp 16 --out /tmp/bench.png tools/hospital_beam.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_hospital_beam.py
```

All 15 solids are closed and form one connected assembly by surface contact. Each seat has nine through-openings. The mounts overlap the seat undersides and the beam. The Blender step removes coplanar cuts and retriangulates the mesh, reducing it from 3,076 to 1,740 triangles with three materials. Rebuilding the normals removed a dark triangular patch on the middle backrest.

## Verification and limits

Blender 5.3.1 game QA passed with no source warnings. Both files report zero UV overlap. The GLB reimport reports 1,249 duplicate vertices at split seams and no loose vertices. Six random-colour and wireframe views were inspected. A second wireframe check with even offset disabled confirmed that spikes in the default overlay came from the wire modifier.

The isolated main archive passed Godot NG a1e61e917 hospital handoff and helicopter tests. The new checks cover contact with the floor, clearance from the timber trim and mat, and alignment within the left half of the vestibule. The closed entrance still blocks access. X11 inspection covered an interior close-up and exterior day and night views through glass. The door mullion and horizontal rail partly obscure the bench from some viewpoints. The bench is scenery inside a locked vestibule and has no seating interaction.

![Three waiting seats seen from inside the vestibule](../verification/hospital-beam-20261219.png)
