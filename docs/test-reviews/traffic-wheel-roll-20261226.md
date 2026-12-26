# Traffic wheel rotation cache

Traffic wheel rotation previously recomputed each axle's global orientation and read its radius on every movement step. The traffic record now retains the spin sign and radius for each wheel. Steering remains within the forward-facing range, and wheel rotation about the axle does not change its direction. Forward and reverse movement use the same signed calculation. Player and scooter wheel handling remain unchanged.

## Verification

- `tests/traffic_wheel_roll.gd` compared original and cached rotations in both directions across 5,184 checks on real traffic rigs, sampling 48 positions per route. The spin signs and wheel transforms matched.
- `tools/benchmark_traffic_wheel_roll.gd` ran four alternating blocks of 300 updates on 15 rigs and 54 wheels. Original blocks took 5,672 and 5,713 microseconds. Cached blocks took 4,051 and 3,251 microseconds. Final wheel transforms matched. This measures the isolated wheel operation.
- AMD OpenGL captures of the same traffic vehicle after both calculations were pixel-identical.
- Four focused 240-frame Bakery drives retained identical non-timing CSV rows, player and traffic checksums, and graphics settings. Original/cached/cached/original median frame times were 26.81 / 36.03 / 30.18 / 36.36 ms. The route timings varied substantially and do not establish an FPS improvement. Windows remains unmeasured.

The graphical runs used pinned Godot NG build `26443087b`, AMD OpenGL Compatibility, 960 × 600, fixed 60 Hz simulation, dry night, 100 m view, 24 m sun shadows, 75% 3D scale and adaptive graphics off. A private Weston display with a fake seat retained focus in all measured frames. Earlier runs with lost focus are excluded.
