# X3D physical cores versus full L3 cluster — AMD, 2026-12-19

The pinned Godot NG `a1e61e917` editor ran the 120-frame bakery junction drive on the local Ryzen 9 9950X3D under X11/OpenGL Compatibility, safe render thread, fixed 60 Hz simulation, evening rain, Performance preset, 100 m view, 75% 3D scale, adaptive graphics off and no radio. The ABBA order compared the existing 96 MiB L3 cluster `0-7,16-23` with its physical cores `0-7` only. Each run used its own XDG data directory. All four had 120/120 focused frames, matching player, traffic and tram checksums, identical final PNGs, and no error or warning lines.

| Run | CPUs | Median | P95 | Frames over 16.67 ms | Frame 88 |
| --- | --- | ---: | ---: | ---: | ---: |
| A1 | 0-7,16-23 | 15.67 ms | 20.24 ms | 31/120 | 30.78 ms |
| B1 | 0-7 | 16.57 ms | 24.83 ms | 58/120 | 31.31 ms |
| B2 | 0-7 | 15.39 ms | 20.06 ms | 19/120 | 29.48 ms |
| A2 | 0-7,16-23 | 16.54 ms | 21.55 ms | 57/120 | 31.04 ms |

The pairwise direction reverses. Disabling SMT siblings on this cluster has no demonstrated repeatable frame-time benefit. The recurring frame-88 spike remains in every run. Keep `tools/run_local_x3d.sh` on the full 96 MiB cluster. This is a local Linux comparison and says nothing about Windows performance.

An earlier dry-sunset run was excluded because it did not match the evening-rain scenario. Logs, CSVs and PNGs: `~/.cache/harbortown-smt-amd/{fulla,physicala,physicalb,fullb}/`.

The existing scheduler trace in `~/.cache/harbortown-x3d-phase-amd/frames.csv` records 2,301,952 draw-thread `write_bytes` on frame 88 while adjacent frames have zero. Draw-thread running time rises from 9.66 to 16.26 ms, with negligible runnable wait. Other recurring slow frames also have 1.38–1.77 MB of writes. This narrows the next investigation to render-thread file writes or associated first-use resource work; it does not yet identify a specific shader, material or file. The viewport GPU timer stayed near 10 ms in the separate timer trace. A controlled diagnostic should isolate the writes by path and correlate them with traffic models and light beams before changing the game.
