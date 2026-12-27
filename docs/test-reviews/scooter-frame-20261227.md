# Ambient scooter frame submission

The [Station root screen](current-main-station-root-screen-20261227.md) attributed 216 draws to the scooter neighbour. Group only the graphite and powder-coated fixed parts of that deployed scooter. Keep 54 frame parts and 11 stem parts under their respective roots in two surfaces each. Wheel assemblies, indicator mounts and lenses, display, headlight and the player's folding scooter retain their original rendering. No change to source models. The existing batcher retains imported LOD topology.

## Held Station comparison

Tested on game 0729abea, AMD Linux with pinned NG 26443087b. Reused the [frame 90 dry night setup](dispenser-shadows-20261227.md), Compatibility at 960 × 600, 75% 3D scale. The private fixture built the groups in the live scene and toggled source layers and group visibility. The production version builds them once after mounting. Two fresh profiles passed the 30 second preflight and 40 second PID gates on cores 6-7,22-23. Each order warmed both modes and discarded 20 frames per block before 90 focused post-draw intervals. The ambulance was at (-132.7263, -0.02, 2.65729) and the scooter at (-42.57333, -0.02, -3.200001).

| Order | Original FPS | Grouped FPS |
| --- | ---: | ---: |
| ABBA | 130.23 | 131.89 |
| BAAB | 133.75 | 142.12 |
| Pooled | 131.96 | 136.81 |

The pooled difference was +3.67% over 720 intervals. P95 went from 9.119 to 9.089 ms and p99 from 9.874 to 9.756 ms. Draws fell from 6,977 to 6,916 with 519,274 primitives throughout. Images matched exactly within both series. Individual blocks varied substantially. These short held views do not establish moving gameplay, startup cost or Windows performance.

## Production checks

The route test caught four extra graphite indicator mounts in the initial integration. Excluded those and checked 65 source meshes, both group roots and the independent player scooter. Reviewed six before/after/restored triples in the running game by day and night. At the two nearest angles 11–30 pixels differed by more than ten channel levels. At the longer distance up to 109 differed, with 52 also varying between two original day images. No missing frame or wheel detail was visible. Passed scooter_traffic_route, kick_scooter, scooter_bridge_fit_probe, scooter_emergency_yield and traffic_turn_indicators. The bridge probe sampled 968 placements with a maximum gap of 1.62 mm. Its separate automatic route counter was zero.

## Separate terrace pilot

Six quay restaurant dining sets could share 13 groups for 186 boxes. One held night image was identical with 346 fewer draws. Three runs exceeded the host CPU guard during or before capture. Discard all timings and keep this experiment outside the game pending controlled day and night checks.
