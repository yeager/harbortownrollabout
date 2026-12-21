# Lotten departure horn, 21 December 2026

Lotten already sounded two notes at departure. The wheelhouse now carries a pair of flared trumpets with recessed bells, unequal tube lengths and a shared bracket. The [Marinco catalogue photographs on page 85](https://images.carid.com/marinco/items/pdf/marinco-2017-catalog.pdf#page=85) informed the parallel bells and chrome finish. The proportions were adapted to the ferry. The sound, emitter and departure logic are unchanged.

![The horn beside the mast on the wheelhouse roof](../verification/lotten-horn-roof.png)

![Recessed bells and shared mounting bracket](../verification/lotten-horn.png)

## Build and verification

With Bob 0.1.5 on PATH, run the following from the project root using Blender 5.3.1.

```sh
PYTHONHASHSEED=0 blender -t 1 -b --factory-startup --python-exit-code 1 -P tools/build_ferry.py
```

The two 448-triangle trumpets, 44-triangle base and two 28-triangle supports share one polished steel mesh and one material. The GLB grew from 149,288 to 150,284 triangles. Comparing each of the 652 previous mesh nodes against e077d31c confirmed unchanged position buffers, indices and material names. The existing batch of 296 galvanised fittings still loads separately.

Blender game QA passed for the assembly in the source and GLB. The base starts at 3.5455 m to seat it 4.5 mm into the roof. Split shading vertices reported on GLB import merge cleanly with flat shading and vertex merging enabled. The merged mesh has 508 vertices, five closed shells and no loose parts or overlapping UVs. Colour and wireframe sheets showed both supports contacting their horns.

Pinned Godot NG 4.8 build 26443087b passed import, `ferry_passenger`, `ferry_motion_replay` and `boat_wakes`. The passenger scenario checked the departure cue at both stops, radar rotation and both crossings, with minimum overhead clearance of 0.75 m. Two AMD X11/OpenGL views confirmed the installed horns sit clear of the mast. Windows performance and listening tests were outside this review.
