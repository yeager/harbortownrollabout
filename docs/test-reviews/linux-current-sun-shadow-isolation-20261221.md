# Current-main sun-shadow isolation (AMD Linux)

Exact game main `8b25b51160245166a017a52af8dc3b887f24a16d`; pinned Godot NG build 2 `26443087b`. Isolated `git archive` and import under this directory. The active game and engine were untouched.

The bakery 120-frame dry-midnight drive used X11/OpenGL Compatibility, separate render thread from the product's Linux default, fixed 60 Hz simulation, 960 × 600, 100 m view, 75% 3D scale, Performance preset, no adaptive graphics or radio, and equipment warmup. CPU affinity was 0–15. Four fresh absolute XDG profiles ran A/B/B/A. A chose the preset's 24 m sun shadows; B chose no sun shadows. The first attempted B runs were rejected before scene startup because the benchmark correctly forbids combining `--short-sun-shadows` with `--no-sun-shadows`; none of their data are included.

| Run | Frame median | Viewport CPU | Viewport GPU | Draws | Primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| A1 (24 m) | 20.389 ms | 8.688 ms | 11.000 ms | 6,770.5 | 1,097,983.5 |
| B1 (off) | 18.520 ms | 6.758 ms | 8.460 ms | 5,056 | 757,836 |
| B2 (off) | 19.520 ms | 7.087 ms | 8.471 ms | 5,056 | 757,836 |
| A2 (24 m) | 20.706 ms | 8.827 ms | 11.054 ms | 6,770.5 | 1,097,983.5 |

Both adjacent pairs had identical per-frame player positions and traffic trajectory checksum `1298381367`; all 480 frames retained focus and had no script errors. The framewise median A-minus-B differences were 1.816 and 1.230 ms. Disabling sun shadows removed about 1,714 median draws and 340,148 primitives, with viewport CPU down about 1.7–1.9 ms and viewport GPU down about 2.5 ms. Timers overlap and cannot be summed. The A endpoint PNGs are byte-identical to each other; the B endpoint PNGs are byte-identical to each other. Visual review shows missing vehicle/building shadows on the road and right sidewalk in B, so B is a diagnostic only, not a proposed default. The run is Linux AMD evidence; Windows FPS is unmeasured.

The prior `--no-sun-shadows` trial changed view range and render scale at the same time and was rejected as confounded. This test closes that isolation gap. It identifies the sun-shadow pass as a steady frame cost on this route, but it does not identify a visually acceptable selective change. The earlier 24 m to 12 m radius experiment on the prior engine was inconclusive; it was not repeated here.

Runner: `run_corrected.py`. Raw logs, CSVs and endpoint PNGs: `r-a1`, `r-b1`, `r-b2`, `r-a2`.
