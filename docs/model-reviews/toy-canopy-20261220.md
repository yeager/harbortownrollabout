# Toy Harbour storefront · 20 December 2026

The [striped storefront photographs, PDF page 2](https://media.villagepreservation.org/wp-content/uploads/2021/04/14223033/application3.16.15-1.pdf#page=2) show shallow pitched fabric below a separate signboard with triangular arms along the jambs. [Apollo’s canopy photograph and frame diagram, PDF page 11](https://apolloblinds.com.au/wp-content/uploads/2017/10/Apollo_Awnings.pdf#page=11) informed the scalloped lower edge and front rail. The game retains the shop’s four colours and three-block emblem. The canopy is fixed, with a continuous backing behind the seams. It has no moving parts or separate weather simulation.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the fascia, canopy and supports from [toy_canopy.pipe](../../tools/toy_canopy.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/awning.glb tools/toy_canopy.pipe
bob render --size 400x420 --spp 22 --out /tmp/awning.png tools/toy_canopy.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_toy_canopy.py
~~~

Bob produced 51 closed solids with positive volumes. A surface intersection check linked every component to the fascia. Narrowing the sixteen scallops removed 32 near-coplanar triangle pairs at the fold. Blender 5.3.1 game QA passed for the source and GLB with six surfaces, 1,308 triangles and no measured UV overlap. The source had no warnings. The reimport reported 1,140 split seam vertices and no loose vertices. Six random-colour and wireframe angles were inspected.

The awning projects 1.304 m over the pavement. The lowest fixing is 2.414 m above local grade. The address plate previously stood about 92 mm off the display glass. It now meets the glass above the toys. Its route destination is unchanged. The original rectangular pull floated 22.5 mm off the open door. Two short brass mounts now connect the round grip to the glass with 47 mm of finger clearance.

Godot NG a1e61e917 passed the isolated toy shop and street address tests. The checks cover awning clearance, both door mounts, walking into the shop, the localized name, purchases and the carried bear after reload. The city still has 75 distinct addresses. X11 inspection covered the [Swedish street view](../verification/toy-canopy-20261220.png), the night view, the English fascia from above, the support arms and the mounted pull. The address above the bear is legible from the pavement. The awning masks it from a steep elevated angle.
