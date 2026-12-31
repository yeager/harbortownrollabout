# Duplicate parts on parked wheels

The parking code in 5d672cbd found every mesh below a pivot and duplicated each mesh with its children. The pickup tyre already contained the tread and brake rotor. The rally tyre already contained the sidewall rings and valve. The second copy had the same mesh and pose. Relative transforms computed along a second path could differ by floating-point rounding.

Walk through mounting nodes and stop descending once a visible mesh has been copied. Keep the descendants on that copy. The hidden fixture used for background loading requires local visibility checks. A visibility check against the entire tree would remove every wheel in that fixture.

## Inventory

On the standard selection of 21 fitted parking spaces, compare visible mesh resources and approximate global transforms within each wheel. Count each repeated mesh once per extra occurrence. Triangle counts here use full resolution, before culling and level selection.

| Vehicle | Visible wheel meshes before → after | Duplicate meshes removed | Duplicate triangles removed |
| --- | ---: | ---: | ---: |
| Crew cab pickup | 152 → 88 | 64 | 26,256 |
| Rally coupe | 196 → 120 | 76 | 17,264 |

Counts for the other 18 four-wheel rigs were unchanged. The vacuum truck has a separate eight-wheel path outside this inventory. The gallery regression checks one tread and rotor per pickup wheel, and two sidewall lines and one valve cap per rally wheel. It checks both the background fixtures and copies made after driving from exterior and cockpit views.

## Rendering

Godot NG 26443087b on Linux, Compatibility with llvmpipe, 960 × 760, seed 74, daylight, adaptive resolution disabled. Enable all parked vehicles and parked shadows, wait for the background queue to drain, and freeze the simulation. Compare separate runs from identical poses with a 48° field of view. Place the camera at local (−4, 1.9, −6) looking at (0, 0.8, 0), then look at the first hub from 1.6 m outboard, 0.24 m up and 0.58 m forward.

OpenCV found seven identical RGB pairs across the pickup, rally coupe, classic coupe and estate. Five pixels changed in the pickup hub view, with a maximum channel difference of two out of 255. A wall obstructed the pickup overview at its normal bay. Exclude that view from visual approval.

For an unobstructed comparison, place the pickup at XZ (−130, 2.35) at road height, yaw −90°. Restore the extra copies on the corrected wheel trees and toggle only those copies. The front three-quarter pair differed in two pixels by one level. The rear pair matched exactly. In the closer wheel pair, 42 out of 729,600 pixels changed, two by more than 12 levels. The maximum difference was 31. The tread, rim, rotor and spokes remain visible. The tyre shoulder still looks angular. Leave the existing model scores unchanged.

![With extra copies on the left and corrected wheels on the right](../verification/parked-wheel-copies.jpg)

## Alternating runs

Recreate the removed descendants alongside the corrected trees. Toggle only the 140 extra copies. Alternate ABBA BAAB BAAB ABBA where A shows the copies. Allow four settling frames, then time 12 frames through frame_post_draw in each block. Use the same camera offsets as the overview captures. The pickup numbers describe an obstructed view, useful only for measuring redundant submissions. Counters below are steady readings during timing, separate from the screenshot runs.

| Camera | Draw calls A → B | Primitives A → B | Median block mean ms/frame A → B | Faster pairs |
| --- | ---: | ---: | ---: | ---: |
| Pickup bay | 1,415 → 1,351 | 906,809 → 885,781 | 134.823 → 132.884 | 4/8 |
| Rally coupe | 5,922 → 5,706 | 1,083,000 → 1,048,996 | 197.773 → 195.180 | 5/8 |

The draw and primitive counts were stable in all blocks for each state. Frame times varied too much to establish an FPS improvement. These are software-rendered Linux measurements. Radeon gameplay and Windows still need separate tests.

The isolated gallery run passed 21 parking fixtures and 44 driving choices with the published models loaded.

```sh
HARBORTOWN_VEHICLE_BODIES="$PWD/vehicle_bodies" python3 tools/run_godot_scenario.py --timeout 650 -- godot-4.8 --headless --script res://tests/vehicle_gallery_drive.gd -- --local-bodies
```
