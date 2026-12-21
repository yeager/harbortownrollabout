# Remaining StandardMaterial cold-shader spikes — AMD Linux

Exact isolated game source: main `79da7225`; pinned Godot NG build 2 source `26443087bfe952f18f84f3a1973f9c3bd2ad66eb`. The active game and installed editor are untouched. Isolated instrumented editor is in `/home/yeager/.cache/godot-ng-shadertrace-build2`; product timing used uninstrumented `godot-4.8`.

## Exact owners

Frame-marked GLES trace associated frame 187 with shader SHA1 `84366ed46520476083c6b869fefb772ed1a067ee` and frame 231 with `92c31c37f14165cb2eed903721d97539e399c394`. Isolated engine logging linked each shader hash to its material RID and geometry mesh RID. An in-game diagnostic enumerated mesh RIDs:

- Frame 187: `Body enamel`, imported `res://vehicles/teslo_sybertrak.glb::StandardMaterial3D_d6vv5`, used on the Teslo Sybertrak cab rear bulkhead and other panels.
- Frame 231: `Kajrestaurangen/Lapped timber cladding`, a MultiMeshInstance3D. Its BoxMesh surface material is built in `scripts/main.gd::_build_restaurant_siding` via `_material(Color.WHITE, .77, false, "wood")` with vertex colors and UV2 triplanar wood detail.

RID traces are `rid-route3/run.log` and `rid-route4/run.log` under this directory. The first GDScript attempt to call `StandardMaterial3D.get_shader_rid()` failed and was discarded; the C++ RID and mesh mapping above is the evidence.

## Candidate and comparable performance

`material-candidate/scripts/equipment_warmup.gd` samples those exact live materials with the existing yard and street warmup views. No new viewport or in-world geometry. Its graphical QA assertions are in `material-candidate/tests/equipment_warmup.gd`. Instrumented candidate trace confirms both exact shader keys compile during negative warmup frames, before measured route frame 1. This trace is shader-order evidence, not product timing.

Fresh-profile 600-frame bakery route, separate render thread, fixed 60 fps, performance preset, 100 m view, 24 m sun shadow, equipment warmup on, radio off:

| Pair | Control frame 187 / 231 | Candidate frame 187 / 231 | Frames >100 ms |
| --- | ---: | ---: | ---: |
| A/B | 128.819 / 143.234 ms | 21.448 / 22.653 ms | 2 → 0 |
| B/A | 133.615 / 151.181 ms | 22.359 / 24.575 ms | 2 → 0 |

All four 600-frame runs were focused, with byte-identical route positions, draws, primitives, effective graphics settings and final PNG across runs. No script errors. p99 fell 63.475→41.398 ms and 60.319→43.739 ms. Warmup setup measurements were 5450/5292 and 5363/5237 ms control/candidate; variation does not establish a startup cost change. This reduces first-use stutter, not sustained FPS; Linux does not establish Windows performance.

Pinned graphical equipment-warmup test passed with both materials covered in both views, original coverage retained and zero warmup SubViewports remaining. Captured main menu visually inspected as normal. Full 132-scenario gate passed: 132/132 cases, exit code 0 and error flag 0 in `material-gate.log`.
