> Superseded. This benchmark targeted the legacy model, which does not drive the live tram. The optimization and its benchmark were removed.

# Full-length tram search

The full-length tram now uses interpolated search within the original 16-step bisection cells for its inner chord and outer hinge distances. The search falls back to bisection after six interpolation attempts. The original cell midpoint is retained.

On pinned Godot NG build 2 on AMD Linux, an isolated 4,000-pose A/B/B/A comparison took 58.801 and 56.681 ms with the old search and 34.964 and 33.571 ms with the candidate. This measures pose calculation only. A second run using the committed benchmark took 49.340 and 49.209 ms versus 22.913 and 22.734 ms. Timings vary with host load. City FPS and Windows performance remain unmeasured.

`tests/full_tram_search.gd` compares both track routes at 3,607 offsets against the original searches. The full-pose comparison also passed at those offsets. Full-length startup, street tram, meetings, road yield and passenger scenarios passed. An AMD OpenGL city view of the tram was inspected on a curved section.

To repeat the benchmark, extract the baseline with `git show 92fb4b1d:scripts/full_tram_geometry.gd > /tmp/harbortown-full-tram-baseline.gd`. Set `TRAM_BASELINE_SCRIPT=/tmp/harbortown-full-tram-baseline.gd` and the project's required absolute XDG test paths, then run `godot-4.8 --headless --script res://tools/benchmark_full_tram_search.gd`.
