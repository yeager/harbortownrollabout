# Flakväx 6×2 exterior visor

[Before](../verification/flakvax-visor-before.png) · [After](../verification/flakvax-visor-after.png)

The [Truckstops genuine accessories catalogue, Volvo sunvisors, p. 20](https://www.truckstops.co.nz/wp-content/uploads/catalogue/genuine-vehicle-accessories-combined.pdf#page=20) shows a dark curved visor projecting above the windscreen. The game version uses an opaque blue-grey finish and a folded front edge. The ends sweep back and rise towards the mounts. Dimensions are original and follow the existing roof. The dark face and upper highlight are visible in the paired views.

Vehicle 63 builds its cab in Godot. Nine transverse stations reuse the existing section builder in the procedural model. The visor remains one mesh with one material. Runtime mesh face counts dropped from 156 to 122 triangles before fixed-part batching. Glass, mounts, seats and collision definitions are unchanged.

## Editable geometry

Run `bob eval --json --out /tmp/visor.obj tools/flakvax_visor.bob` with Bob 0.1.5. The loft has one watertight component, 63 vertices, 122 triangles and zero boundary or non-manifold edges. Bob's seven-point cross section uses forward distance and height in metres. The nine stations run from −1.078 to +1.078 m. The cubic shoulder easing corresponds to Godot's `smoothstep`. The runtime rotates these coordinates around Y by +90° to map (forward, height, station) to (station, height, −forward).

The [Bob model](../../tools/flakvax_visor.bob) and `_fit_container_visor` are maintained together manually. There is no runtime import or Blender dependency. Comparing the OBJ with the local Godot surface vertex array before rotation matched all 63 unique positions within 0.00000008 m. All 183 undirected triangle edges occurred twice in opposite directions.

## Verification

Compared against dfd0f007 on Linux AMD using Godot NG 4.8 build 2 (26443087b), X11 Compatibility, windowed 1280 × 800. The close-up extends the front shot in `tests/container_review.gd` with vehicle-local camera (2.4, 2.8, −7.3), target (0, 1.94, −4.13), vertical FOV 34°. The standard cockpit views show no new obstruction.

Passed `tests/container_{jobs,fixed_parts,walking,clearance,mechanism,traffic}.gd`. Axel and Alma retain 108 and 147 mm headroom respectively. Walking checks cover safe exit and blocked paths. The mission covers pickup, delivery, unloading and replay. The broad cab and interior review remains at a provisional 60/100. FPS and Windows were outside this check.
