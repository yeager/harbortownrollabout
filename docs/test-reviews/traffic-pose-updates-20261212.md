# Avoid redundant traffic poses — 2026-12-12

Development-source changes; public 0.3.1 packages have not been rebuilt.

## Active change: scooter deck height

`_place_traffic()` previously compared a scooter's current elevated position with the bare road position. Every stationary placement first lowered the actor to the surface and then raised it by the scaled deck height. The final pose was correct, but it issued two opposing local transform changes through the rider/vehicle hierarchy.

The function now includes the deck offset in the target before comparing/assigning the position. It still samples the surface every time, restores externally changed height and applies current route, direction, scale and yield offset. Other vehicles still call the original bridge-alignment routine. No renderer, graphics quality, vehicle shape, collision rule or speed setting changed. This fix is active in ordinary gameplay; it is not another launch-flag experiment. A portable frame-rate gain has not been measured, and the reported Windows RTX 4060 lag remains unresolved.

## Active change: stationary boulevard cars

`tram._advance_road_cars()` also assigned the complete actor transform on every unblocked placement, including when a waiting car already had exactly the computed pose. It now assigns only when the Transform3D differs exactly. The comparison does not use a tolerance, so small valid movements remain applied. Wheel rolling, route-offset updates, braking, indicators and collision decisions retain their existing code paths.

A probe attached a local-transform observer to an actual boulevard actor. Ninety calls through the real advancement routine retained exactly the same pose but produced 90 notifications before the guard and zero after. The final probe also moved the route offset, verified that the changed pose was applied once, displaced the actor's height externally and checked that normal placement restored it. This is a second ordinary-game change, not a graphics switch.

## Verification

All scenarios use fresh user data and Godot 4.8 RC 2 through the isolated launcher.

A cache-local comparison retains the former function and calls both against the same actual game surface sampler. It verified **324 exactly equal Transform3D results**: three routes (a flat corner and both raised bridges), four rider scales, three lateral offsets and nine route fractions. The comparison also displaced both actors upward externally and verified that each implementation restored the same height.

A Node3D probe observes actual local-transform notifications. Ninety repeated stationary placements produced **180 notifications before versus zero after**. This measures avoided writes, not GPU time or a claimed city-wide FPS improvement. An initial smaller fixture passed 84 pose comparisons; its final print subtracted the wrong post-correction count. The retained expanded fixture prints the captured stationary counts directly and repeats the assertions across both bridges.

The ordinary scooter traffic-circuit scenario was run graphically in Compatibility with a final screenshot added by a cache-local wrapper. It retained the original route/lane, former-endpoint, helmet, sidewalk/yield and reverse-wheel/deck-height checks. Daylight/dry weather was selected for the final view. The complete scenario passed and exited successfully; the actual rider, deck/road contact and helmet were visually inspected.

The existing `tests/scooter_emergency_yield.gd` passed: the rider kept moving to a safe refuge, stayed off sidewalks and cleared the emergency vehicle without overlap. `tests/traffic_turn_indicators.gd` also passed its city/boulevard wheel and indicator checks, including positive/negative wheel travel on 11 city vehicles and four boulevard cars. Both scenarios exited successfully for the scooter change. The final `tests/traffic_turn_indicators.gd` and `tests/junction_queue.gd` both passed after adding the boulevard guard and exited successfully. The latter covers blocked/cleared junction exits, emergency traffic, reverse/deadlock recovery and tram clearance. These cover affected shared traffic behavior, not city-wide frame-rate measurements.

Local evidence under `~/.cache/harbortown-tests/`:

- `scooter-pose-write-probe.gd/.log` is the expanded reference/notification comparison; the earlier fixture/log remain as `scooter-pose-write-probe-initial.gd/.log`.
- `scooter-pose-route-render.gd/.log` and `scooter-pose-final-20261212.png` retain the graphical route check.
- `scooter-pose-emergency-yield.log` and `scooter-pose-traffic-indicators.log` retain the existing regression scenarios.
- `stationary-boulevard-pose-probe-initial.gd`, `stationary-boulevard-pose-before.log`, `stationary-boulevard-pose-probe.gd` and `stationary-boulevard-pose-after.log` retain before/after notification and changed-pose checks.
- `traffic-pose-indicators-final.log` and `traffic-pose-junction-final.log` record final shared-traffic regressions.

No new player-facing text or translation catalog changed.

## Separate cache-only investigation: hidden source seat leaves

This cache probe ran against `d3e40d901` before the scooter edit. The existing opt-in tram seat instances keep their original source nodes with zero render layers. A different diagnostic compared leaving those sources visible with additionally hiding only their **544 childless leaves**. Seat parents with live independent children remained visible. Group geometry/materials and all source layers stayed the same in both variants. No source helper was changed or enabled by default from this diagnostic.

The main callback was stopped and engine time scale set to zero. The actual articulated placement routine moved both three-body trains through the same 80 route positions in every sample block; the camera followed the same train body. This isolates repeated model placement in a city scene, not normal driving, traffic simulation or all native preparation costs. Each of two views used four ABBA/BAAB blocks with 60 warmup frames and 80 measured samples. Focus was checked at interval endpoints; this harness does not record a loss-and-regain between endpoints. The run completed 640 samples with all endpoints focused and a clean exit, using Forward+/Vulkan on Radeon Renoir at 960 × 600 in dry daylight.

| View | Layer-only → hidden-leaf setup CPU ms | Whole interval median ms |
| --- | ---: | ---: |
| Interior | 2.3560 → 1.8175 | 67.2245 → 65.1930 |
| Exterior | 2.3405 → 1.9115 | 35.6940 → 36.0855 |

Interior block medians were 66.7290 / 65.8590 / 64.8320 / 67.7405 ms; exterior blocks 37.1820 / 35.4470 / 36.4070 / 35.2645 ms. Both final image pairs were pixel-identical. Median submission/primitive counts were nearly equal rather than asserted equal: interior calls 26,326 → 26,331 with 3,736,940 primitives; exterior calls 15,824.5 → 15,825.5 with 2,385,597 → 2,385,616 primitives. Renderer counters refer to engine stages, not an exact replay trace.

The setup reduction supports investigating source-instance visibility during movement, but total frame time did not improve uniformly. This is not a measured benefit of the scooter fix above or grounds to activate tram instancing by default. Local evidence: `tram-seat-hidden-leaves-profile.gd`, `tram-seat-hidden-leaves.log`, and `tram-seat-hidden-leaves-20261212/{paired.csv,summary.json,view-*-block-*.png}`. Reproduction requires the existing `--experimental-tram-seats` flag with the graphical isolated launcher and an absolute output directory.
