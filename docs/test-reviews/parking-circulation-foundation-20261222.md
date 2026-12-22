# Parking circulation foundation — 2026-12-22

## Scope and result

An isolated prototype records stable ownership of three district parking bays for ordinary road cars (fleet IDs 7, 8, 9), plus a surveyed vacant bay at (-280, -65). A runtime experiment moves vehicle 7 only between its home and the vacant bay. It uses a 42 m outward Curve3D via z=-53 at 2 m/s, waits 90 s before departure and 180 s before return, pauses for static, traffic, tram, player or walker obstacles, and persists the route distance and bay owner in the checkpoint. A seated driver appears only while moving. This is **one vehicle of the road fleet**, not the requested full-fleet circulation.

The functional and graphical experiment passed, but the comparable AMD performance run increased median frame time. Do not publish this runtime experiment as an FPS improvement or as completion of the full-fleet request.

## Verification

- Pinned Godot NG build 2 (`26443087bfe952f18f84f3a1973f9c3bd2ad66eb`), isolated fresh import and XDG profile.
- `tests/parking_circulation.gd`: ownership, vacancy transfer, stable ID, snapshot restore and invalid duplicate ownership passed.
- `tests/parking_bay_probe.gd`: 0.1 m samples of the outward 42 m route and reverse 44.61 m route found zero overlaps with other parked cars, buildings, roadside solids and shop road bounds. An initial z=-57 path collided with the signpost AABB at (-296.08, -57.88), so the route crosses at z=-53.
- `tests/parking_circulation_game.gd`: moved with live traffic updates, saved and resumed at 20 m outward and on reverse, saved and resumed at the destination, returned to home, departed again, and entered as stable fleet ID 7. The driver's Face AABB stayed below the vehicle roof.
- `tests/parking_circulation_visual.gd`: X11 image `/tmp/parking-circulation-mid.png` was inspected; the driver is seated below the roof and the car rests on the paved lane near (-290, -53). The proposed spare location is not yet a marked, reviewed parking stall, and no long natural-play visual sweep was done.

## Seeded AMD performance comparison

The same 120-frame fixed route and camera ran in control/candidate/candidate/control order, each with a fresh XDG profile, seed 74 and pinned build 2. All 480 frames had focus and the player endpoint matched. The moving car changes the image, so pixel parity is not expected.

| Run | Median frame | Median draw calls | Median objects | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Control A4 | 10.268 ms | 3501 | 4123 | 403,196 |
| Candidate B4 | 11.578 ms | 3552 | 4174 | 411,831 |
| Candidate B5 | 11.439 ms | 3562.5 | 4184.5 | 412,171 |
| Control A5 | 10.276 ms | 3522.5 | 4146.5 | 403,537 |

The candidate was 1.17–1.31 ms slower by paired medians and added roughly 50 visible objects/draws and 8,600 primitives. A separate seeded candidate with the moving driver's meshes hidden had 11.670 ms median, 3,529 draws and 407,100 primitives. The driver accounts for much of the geometry but hiding it did not remove the frame-time increase in that single run. This Linux comparison does not establish Windows performance.

## Current game dependencies

- `scripts/main.gd` creates every drivable road display in `parked_cars`, indexed by `VEHICLE_SCENES_ALL`. Entry hides that display and shows `ambulance` with the same fleet index. Exit reverses the exchange.
- `_depot_bay()` and `_park_at_home()` place the fleet. Every district row is fully occupied. Starting or resuming a game restores all parked displays to home. The current checkpoint stores the selected vehicle's pose, plus a special mixer pose, and `tests/profile_resume.gd` expects the other vehicles at home.
- `_update_traffic()` operates on separate `traffic_data` rigs following `Curve3D` circuits. It accounts for vehicles, pedestrians, signals, trams, parked bounds, bridges, and emergency pull-over. A moving parked display would need comparable safety checks and route state.

## Fleet categories for extension

| Category | Examples | Required parking policy |
| --- | --- | --- |
| Ordinary road cars | IDs 7, 8, 9 in the western district row | Explicit vacant bays, road route, safe departure and arrival, save ownership |
| Emergency and service road vehicles | Ambulance, police, fire, taxi, refuse, recovery | Preserve mission availability, station access, equipment state, and response paths |
| Large articulated and work vehicles | Bus, tipper, road mill, mixer, timber truck, hooklift | Dedicated sized depots and trailer/attachment clearance |
| Small specialty vehicles | Mopeds, snowmobile, mower, shopping trike | Separate path/parking geometry and rider state |
| Construction and farm equipment | Excavator, skid steer, combine, loader, bulldozer | Remain at natural work sites until specialized routes exist |
| Water and rail vehicles | Boats and tram | Use berths and tracks, not road parking |

## Gates before gameplay activation

1. Add at least one measured vacant bay with enough footprint clearance for each vehicle class. Reject destinations that overlap static, road, rail, pedestrian, player, or mission obstacles.
2. Plan and sample paved departure, road, and arrival paths. Move gradually with the existing traffic clearance and yielding rules. Stop or abandon safely if a path becomes blocked. Never relocate a visible vehicle or one near the player.
3. Keep stable fleet IDs and selection semantics. Reserve active and mission vehicles; preserve attachments, wheel poses, lights, and sounds.
4. Persist bay ownership and any in-progress journey in the checkpoint, validate saved values, and restore without overlapping other cars or the player. Update profile resume tests deliberately.
5. Run long gameplay, checkpoint/resume, mission, collision, bridge, and graphical day/night views on pinned Godot NG. Compare performance with the current main build before broad activation.
