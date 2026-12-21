# Boule shader cold-start audit (AMD Linux)

Source for initial A/B: isolated earlier game main before `327863c4`; pinned Godot NG source `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` (editor build 2). The active repository was untouched.

Instrumented GLES trace identified `e6e2f84ff61491bc290c8da354a6456626ff8e8e` from its `m_latitude` varying, unique to the procedural boule groove shader in `scripts/main.gd`. Its first route variant at frame 409 has a 27 ms deferred link-status query. The drain cast-iron shader is a separate frame-409 key and already sampled by warmup.

Candidate: sample the live hidden boule-ball ShaderMaterial in the existing yard and street warmup viewports, without creating new viewports or changing game geometry. Initial isolated product script: `candidate/scripts/equipment_warmup.gd`. QA assertion: `candidate/tests/equipment_warmup.gd`. A combined copy built from exact HEAD `327863c4` is in `combined-current/` and retains the lifebuoy fix. `combined-control/` has the exact HEAD script.

Fresh-profile 420-frame bakery route with `--warm-equipment`, separate render thread, fixed 60 fps, performance preset, 100 m view, 24 m sun shadow, radio off:

| Pair | Control frame 409 | Candidate frame 409 |
| --- | ---: | ---: |
| A/B | 115.222 ms | 37.245 ms |
| B/A | 118.190 ms | 36.489 ms |
| Current-main integration A/B | 120.926 ms | 35.642 ms |

Each pair used the uninstrumented pinned editor. All 420 frames remained focused; route positions, draws, primitives, settings and final PNG bytes matched within each pair. No script errors. This measures a first-use stall reduction, not sustained FPS and not Windows performance.

Graphical equipment warmup test exited 0 on both isolated candidate and combined current-main copy. Both boule light views were sampled, lifebuoy ring and line coverage remained 3 each, original checks passed, and zero warmup viewports remained. The captured current-main menu was visually inspected as normal. All 132 headless scenarios passed with the candidate product script; log `gate.log` and individual case logs under `full-gate/`. The combined current-main graphical and timed route checks validate the interaction with the newly committed lifebuoy warmup.
