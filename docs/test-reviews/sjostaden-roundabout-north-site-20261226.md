# Northern roundabout site survey — 2026-12-26

Status: source-only feasibility survey. No road or island was added to the active city.

The small junction at (-330, 0) remains unsuitable: a near-start route pilot found 16/112 starting pivots inside the proposed island and 48/112 delivered-bus poses overlapping it. Even external direct joins had curvature much tighter than the bus can steer. An isolated route-cache deferral passed 2,528 sampled in-turn goal changes without a first-point gap or island crossing, but it does not solve saved poses, fresh replans, or articulated vehicles. The roundabout is not ready to activate.

A larger northern site may fit the articulated vehicle. A source-space survey placed a 27 m paved radius and approximately 11 m island at (-330, -120), with a north perimeter near z=-160. A separated tractor/trailer proxy on a 23 m tractor path produced 32.74 degrees of peak articulation (below the game's 35-degree clamp) and a 24.87 m outer body radius. These are steady-turn estimates, not live entry/exit or collision proof.

The proposed south arm would extend the existing x=-330 road and use its current tram crossing at z=-48. West and east arms could connect to the existing z=-48 road near x=-465 and x=-105, outside the tram loop. The plan adds about 495 m of road centerline and requires swept checks at both 90-degree bends and T junctions. Named villa, yard and track-tamper footprints appear clear in source coordinates; street furniture, parked vehicles and delivered scene bounds still need inspection.

Moving the north city edge also affects ground and grass, water and quay endings, perimeter walls, the aerial map, road signals, pedestrians, AI traffic, missions and saves. The ground-work image alone would gain about 2.64 MiB before GPU copies. A live prototype must pass all-fleet driving and foot clearance, winter/night heart graphics, and guarded AMD frame-cost checks before integration. Linux measurements would not establish Windows performance.

Private reproducible pilots: `/home/yeager/.cache/ht-roundabout-north-district-20261226/REPORT.md` and `/home/yeager/.cache/ht-roundabout-near-start-20261226/REPORT.md`. Both used the pinned Godot NG build for their isolated script gates. Neither changed active project files.
