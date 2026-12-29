# Traffic wheel rotation cache

Traffic wheel rotation previously recomputed each axle's global orientation and read its radius on every movement step. The traffic record now retains the spin sign and radius for each wheel. Steering remains within the forward-facing range, and wheel rotation about the axle does not change its direction. Forward and reverse movement use the same signed calculation. Player and scooter wheel handling remain unchanged.

## Verification

- `tests/traffic_wheel_roll.gd` compared original and cached rotations in both directions across 5,184 checks on real traffic rigs, sampling 48 positions per route. The spin signs and wheel transforms matched.
- `tools/benchmark_traffic_wheel_roll.gd` ran four alternating blocks of 300 updates on 15 rigs and 54 wheels. Original blocks took 5,672 and 5,713 microseconds. Cached blocks took 4,051 and 3,251 microseconds. Final wheel transforms matched. This measures the isolated wheel operation.
- AMD OpenGL captures of the same traffic vehicle after both calculations were pixel-identical.
- Four focused 240-frame Bakery drives retained identical non-timing CSV rows, player and traffic checksums, and graphics settings. Original/cached/cached/original median frame times were 26.81 / 36.03 / 30.18 / 36.36 ms. The route timings varied substantially and do not establish an FPS improvement. Windows remains unmeasured.

The graphical runs used pinned Godot NG build `26443087b`, AMD OpenGL Compatibility, 960 × 600, fixed 60 Hz simulation, dry night, 100 m view, 24 m sun shadows, 75% 3D scale and adaptive graphics off. A private Weston display with a fake seat retained focus in all measured frames. Earlier runs with lost focus are excluded.

## Tram street cars, 2026-12-27

The four cars on the tram street leave the normal traffic list at spawn. Their wheel rigs remain unchanged, so they can use the same per-car cache. The tram bogies still use the original calculation.

Godot NG 26443087b on AMD Linux, fresh XDG directories per launch. The transform test passed 6,720 comparisons, including 1,536 additional comparisons on 16 street wheels at 48 positions with steering and both roll directions. Both street_tram and tram_road_yield passed.

Run the benchmark with `--script res://tools/benchmark_traffic_wheel_roll.gd -- --tram-street`. Across 3,000 updates per block in ABBA BAAB order, original blocks took 14,284 / 14,100 / 14,035 / 13,978 µs and cached blocks took 7,488 / 7,460 / 7,385 / 7,365 µs. Final transforms matched. The mean saving was 2.22 µs per four-car update (47.3% of wheel rotation time). Gameplay FPS and Windows performance remain unmeasured for this change.

All four paired AMD OpenGL front-quarter views were byte-identical after 0.48 m of roll from the same initial poses.

## Reverse steering at junctions

On e49bcb98, city cars backing out of a junction rolled their wheels and changed heading but retained the previous steering angle. Use the heading before placement and the signed reverse distance in the same steering calculation used for forward travel. Blocked reverse attempts still return before changing the pose.

On AMD Linux with Godot NG 26443087b, tests/traffic_reverse_steering.gd failed on the original code and passed after the change. The test samples a real traffic route at 240 offsets, skipping blocked steps. It checks both front joints after each successful 34 cm reverse move, including ten bends and 186 straight samples after the first bend. The 6,720 roll comparisons, junction queue scenarios and scooter circuit also passed.

A separate trial compared the current forward steering writes with skipping writes when the joint yaw already matched. Using tools/update_phase_profile.gd with seed 74 and ten warmups, alternate ABBA BAAB and invert the order on a second launch. For 600 updates per method per launch the total traffic times were 1155.951 vs 1166.746 ms and 1169.409 vs 1164.660 ms. Road and tram traces matched. The direction of the timing change reversed under concurrent host load, so the trial was discarded.

[Fixed camera comparison](../verification/reverse-steering.jpg) on Linux software OpenGL. Left shows a forced straight control. Right shows the actual reverse pose at 0.48 radians. Both use the same car and route position.
