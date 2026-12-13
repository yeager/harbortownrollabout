# Shared road traffic contacts — 2026-12-13

## Reproduction and cause

The user's fire-engine/BMW/post report was correct. The installed Godot 4.8 RC 2 game chase reproduced it. An independent regression failed at simulation frame 115 with 0.16284 m footprint penetration into `traffic_suv_silver.glb`. The earlier renderer recordings contained only `main.traffic_data`; they omitted `tram.road_cars` and cannot establish collision-free traffic or complete traffic-state equivalence.

The avenue controller removes its two SUVs from the main registry. Main city traffic therefore did not brake for the BMW although the BMW saw the fire engine. Several neighbourhood rectangles also cut the reserved tram median at avenue corners instead of using the visible curved carriageways. City traffic did not check standing post supports. Finally, lamp placement tested integer block coordinates with membership in an array of float coordinates: `-420 in [-420.0, -150.0]` is false in this engine, while numeric equality is true. That selected a 5.65 m rather than 9.8 m verge and put lamp 80 into the long body's swept path.

## Change

Main collision, yield and junction checks now include visible avenue cars. Routes touching the outer avenue corners use the tram controller's sampled carriageway centreline and 6 m lane offset. Startup reprojects those vehicles and separates their initial footprints; route provenance remains in metadata. The rest of the neighbourhood routes retain their original construction.

AI braking and turning-body checks reuse the existing street-fixture spatial grid for standing supports; broken fixtures cease blocking. Only nearby curved conflicts sample the future oriented route; straight/distant checks retain the inexpensive gap result. Yielding avenue cars continue around a bend until a responding long vehicle has room to straighten. Explicit numeric equality places avenue lamps at their intended verge.

No mesh/material redesign or native physics-engine change is needed for this reproduced issue. Placement reference reviewed independently: [Stolpsystem Sjöstad, Rundquist](https://rundquist.se/stolpsystem-sjostad/) and its [illustrated system sheet](https://rundquist.se/wp-content/uploads/2014/08/en-stolpsystem-sjostad.pdf). Existing lamp geometry is retained; the reference supports treating the street lighting as roadside infrastructure, not an exact dimensional reconstruction.

## Verification

Installed `godot-4.8`, fresh scenario user data:

- `tests/traffic_network_contacts.gd`: 480 ordinary game updates, fire engine travels 23.6664 m, no footprint overlap with independent avenue cars or standing supports. The complete revised fire circuit is checked against the median/sidewalk and every nearby standing support at 0.5 m intervals. Controlled independent BMW and post tests require braking, no contact, and resumed progress once the obstacle hides/breaks.
- `tests/traffic_turn_body.gd`: oriented traffic/parked/player clearance and free/parallel passage pass. Integration permits preventive braking before a remaining clear prefix; the direct positive-safe-prefix test remains.
- `tests/emergency_traffic.gd`: passed after route/yield changes.
- `tests/junction_queue.gd`: full scenario passes, including 2,790 grid comparisons, bridge queues, cyclists, moving/return trams, loaded recovery and safe reverse. Historical depot fixtures now explicitly reconstruct their old local circuits. An outlet that is already released by preventive braking need not also reverse; the separate blocked-queue test still requires a reverse.
- `tests/tram_meetings.gd`: passes three meetings, door/platform and explicit obstacle/release checks. This timetable scenario advances only the tram controller; it now removes frozen city-traffic fixtures rather than leaving reprojected cars permanently stationary at crossings. Normal mixed traffic is retained in the new contact scenario.
- Graphical installed-engine chase: exit 0, 480 focused frames, actual followed fire-engine progress 23.6664 m and player progress 52.6325 m. Both traffic registries are now recorded. Frames 180 and 300 reviewed: BMW separated ahead, long body follows curved roadway and clears posts. Capturing/asserting this diagnostic adds overhead; it is not an FPS benchmark.

The full-route audit first failed at lamp 80, depth 0.04138 m; numeric placement fix makes it pass. Earlier failed diagnostic/test-fixture iterations are retained in the local cache, not counted as passes. Small animated bicycle visual extent differences were logged by the diagnostic and remain outside this fire-engine collision fix.

## Scope and limits

This verifies the reported default fire-engine event and controlled obstacles, not every vehicle/city interaction. No Windows RTX 4060 performance result is established. Native shadow multi-draw remains an isolated, off-by-default engine experiment: 819–3,044 fewer shadow commands per frame, but the first pair measured 35.893/36.5945 ms off/on. It must not be enabled as a claimed optimization. No install, package, commit, push or release was performed for this change.

Raw logs, full trace, state records, before-source backups and the selective patch remain under the owned local cache `~/.cache/harbortown-tests/ng-focus-hv2nqkth/pairedmodels/`.

## Release 0.3.2 integration

The isolated release checkout integrates the contact/route changes and regressions, retaining its original parked-obstacle query rather than importing an independent center-cache optimization. Existing depot/timetable tests retain controlled fixtures; the two new mixed-traffic/body-turn scenarios run in the final package gate. Verification against this exact clean source is pending. The roadside placement reference was independently looked up again during integration: [Rundquist's Sjöstad system](https://rundquist.se/stolpsystem-sjostad/). No mesh/material redesign is included.
