# Current-main CPU attribution (AMD Linux, 2026-12-21)

Source: exact game `20b74e07` archive. Pinned Godot NG build 2 `26443087b`. Fresh absolute XDG profile, headless `tools/update_phase_profile.gd -- --samples=120 --drive`; 10 warmup frames. This is CPU attribution, not rendered FPS or Windows evidence. The active game worktree was not edited.

Baseline `profile.log`: 120-frame medians: movement 0.971 ms, traffic 0.938 ms, pedestrians 0.709 ms, equipment/weather 0.259 ms. Vehicle count 11, displacement 5.697097778 m, trace SHA-256 `9968e62fe897f1ec51cc3df89439150f2ab7a17aa663f738c98fe72a160fc43e`.

Isolated movement probe `movement.log`: 130 calls to `tram.advance` took 64.501 ms total (~0.496 ms/call); 130 `_drive` calls took 37.182 ms (~0.286 ms/call); puddles/rail audio took 0.599 ms total. `tram.log` further attributed 83.028 ms over 130 calls (~0.639 ms/call) to `_advance_road_cars`; `_street_users` took 3.635 ms and return-train update 18.248 ms. The latter run was slower overall under concurrent host load; compare relative attribution only. All runs reproduced the same 11 vehicles, displacement and trace hash. Instrumentation was limited to the archive.

Earlier exact-main `a26aa59a` archive `../fps-phase-head-20261221/` showed traffic helper totals over 130 frames: turn safety 10.893 ms, moving-vehicle gap 7.742 ms, parked check 5.441 ms, route gap 0.527 ms. These individual helpers are too small to justify speculative rewrites. Raw logs are in the isolated local profiling archive.

The next specific candidate area is tram road-car stepping and obstacle sweep inside `scripts/tram.gd::_advance_road_cars`, but no behavior-preserving replacement or paired rendered A/B has been proven. No product patch is recommended from these CPU probes alone.

Deeper exact-trace tram probes: `tram_pose.log` timed 6,935 `_carriageway_pose` calls at 4.716 ms total (~0.036 ms/frame). `tram_sweep.log` counted 520 car updates and 52,000 obstacle AABB tests; their entire sweep took 4.346 ms (~0.033 ms/frame). Its tram road-car update took 38.974 ms total (~0.300 ms/frame). All retained the same 11 vehicles, 5.697097778 m displacement and trace hash. These apparently large loop counts are not dominant in CPU time, so batching or skipping obstacles is not justified by this profile. A rendering A/B and a concrete safe candidate are still missing.
