# Northern roundabout site survey — 2026-12-26

Status: source-only feasibility survey. No road or island was added to the active city.

The small junction at (-330, 0) remains unsuitable: a near-start route pilot found 16/112 starting pivots inside the proposed island and 48/112 delivered-bus poses overlapping it. Even external direct joins had curvature much tighter than the bus can steer. An isolated route-cache deferral passed 2,528 sampled in-turn goal changes without a first-point gap or island crossing, but it does not solve saved poses, fresh replans, or articulated vehicles. The roundabout is not ready to activate.

A larger northern site may fit the articulated vehicle. A source-space survey placed a 27 m paved radius and approximately 11 m island at (-330, -120), with a north perimeter near z=-160. A separated tractor/trailer proxy on a 23 m tractor path produced 32.74 degrees of peak articulation (below the game's 35-degree clamp) and a 24.87 m outer body radius. These are steady-turn estimates, not live entry/exit or collision proof.

The proposed south arm would extend the existing x=-330 road and use its current tram crossing at z=-48. West and east arms could connect to the existing z=-48 road near x=-465 and x=-105, outside the tram loop. The plan adds about 495 m of road centerline and requires swept checks at both 90-degree bends and T junctions. Named villa, yard and track-tamper footprints appear clear in source coordinates; street furniture, parked vehicles and delivered scene bounds still need inspection.

An isolated pinned-engine route pilot then generated nine geometric approach/exit paths with a 23 m circulating centerline, 35-degree transitions and 16 m cubic handles. All nine cleared the 11 m island and kept a kinematic trailer proxy under the 35-degree articulation clamp, but **all nine** had bus and articulated body corners outside the R27 paved disc plus ordinary road strips. The south/east transition's sampled corner envelope reached about 34.39 m radial distance. The existing connector bend template has an approximately 2.476 m minimum centerline radius, below the bus's 9.33 m theoretical steering radius. These are geometry proxies, not gameplay route or pavement acceptance. Widened entry/exit flares and newly designed connector curves are required.

A follow-up analytic paving pilot fitted the 697 sampled off-pavement body corners inside provisional R35 flare sectors spanning 25 degrees around the three approaches. Two pinned-engine 25 m quarter-circle connector templates had about 24.9 m minimum sampled curvature and below 30 degrees of transient trailer articulation in both directions. The west T connection toward the tram-side street remains unresolved, and none of these templates is an actual right-hand lane or live vehicle route.

An alternate east-annex site near (220, 0) appeared to need less new road, but its own nine-route pinned pilot rejected the compact layout. The west-to-south articulated proxy reached 39.498 degrees against the 35-degree clamp. All nine trailer sweeps and eight bus sweeps left its R35 disc plus ordinary connector paving. Widening the northern connector to a 16 m road would push its sidewalk beyond the current north wall. Neither annex has passed full-fleet route and site gates.

Moving the north city edge also affects ground and grass, water and quay endings, perimeter walls, the aerial map, road signals, pedestrians, AI traffic, missions and saves. The ground-work image alone would gain about 2.64 MiB before GPU copies. A live prototype must pass all-fleet driving and foot clearance, winter/night heart graphics, and guarded AMD frame-cost checks before integration. Linux measurements would not establish Windows performance.

Private reproducible pilots: `/home/yeager/.cache/ht-roundabout-north-district-20261226/REPORT.md`, `/home/yeager/.cache/ht-roundabout-near-start-20261226/REPORT.md`, `/home/yeager/.cache/ht-north-route-pilot-20261226/REPORT.md`, `/home/yeager/.cache/ht-north-paving-curves-20261226/REPORT.md`, and `/home/yeager/.cache/ht-east-route-pilot-20261226/REPORT.md`. The route pilots used the pinned Godot NG build. None changed active project files.

## Western connector check on 7ca7e787

On pinned NG 26443087b, start a fresh game and inspect the initial parked bounds with the default vehicle selected. The proposed x = −465 straight between z = −95 and −73 conflicts with both rows of traffic at z = −76. Each lane centre at the usual 2.35 m offset crosses a parked vehicle's collision footprint.

| Parked index | Home X | Footprint X range | Footprint Z range | Proposed lane X |
|---|---:|---|---|---:|
| 71 | −468 | −469.235 to −466.765 | −78.605 to −73.347 | −467.35 |
| 72 | −462 | −463.269 to −460.731 | −78.647 to −73.307 | −462.65 |

The north street has a second constraint. Calling StreetRoute.path from (−510, −48) to (−330, −48) with eastward heading returns consecutive points (−420, −45.65) and (−420, −42). Reversing the route and heading returns (−420, −54) and (−420, −50.35). The 3.65 m shift at a single X coordinate creates two right angles in either direction. This is path output only. It does not show how an actual driver follows the path.

Reject the x = −465 proposal as drawn. A more westerly bend still needs a swept approach, verified parking and museum clearance, and a gradual transition to the tram-side lanes. Keep existing parking and roads unchanged during investigation.

## Northwest tram bend clearance

A pinned Linux headless probe on 7ca7e787 placed each full-length tram at 0.1 m intervals along the northwest bend. Both trains had three sections and four bogies. The probe transformed section rectangles using the same dimensions as `rail_bounds()`. A separating-axis test compared these rectangles with bus, tractor and trailer footprints sampled at 0.1 m along the proposed paths. This checks possible conflicts independently of vehicle timing.

The 30 m smoothstep starting at x = −420 cleared nearby static solids but overlapped the outer tram envelope westbound. On the straight, a 6 m lane offset leaves 2.75 m between centres. The tractor and tram need 1.5 + 1.325 = 2.825 m before adding any margin. All six initial tapers failed. Five earlier tapers ending at x = −404 with a 6.5 m offset still overlapped by about 0.02 m near the curve and left the current road surface.

One westbound geometry candidate passed the local outer-track and proposed pavement checks. Interpolate each interval with cubic smoothstep in increasing x, holding the endpoints outside each interval. Subtract the lane offset from z = −48.

| Distance north of street axis | First transition | Second transition |
| --- | --- | --- |
| Lane centre | 2.35 to 6.8 m over x = −428 to −404 | 6.8 to 6.4 m over x = −398 to −378 |
| Pavement edge | 4.8 to 9.2 m over x = −429 to −418 | 9.2 to 8.4 m over x = −396 to −376 |

Minimum sampled separating-axis gap was 0.255 m. Sampling 200 points per vehicle edge between x = −443 and −374 gave 0.444 m minimum remaining pavement along z. The frontage at z = −58.9 leaves only 1.7 m beyond the widest proposed pavement. Check pedestrian space, signs and actual vehicle steering before using this profile. The 6.4 m straight offset also needs to connect safely to the rest of the avenue.

Eastbound paths crossed both tram envelopes. Resolve priority and stopping distance for a full articulated vehicle before enabling any new route. This experiment changed no game geometry or navigation.
