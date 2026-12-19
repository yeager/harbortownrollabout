# Clinic canopy supports · 19 December 2026

[Steel Construction Info’s column bases](https://steelconstruction.info/topics/design/simple-connections) include a [square column with four exposed anchors](https://steelconstruction.info/media/thumb/6bb1fd18-8393-479f-8c73-fb0758d87f7d?w=400). The [Cambridge canopy drawing, Detail A on PDF page 41](https://www.cambridgema.gov/-/media/files/inspectionalservicesdepartment/bzadocuments/2615massavebza103314documents3.pdf#page=41) shows a square base plate with corner bolts and gussets around the central support. The game version keeps its existing 126 mm square shafts and adds zinc plates, four reinforcing webs, washers, hexagonal nuts, exposed stud ends and four upper bolt heads. Dimensions suit the virtual entrance.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the geometry in [clinic_entry.pipe](../../tools/clinic_entry.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/column.glb tools/clinic_entry.pipe
bob render --size 400x420 --spp 22 --out /tmp/column.png tools/clinic_entry.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_clinic_entry.py
~~~

Each of the 23 solids has positive volume. A surface contact check connects every part to the shaft. The shared mesh has two surfaces and 724 triangles. Blender 5.3.1 game QA passed with no source warnings. GLB reimport reports 629 duplicate vertices at split seams and no loose vertices. Neither check detected UV overlap. Six random-colour and wireframe angles were inspected.

The main clinic installs the same mesh on both existing posts. Each extends from the landing at 0.15 m to the ceiling liner at 2.9195 m. The two ribs that formerly crossed the column heads end at local Z 7.33 m, leaving 24 mm to the nearest plate edge. Door operation and collisions are unchanged.

Godot NG a1e61e917 passed the isolated clinic canopy and building occlusion tests. The canopy test checks both posts against the landing footprint and ceiling height and rejects overlap with the two shortened ribs. X11 captures covered the [base plate](../verification/clinic-entry-20261219.png), the bolted head from below and the full entrance in daylight and night mode. A street pole partially obscures the right column from one pavement angle.
