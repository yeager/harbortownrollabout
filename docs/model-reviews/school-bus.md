# Conventional yellow school bus

The [48-passenger bus](https://www.busesforsale.com/buses/51224-2017-thomas-c2-48-passenger) informed the long hood, glazing rhythm and overhead warning lamps. The [conventional diesel bus](https://www.brightbillbodyworks.com/inventory/2021-blue-bird---vision---diesel) informed the front wheel arches, dark side rails and curbside folding door. The generic body combines these references. The SCHOOL BUS and STOP markings are physical service signs.

The bus stands east of the school in a marked bay. It is a parked scenery vehicle with fixed doors and a folded stop paddle. It has no passenger or driving interaction. The bay shares the school courtyard elevation. Distance culling and shadow limits use the existing parked display system.

## Rebuild and checks

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_school_bus.py` from the project root with Bob on PATH. The build used Bob 1.3.1 for the watertight hood and Blender 5.3.1 for assembly. The GLB has 11,440 triangles and eight materials. The Blender game-profile checks passed on the source and reimported GLB. Warnings include source n-gons, split export vertices and hidden contact faces.

Pinned Godot NG 26443087b restored all eight surfaces and 931 existing police display parts after distance changes. The footprint blocks walking and loading. Both aisles remained walkable at three points each in `police_display_distance`. The school finish test checked 18 surfaces.

[In-game views](../verification/school-bus.jpg) show the entrance, driver side, emergency exit and bay. The initial score is 60/100. The profile and yellow finish read clearly. Opaque windows, simplified tire sidewalls and the lack of interior seats limit material quality and reference fidelity.

## Ventilated wheels

![Original on the left and new on the right, front in sunlight and rear in shade](../verification/school-wheel.jpg)

Compare the rounded shoulder and recessed hub on the [school bus inspection photo](https://info.ezrouting.com/post/guide-daily-pre-trip-school-bus-inspections) and the pressed dish and vent spacing on this [steel wheel](https://www.kreissler24.de/7-50x22-5-accuride-lkw-felge-8loch-et147-5-ml221.html). The bus uses an original eight-vent design with the existing eight lug positions. The rear hub sits 29 mm deeper than the front. The first smooth prototype looked solid in shade. The final openings pass through the dish, with walls joining both lips. Rubber and brushed steel now use separate grain, normals and roughness. The yellow panels retain their original colour with a fine enamel normal and roughness map. A repeating paint tile produced large bands and was dropped.

Blender 5.3.1 and Bob 1.3.1 rebuilt the bus. Both the editable model and reimported GLB passed game-profile QA. Random-colour and wireframe reviews covered four angles. Flat cap n-gons triangulate on export, UV and normal seams split vertices, and the same hidden contact faces remain at fitted panel joints to keep the parts closed. Welding seam positions for inspection yielded four closed tire rings and four consistently wound rims with Euler characteristic −14 each, confirming eight through holes per rim. Exterior bounds are unchanged.

The shallower inner tire profile, single bevel on the six roof markers and octagonal wiper pivots keep the total at 11,440 triangles across eight materials. Yellow enamel accounts for 2,208, black paint 3,008, steel 2,516, rubber 1,616, amber 972, ruby 640, white 348 and glass 132. The GLB fell from 693,596 to 642,008 bytes.

Linux Godot NG 26443087b Compatibility on Radeon, 960 × 760. Seven paired fixed cameras covered both wheels, two obliques, the side and both ends. OpenCV silhouette overlap with the original was 0.9979 or better for all five whole-bus views. This checks for unintended shape changes, not photographic accuracy. The school finishes and police display scenarios verified all four tire contacts, material maps, restoration after distance culling, collision bounds and both aisles. Provisional quality rises from 60 to 65/100. The opaque glazing, missing seats and smooth tread still limit realism.
