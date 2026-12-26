# Full-size Lisen boarding pilot — 26 December 2026

## Scope and references

This is a **private, one-landing feasibility fixture**, not an active game vessel or a second sailing. It rebuilds the [full-size static Lisen study](lisen-fullsize-pilot-20261226.md) so its four Bob 1.3.1 gate leaves remain separate delivered GLB meshes. The hull keeps the published 18.98 × 6.88 m dimensions from [Ressel's Lisen vessel page](https://ressel.se/ms-lisen/) and the independent [Skärgårdsredarna listing](https://skargardsredarna.se/fartyg/m-s-lisen/). The three sister-ferry photographs supplied by the user informed the white saloon, turquoise hull and open end decks; no photo pixels were copied. [Lotten's active walking system](../test-reviews/lotten-walkable-decks-20261222.md) remains unchanged.

The scratch source and complete log are at `/home/yeager/.cache/ht-lisen-boarding-slice-20261226/RESULT.md`. The fixture adds two pivoting fore gate leaves, a short docked ramp, a jetty pad and a lower-deck reference. It copies the production `ferry_walk.gd` collision and walking code, with only private extra dynamic-root names for the independently hinged leaves. A provisional deck lamp supports the night inspection view.

![Closed fore gate](../verification/lisen-fullsize-gate-closed-20261226.png)

![Open fore gate](../verification/lisen-fullsize-gate-open-20261226.png)

![Open fore gate at night](../verification/lisen-fullsize-gate-night-20261226.png)

## Measured result

- The delivered GLB has 12,068 base triangles across nine static material meshes and four separate gate meshes. The walking collision builder accepted 11,916 triangles after its normal floor/height filtering.
- The fore leaves rotated through 21 sampled positions. The production capsule query found the centre opening blocked when closed and clear when open for both tested body sizes. The transfer gate rejected closed boarding and admitted open boarding.
- Axel-sized (1.715 m) and Alma-sized (1.511 m, 0.88 scale) **proxy bodies** crossed the gangway and reached five supported lower-deck targets, ending near local z=+4.91 m. These are geometry-sized proxies, not the real character meshes, gait or input UI.
- Fresh absolute-XDG pinned Godot NG runs had no logged errors. The isolated headless run observed 1.75 ms to load and instance the GLB and 8.23 ms to build the local collision; the AMD OpenGL Compatibility run observed 2.86 ms and 14.21 ms respectively. These one-shot figures are not a controlled startup or frame-time comparison.
- Matched 1280 × 720 AMD views show the closed and open gate and a readable, provisionally lit night ramp. With the proxy hidden, the fixture rendered 15 draws / 11,904 primitives; with one visible proxy, 16 / 11,916. These include the scratch ramp and jetty. No live-city traffic, second-ferry memory, FPS or native Windows/macOS result is established.

## Integration blockers

### Eastern-quay landing survey

A scratch-only AABB survey found one candidate berth without disturbing Lotten's current docks or route. A stationary full-size Lisen centred at world X=80.5, Z=25 occupies X=77.06–83.94 and Z=15.51–34.49. A separate end-on platform at X=79–88, Z=36–39 leaves a 1.51 m hull/platform gap for a movable boarding ramp and meets the existing eastern promenade at X=87–93. Source-grounded plan clearances are 3.06 m to the east water edge, 9.71 m to the southern bridge, 21.01 m to a conservative Lotten route box, and 5.75 m from platform to the motorboat launch pier. The survey's repeatable assertions and full measurements are in `/home/yeager/.cache/ht-lisen-landing-survey-20261226/RESULT.md`.

The existing solid quay wall at X=86.75–87.25, rail at X=87.45–87.55 and coping stones cross Z=36–39. They need a deliberate pedestrian opening and re-batching; simply placing a platform there would block boarding. Scripted police patrol stops, marina berths and the motorboat berth lie outside the static footprint, but player-controlled boats can enter it. This geometry survey does not verify dynamic traffic, water-height/ramp slope, real Axel/Alma walking, or live-city startup and frame cost.

The active Lotten landing has a 6.32 m ship ramp end and 7.08 m jetty end, while Lisen's half-length is 9.49 m. At the current boat position and either landing, the full-size hull would overlap the existing end jetty by **about 2.5 m** longitudinally and intrude across its shore-side width. The landings, bridge and water clearance need a new spatial design. `scripts/ferry_walk.gd::restore` limits saved local positions to ±3 m across and ±7.1 m along, smaller than Lisen's usable full-size deck; vessel-specific bounds and legacy save handling are required.

The active game has one ferry actor and schedule. Real Axel/Alma walking at both ends, moving-gate sweep holds, deck and gangway collision in the city, boat/traffic yield, save/resume, startup/draw/memory/frame cost and graphics on each native platform must pass before Lisen can join the game. The vessel's silhouette and interior also remain below the requested 99/100 likeness goal.
