# Emergency doctor SUV seating

Reference for seat contour and steering layout: [2020 XC90 brochure, page 10](https://autocatalogarchive.com/wp-content/uploads/2020/11/Volvo-XC90-2020-USA.pdf#page=10).
Dimensions refer to the game mesh, not a physical XC90. In tools/build_doctor_suv.py
the driver cushion centreline is 433 mm left of centre after import. Its centre
surface sits around 990 mm above the road. The lining ends at 878 mm. The
steering rim is an ellipse tilted toward the windscreen at the top.

Before the change the avatar used the generic location 113 mm right of seat
centre and had no visible seated leg pair. tests/doctor_seating.gd with
--visual switches Axel → Alma → Axel via the profile selector. Checked the
isolated driver and front seats in Linux GLES and both shoe bounds against
the floor, with palm positions on the corresponding sides of the rim.
The editable Blender master contains DoctorSteeringPivot and tapered spokes.
Re-export with `blender -b --factory-startup -P tools/build_doctor_suv.py -- --from-source`.
The procedural rebuild without that flag replaces the master with simpler trim.
Blender 5.3.1 produced identical GLB hashes on two exports from the master.
The grip test checks both palms within 1 mm in wheel space, fixed centre and
33° turns in both directions. Six Linux GLES views confirm hand movement.
[Škoda driver posture photograph](https://www.skoda-storyboard.com/en/models/the-school-of-snow-and-ice-driving/attachment/rovaniemi_winter-drive_2/)
informed the bent elbows. Both avatars sit 40 mm farther forward on the
existing cushion. The wrist follows the wheel normal and the palm tracks
the radial grip. At nine steering inputs per profile both elbows bend
20–80° from straight with the standard sleeve lengths. These bounds are
animation checks. The isolated view excludes
dashboard and door trim and cannot validate full interior clearance.
The ambulance now has 74 unused leg poses out of 75 in the driver test.

## Whole cabin surface check

Run from the project root using an isolated data directory.

```sh
export XDG_DATA_HOME=$(mktemp -d ~/.cache/ax40.XXXXXX)
godot-ng --headless --script res://tests/doctor_seating.gd -- --clearance
blender -b --factory-startup --python-exit-code 1 -P tools/doctor_clearance.py -- "$XDG_DATA_HOME"/godot/app_userdata/*/doctor.bin
```

Godot exports visible MeshInstance3D triangles in vehicle space, including
the dashboard and doors excluded from the side-view screenshots. The file
is local test data. Blender 5.3.1 checked 27 poses (Axel, Alma, Axel at nine
inputs each). Both hands contacted the steering mesh and the trousers
contacted the cushion throughout. No other triangle intersections appeared.
A duplicate steering surface marked as an obstruction failed the check.
The test does not measure penetration depth, fully enclosed parts, shader
deformation or clearance between the sampled inputs.

## Isolated current-main integration

The doctor-only runtime patch was reconstructed on an exact committed-main archive under `~/.cache/doctor-isolation-20261220/`. It adds the steering pivot and grip setup, tailored leg poses, profile-dependent seat height, and an exclusion that hides generic `CarLegs` when the doctor legs are shown. The editable Blender master is unchanged; `tools/build_doctor_suv.py` can export it with `--from-source`, and the matching GLB is included. This avoids publishing unrelated changes from the active dirty `main.gd`.

Pinned Godot NG `a1e61e917` passed `tests/doctor_seating.gd`, the 27-pose Blender full-cabin clearance, and the graphical seating test. Representative non-doctor scenarios `fire_engine_driver`, `ambulance_fittings`, `construction_truck_seating`, and `emergency_defaults` also passed in the isolated archive. [Axel at the wheel](../verification/doctor-axel-seat-20261220.png) and [Alma at a steering input](../verification/doctor-alma-steer-20261220.png) show the seated positions. The active game also passed `doctor_seating.gd` after the generic-leg exclusion was applied. No FPS change or Windows result is claimed.
