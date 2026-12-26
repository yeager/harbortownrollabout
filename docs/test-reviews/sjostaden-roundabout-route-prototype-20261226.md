# Isolated Sjöstaden roundabout route prototype, 2026-12-26

## Decision

**Do not integrate.** The local prototype routes normal and wide vehicles around a 4 m island at the existing `(-330, 0)` four-way junction, but it is unsafe for newly planned routes from close approaches. A simple articulated-vehicle bypass is not reachable with the current directed-start graph. The active source tree was not edited.

## Source and geometry

- Baseline: active `main` at `c6e2dfda` when copied, pinned Godot NG `26443087b` (`4.8.stable_harbortown2`).
- Candidate code: `project/scripts/street_route.gd`; source diff: `street_route.patch`. This is a detached copy under the local cache.
- Route template: centre `(-330, 0)`, 4 m raised island, 14 m driveable apron, 18 m approach transitions, 10 m circulating lane radius, 10.3 m right-turn radius. It inserts local cubic/arc lane points while retaining the existing AStar graph for other streets.
- Delivered `city_bus.glb` bounds measured from transformed glTF accessors: 2.97 m wide × 10.72 m long. Its 6.06 m wheelbase and 33° steering limit imply a minimum theoretical turning radius of about 9.33 m. The 10 m ring and 10.3 m right arc provide a small steering margin. Sampled oriented bus rectangles at the four basic maneuvers had at least 0.97 m clearance to the island (right turn), no corner outside the existing 9.6 m road strips plus 14 m apron, and minimum polyline turning radius about 9.99 m on the ring. This is a geometric proxy, not a live drive or collision test.

## Pinned headless checks

Each final check used separate fresh absolute `XDG_DATA_HOME`, `XDG_CONFIG_HOME`, and `XDG_CACHE_HOME` beneath this directory.

| Check | Result | Evidence |
| --- | --- | --- |
| Four incoming × four outgoing directions, normal and `wide_turns` | 32/32 paths reached their goals without centerline entering the 4 m island; closest template centreline was 7.59 m | `final-probe.log`, `project/tests/probe.gd` |
| Cached `driving_path` replay every 0.5 m along all 16 maneuvers | No path-first-point gap above 1 m and no cached path growth/teleport | `final-cache_probe.log`, `project/tests/cache_probe.gd` |
| New route request from 3, 5, 8, 12, 16, 18, or 20 m on each approach | **68/112 failed**: for a predecessor within 18 m, fallback to the old lane path can cross the island | `final-near_probe.log`, `project/tests/near_probe.gd` |
| Articulated bypass by disabling the junction node in AStar | **16/16 failed** from 30 m: directed departure connects only to the now-disabled forward node, so no route remains | `final-bypass.log`, `project/tests/bypass.gd` |

The cache test covers continuous progress while the goal stays fixed. It does not cover changing a map destination during circulation, save/resume inside the junction, manual reverse, or player driving accuracy.

## Articulated limit and site survey

The playable Peterbild glTF has a separate 7.91 m tractor and 12.97 m trailer. The trailer bogie is about 9.885 m behind its hitch, which is 2.93 m behind the tractor reference; `vehicles/semitrailer.gd` clamps articulation to 35°. A simple steady circular sweep of these delivered bounds reaches 35.98° at tractor-centre radius 21 m, 34.28° at radius 22 m, and outer body radius about 23.88 m at radius 22 m. See `trailer_probe.py`. The sweep is a kinematic approximation, not the game's exact trailer simulation. It shows why the 14 m junction is not a suitable articulated route.

The least occupied larger site found by source survey is roughly `(-310, -70)`, between the eastern villa and heavy-recovery yard. The north city wall at z=-92 and Workshop road at z=-48 leave 44 m of depth, less than the roughly 49–50 m paved diameter needed for articulated circulation with margin. Moving the centre toward z=-80 would require expanding the north city boundary by at least 14 m plus constructing two new connectors and replacing the existing through-street graph link. Other south/east candidate land is occupied by work sites, quay buildings, tower, water, or the perimeter. See the preceding route survey at `/home/yeager/.cache/ht-roundabout-route-probe-20261226/REPORT.md`.

## Integration requirements if resumed

1. Replan safely when the vehicle starts or changes destination within an 18 m approach, including a save/resume at the roundabout and on-foot map selection. Do not retain the old-center fallback.
2. Provide an articulated bypass from upstream junctions, with route continuity for Peterbild/Airstrim missions and manual arrival handling. Disabling the centre node after a directed departure is too late. Alternatively choose a genuinely large, verified new site.
3. Keep the raised island collision exact for driving, walking, and trailers. `main.gd` has a radial trunk obstruction path around lines 4182 and 22625, but walking/trailer `trunk_bounds` use square AABBs and need a round-island audit.
4. Verify scene paving, sidewalks, nearby building/lamp bounds, pedestrian crossings, AI traffic, steering and full-body clearance for every playable vehicle, season/night heart visibility, save/resume, and matched scene frame cost. No FPS or Windows claim follows from these headless probes.

No branch, PR, push, release, or active source modification was made.
