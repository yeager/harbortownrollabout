# Held tram door poses

The live full-length tram recalculates door leaves and boarding steps throughout the fully open plateau. The pose now remains in place while the opening, platform and all car transforms match. Closing, motion and platform changes invalidate the cached state.

On pinned Godot NG build 2 on AMD Linux, an isolated 500-call A/B/B/A test took 9.088 and 9.495 ms without the cache and 1.303 and 0.710 ms with it. This measures repeated fully open door poses only. City FPS and Windows performance remain unmeasured.

The regression compares the old and new door and step transforms through opening, closing, a moved car, a moved platform and nonzero speed. Platform alignment, full-length startup, passenger and meeting scenarios also passed.

To repeat the benchmark, extract the baseline using `git show d456fa51:scripts/tram_full_length.gd > /tmp/harbortown-door-baseline.gd`. Set `TRAM_BASELINE_SCRIPT=/tmp/harbortown-door-baseline.gd` and the project's required absolute XDG test paths, then run `godot-4.8 --headless --script res://tools/benchmark_tram_door_cache.gd`.
