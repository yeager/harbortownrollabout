# Bus 74 twin air outlets · 19 December 2026

[BT Coach Builders](https://www.btcbl.co.nz/parts/) shows a [twin round outlet with four corner fasteners](https://www.btcbl.co.nz/wp-content/uploads/2019/01/Vents-1.png) and a [detail of the screw seat and housing](https://www.btcbl.co.nz/wp-content/uploads/2019/01/Vents-2.png). The [Peterbus two-screw grille](https://peterbus.pl/en_US/p/Adjustable-air-vent-grille%2C-20-cm%2C-2-screw-mounting/5643) shows a second mounting style with dark recessed vanes. The game uses paired circular rims, crossed vanes, thumb controls and four dark fasteners on a 230 × 118 mm panel. Its controls are static.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the geometry in [bus_diffuser.pipe](../../tools/bus_diffuser.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/outlet.glb tools/bus_diffuser.pipe
bob render --size 400x420 --spp 22 --out /tmp/outlet.png tools/bus_diffuser.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_bus_diffuser.py
~~~

The 15 closed parts have positive volume and form one connected assembly by surface contact. Moving the vanes off the outlet backing and extending the centre hubs eliminated overlapping faces. Blender 5.3.1 game QA passed with no source warnings, 1,060 triangles and two material surfaces. Reimport reported 672 duplicate seam vertices, zero loose vertices and zero measured UV overlap. Six random-colour and wireframe angles were inspected.

The playable bus uses eight instances of this mesh in place of 48 individual boxes. The combined triangle count rises from 576 to 8,480. No frame rate comparison was made. Godot NG a1e61e917 passed the isolated six-stop route with three receipts and checks on the number, height and orientation of the outlets. X11 captures covered both sides of the cabin and the [outlet close up](../verification/bus-diffuser-20261219.png) in daylight and night mode. The roof rail partly obscures the units from some aisle angles.
