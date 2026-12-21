# Marina lifebuoy first-use shader spike — isolated Linux audit

## Scope

- Game source: exact `yeager/Axel-spel` main `8b25b511` extracted to `game/`; the active worktree was not edited.
- Pinned Godot NG source: `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` from `tools/godot_engine.json`. Instrumented editor `4.8.stable.custom_build.26443087b` was built only in `/home/yeager/.cache/godot-ng-shadertrace-build2`. Uninstrumented comparison editor: `4.8.stable_harbortown2.harbortown.26443087b` (`godot-4.8`).
- Instrumentation identified frame-219 first-use keys `1ead20dd09f59e48c3144e4b3296512c506d0f0f` (ring) and `f3a405b1b318bfa5b1c07a45e3ef69c10e846cee` (grab line), both from `environment/marina_lifebuoy.tscn`. Their deferred GLES link-status queries dominate the spike. The shader-source dumps are the corresponding key-named `.txt` files in this directory; control trace is `profile2/run.log`.

## Candidate

`candidate-shared/scripts/equipment_warmup.gd` samples the live ring and grab-line materials in the existing yard and street warmup viewports. It adds no viewport or light, and does not change the in-world lifebuoy. `candidate-qa/tests/equipment_warmup.gd` adds graphical assertions for both light views. The candidate code is isolated; no active repository file was modified.

The `shared-trace/run.log` with fresh XDG/Mesa profile confirms the costly `41943584` variants of both exact keys compile before route frame 1. The grab line's `26477175` variant also moves before frame 1. A smaller ring `26477175` variant is still first-used on route in the earlier two-viewport trace (~7 ms); this is not the >200 ms frame-219 stall. No script errors occurred.

## Comparable graphical timing

All runs used the pinned uninstrumented editor with separate empty XDG/Mesa profiles, `--render-thread separate --fixed-fps 60`, and the same 600-frame bakery drive with performance settings, 100 m view, 75% 3D scale, 24 m sun shadow, adaptive graphics off, equipment warmup on, radio off. The route has evening darkness `0.7273`. Every CSV has 600 focused frames. Within each pair, route positions, draw calls, primitives, settings and final PNG bytes match exactly. Final PNG SHA256: `bf76088290e27b03459db20aaf7f3f56c0cf729563fa5797aedbcde8de0cbb16`. No script errors.

| Pair | Implementation | Frame 219 control → candidate | >100 ms frames control → candidate | p99 control → candidate | Warmup setup control → candidate |
| --- | --- | ---: | ---: | ---: | ---: |
| `fresh-ab` | two dedicated views (diagnostic) | 261.168 → 37.947 ms | 7 → 6 | 120.076 → 72.191 ms | 5566.642 → 5237.727 ms |
| `fresh-ba` | shared views (candidate) | 255.809 → 37.241 ms | 7 → 6 | 115.943 → 78.832 ms | 5118.754 → 5087.389 ms |
| `shared-repeat` | shared views (candidate) | 256.130 → 39.252 ms | 7 → 6 | 120.651 → 72.915 ms | 5550.518 → 5137.362 ms |

Warmup setup times vary by several hundred ms across cold profiles, including controls, so these runs do not establish a startup cost difference. Other first-use spikes remain, including frame 409 at roughly 115–121 ms.

## Graphical QA and gate

`graphical-qa/run.log` passed the graphical equipment warmup test (exit 0): live lifebuoy coverage `{ring: 3, line: 3}`, original equipment and grab-line shadow samples present, and zero remaining warmup SubViewports after draw. Its captured menu PNG is at `graphical-qa/data/godot/app_userdata/Axels Utryckning/warmup-menu.png` and was visually inspected as normal. The full 132-scenario pinned-build2 headless gate passed: 132/132 zero exits and zero `SCRIPT ERROR`/`ERROR:` logs. Runner and result files are `run_full_gate_shared.py`, `shared-full-gate-run.log`, and `shared-full-gate/<scenario>/result.log`.

These are local AMD Linux measurements. They do not establish Windows or macOS frame-time gains.

## Compatibility with newer main

After the A/B, main advanced to `ecbc8992205d9b3739dfc7b4918f66c978d9c684` with Flakväx model changes and docs only; the lifebuoy scene, warmup script and bakery benchmark did not change. The exact candidate product script plus updated graphical test were applied only to `latest-candidate/`, an archive of that newer commit. `latest-qa/run.log` passed the graphical warmup test (exit 0, ring/line light coverage 3 each, zero remaining warmup SubViewports, no script errors). The captured menu PNG under `latest-qa/data/godot/app_userdata/Axels Utryckning/` was visually inspected as normal. No new frame-time claim is made for the newer main commit.
