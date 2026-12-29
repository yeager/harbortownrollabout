# Conventional yellow school bus

The [48-passenger bus](https://www.busesforsale.com/buses/51224-2017-thomas-c2-48-passenger) informed the long hood, glazing rhythm and overhead warning lamps. The [conventional diesel bus](https://www.brightbillbodyworks.com/inventory/2021-blue-bird---vision---diesel) informed the front wheel arches, dark side rails and curbside folding door. The generic body combines these references. The SCHOOL BUS and STOP markings are physical service signs.

The bus stands east of the school in a marked bay. It is a parked scenery vehicle with fixed doors and a folded stop paddle. It has no passenger or driving interaction. The bay shares the school courtyard elevation. Distance culling and shadow limits use the existing parked display system.

## Rebuild and checks

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_school_bus.py` from the project root with Bob on PATH. The build used Bob 1.3.1 for the watertight hood and Blender 5.3.1 for assembly. The GLB has 11,440 triangles and eight materials. The Blender game-profile checks passed on the source and reimported GLB. Warnings include source n-gons, split export vertices and hidden contact faces.

Pinned Godot NG 26443087b restored all eight surfaces and 931 existing police display parts after distance changes. The footprint blocks walking and loading. Both aisles remained walkable at three points each in `police_display_distance`. The school finish test checked 18 surfaces.

[In-game views](../verification/school-bus.jpg) show the entrance, driver side, emergency exit and bay. The initial score is 60/100. The profile and yellow finish read clearly. Opaque windows, simplified tire sidewalls and the lack of interior seats limit material quality and reference fidelity.
