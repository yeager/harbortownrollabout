# Aircraft towing tractor

The [AERO Specialties TMX-550 specifications](https://www.aerospecialties.com/product/tld-tmx-550/) give an envelope of 8.830 × 2.980 × 1.755 m. The [side view](https://www.aerospecialties.com/wp-content/uploads/2018/06/TMX-550_01.jpg) guided the low white ballast body, wheel arches and rear steering platform. The [working view](https://www.aerospecialties.com/wp-content/uploads/2018/06/TMX-550_02.jpg) and [rear detail](https://www.aerospecialties.com/wp-content/uploads/2018/06/TMX-550_03.jpg) guided the hazard stripes, dark vents and coupling. Wheelbase, tyre dimensions and panel layout are estimates. No manufacturer markings are used.

![Godot studio and museum views](../verification/aircraft-tug.jpg)

Rebuild with Bob 1.3.1 and Blender 5.3.1 from the project root.

```sh
work=$(mktemp -d)
bob eval --strict tools/aircraft_tug.pipe --out "$work/ballast.glb"
blender -b --python-exit-code 1 -P tools/aircraft_tug.py -- "$work/ballast.glb" "$PWD/vehicles/aircraft_tug.glb"
```

The museum displays the tractor at full scale. Four wheel meshes are separate. The static body uses seven materials and the complete model has 23,616 triangles. Godot NG 26443087b on Linux Compatibility confirmed the dimensions. The museum test checks wheel contact, collision and the adjacent visitor route. The tractor is a static exhibit. There is no towing simulation or driving controller.

Provisional 60/100. The proportions and towing equipment read clearly. The opaque cab glass, plain side panels, simplified wheel tread and unverified control layout limit the score.

## Cab and wheels

[Original left and revised right](../verification/tugpair.jpg). The reference side view above informed the rounded shoulder and recessed steel wheel. Front and side glazing now reveals two seats and a steering wheel. Seat dimensions, steering position and circumferential grooves are estimates. The rear bulkhead remains solid. Detail rises to 75 and material to 65, setting the provisional score at **65/100**.

The revised mesh has 20,304 triangles versus 23,616 originally. File size fell from 1,249,648 to 752,912 bytes. The museum test passed with unchanged bounds and tyre contact.

On Linux Godot NG 26443087b Compatibility with eight llvmpipe workers at 960 × 760, the isolated original and revised meshes ran in ABBA order with four settling and twelve timed frames per block. Repeat captures matched within each state. Draw counts remained 71, 36 and 73. Mean ms/frame changed from 16.79 to 16.52 for the overview, 15.75 to 15.45 for the wheel and 16.05 to 15.94 for the cab. The differences are small and do not establish a citywide gain.
