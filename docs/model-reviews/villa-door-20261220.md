# Villa entrances · 20 December 2026

The [Diplomat Klassisk Glas drawing](https://dam.inwido.se/files/20/4332/YD_BASIC-Klassisk_glas.pdf#page=1) informed the two panels, four glazed lights, three hinges and lock above the lever. The [Habo A2560 photograph](https://habo.com/se/sortiment/handtag-och-dorrbeslag/dorrhandtag-och-dorrtrycken/dorrhandtag-ytterdorr/dorrhandtag-a2560-92411) shows the rounded brass grip, short stem and round rose with two screws. The game places the hinges on the left to retain the original handle side. All four entrances use the same static mesh, with the original individual paint colours and shared window lighting. The doors do not open.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the door and hardware from [villa_door.pipe](../../tools/villa_door.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/door.glb tools/villa_door.pipe
bob render --size 400x420 --spp 22 --out /tmp/door.png tools/villa_door.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_villa_door.py
~~~

Bob produced 23 watertight solids with positive volumes. An intersection check connected all parts to the leaf. The previous box handle floated 4 mm outside the door. The new lever joins a spindle seated in the rose. Adjusting the cylinder plug and horizontal glazing bar removed 37 near-coplanar opposing triangle pairs. The final mesh has 820 triangles and four surfaces. Blender 5.3.1 game QA passed for the source and GLB with no measured UV overlap. The source had no warnings. The GLB reimport reported 599 split seam vertices and no loose vertices. Six random-colour and wireframe angles were inspected.

The old 2.10 m leaf extended 50 mm into the top step. The new 2.05 m leaf retains the top edge at local Y 2.39 m and starts at 0.34 m. The villa test checks step alignment within 1 mm, four distinct paint finishes, shared door glazing and emission in winter darkness and summer daylight. The first winter view showed the wreath touching the tip of the handle. Lowering the wreath below the glazing and reducing the ring radius to 192 mm leaves about 16 mm horizontally between the foliage and the grip.

Godot NG a1e61e917 passed the isolated suburban villa and weather transition tests after the adjustment. X11 inspection covered the four summer entrances, the brass hardware at close range and [Villa 12 in winter](../verification/villa-door-20261220.png). A second close-up confirmed the gap between the wreath and the handle.
