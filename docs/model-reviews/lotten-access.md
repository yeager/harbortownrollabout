# Lotten passenger access

The [Hammarby Sjöstad presentation, page 75](https://www.forum15.org.il/uploads/n/1621750554.3956.pdf#page=75) shows the enclosed wheelhouse, exposed upper railings, fenders and flags. The [Lotten profile in Skärgårdsredaren, PDF page 11](https://skargardsredarna.se/wp-content/uploads/2022/03/skargardsredaren-02-2021.pdf#page=11) and [Steffe's M/S Lotten photograph](https://www.flickr.com/photos/steffe/51216664482) provide additional vessel references. The game uses a custom twin-ended layout, taller passenger spaces and an external companionway. The dimensions below belong to the game.

![Imported Lotten geometry in Godot NG with both boarding gates, the saloon, companionway, wheelhouse and upper promenade](../verification/lotten-access.jpg)

These are isolated Godot model views with the pivots posed for inspection. The game supplies the passenger floor, seat cushions, passengers, controls, skipper, navigation lighting and quay connections at runtime.

## Geometry and navigation

All coordinates are ferry-local Godot metres. Blender uses Z up and its positive Y corresponds to negative Z here.

| Reference | Position (X, Y, Z) |
|---|---|
| Lower deck reference | 0, 0.680, 0 |
| Promenade deck reference | 0, 2.785, 0 |
| Wheelhouse deck reference | 0, 2.800, 0.460 |
| Stair bottom reference | 1.135, 0.680, 5.720 |
| Stair top reference | 1.135, 2.785, 3.790 |
| Wheelhouse door reference | −1.000, 2.800, 0.460 |
| Bow gate pivot | −0.840, 0, −6.060 |
| Stern gate pivot | −0.840, 0, 6.060 |

The gates rotate inwards from zero to `signf(pivot.position.z) * PI / 2` around local Y. The 1.612 m leaves park against the port side. Each is a single mesh with integral spindles. Fixed hinge and latch hardware stays on the posts. The boarding door panels are permanently retracted, leaving 1.597 m between their inner edges. Fourteen seat backs flank a 1.72 m aisle. The stern starboard panel is recessed to make room for the stairs.

The lower overhead starts at 2.605 m, giving 1.925 m of headroom. The stairway has nine intermediate treads with yellow nosings, ten rises, two stringers and two handrails. The treads span X 0.759 to 1.511. Each 210.5 mm rise advances 193 mm, enough for the 180 mm player capsule to clear the next step. The opening through the overhead and shelter roof ends at Z 3.890, overlapping the final tread edge at 3.8765. A shallow sill spans the 15 mm change in floor height at the wheelhouse entrance. Above, the life rafts sit in two central stacks, leaving the port passage open to the benches. The wheelhouse has five individual panes around an open port entrance centered at Z 0.460. The roof underside is at 4.700 m, giving 1.900 m of headroom. Shorter mast supports and whips keep the original 5.45 m flagstaff envelope. Both rotating radar caps now use a separate finish, keeping them out of the static hardware batch.

## Build and evidence

Astra 6.3 modeling pass on game source 06bcfdf420eff3ddba669459d75e5700b86f321f with [Bob](https://github.com/Bndrwe/bob) 0.1.5, Blender 5.3.1 and pinned Godot NG 26443087b. Run in a disposable checkout with fresh absolute XDG data, cache and config paths for each Godot invocation.

```sh
blender -b --factory-startup --python-exit-code 1 --python tools/build_ferry.py
godot-ng --headless --import
godot-ng --headless --script res://tools/build_lotten_batch.gd
godot-ng --headless --script res://tests/ferry_passenger.gd
```

The GLB contains 661 meshes, 665 material primitives, 18 materials and 155,804 unique triangles, up from 150,284. Each gate has 1,248 triangles. The companionway has 396 tread, 252 nosing, 40 stringer and 2,088 handrail triangles. The notched roof has 92 triangles, the overhead has 344 and the wheelhouse threshold has 44. Each pilot pane has 12. The regenerated galvanised batch has 296 parts, 53,579 vertices and 48,176 triangles. The GLB SHA-256 is `eba1f42ca6e2fb55e34efdb1cd1663714a52410e89cc5263161fd4b5c1ac73e9`. A separate export from the saved scene matched geometry, normals, topology and hierarchy. Hull UVs varied by at most 0.000000060.

The full Blender game-profile check passed with zero errors. The 423 warnings are 391 rigid end-cap or planar n-gon reports, 20 hidden face contacts at joined fittings, six stacked UV reports on unbaked materials, five coincident-vertex reports on lettering and coaming seams, and the below-water keel origin. These are accepted for this rigid, unbaked model. Six-angle material, random color and wire views were reviewed.

In Blender, one-degree gate sweep samples found contact only with the intended hinge posts and collars. Nine longitudinal rays cleared the saloon, 30 overhead samples cleared the stair path and nine lateral rays cleared the port entrance. Godot imported the six reference points and both pivot poses.

## Integrated walking route

![The player partway up the staircase, on the promenade and inside the wheelhouse with both helm orientations](../verification/lotten-walk-route.jpg)

These views use the integrated game with a diagnostic camera and the simulation clock stopped. The probe advanced the real ferry walking controller in 10 ms increments. The two characters completed the entire outward and return route with the helm at both 0° and 180°. Their measured collision heights including head allowance were 1.798 m and 1.603 m. The taller avatar also passed floor and capsule checks at 1 mm intervals along the full route in both directions. The stair top and wheelhouse door probes returned 2.785 m and 2.800 m respectively.

The path started on the stern deck at X 0, Z 5.20, crossed to the starboard stairs at Z 5.79 and climbed along X 1.135. It traversed the promenade at Z 3.28, followed the port walkway at X −1.414, entered the wheelhouse at Z 0.67 and turned at X −0.75. It then crossed behind the helm along Z 1.30 to X 0.68 before retracing the entire path. This tests geometry and walking independently of docking, live camera behavior, prompts and trip timing. Both visual checks used Mesa llvmpipe. Hardware frame cost remains unmeasured.
