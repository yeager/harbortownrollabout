# Reusing tram gangway fold endpoints

The packed gangway generator transformed the same four fold profiles at both ends for every ring. It now transforms each profile once per pose and interpolates the cached endpoints. The geometry, panel normals, index order and floor remain unchanged.

On AMD Linux with pinned Godot NG build 2, the isolated 240-pose A/B/B/A benchmark took 63.901 and 63.702 ms for the previous implementation, and 60.443 and 59.359 ms for the candidate. A separate verbose run had lower absolute times and a smaller difference. This is a mesh-generation measurement, with no demonstrated city FPS or Windows gain.

All packed vertices, normals and indices matched exactly across 32 poses. The existing 12-pose reference test and street tram, full-length start, passenger, meeting and road-yield scenarios passed. Matched AMD OpenGL captures at 640 × 480 were pixel-identical.

To repeat the isolated comparison from a checkout containing the baseline commit, extract the previous script with `git show 34d7d807:scripts/tram.gd > /tmp/harbortown-tram-baseline.gd`. Set `TRAM_BASELINE_SCRIPT=/tmp/harbortown-tram-baseline.gd` and the project's required absolute XDG test paths, then run `godot-4.8 --headless --script res://tools/benchmark_gangway_endpoints.gd`.
