# Active dirty checkout render-thread comparison — AMD Linux

The active `/home/yeager/Dokument/ChatGPT/Axel spel` files (415 dirty paths) were copied without changing them into `/home/yeager/.cache/hb-active-guard-check/game`, then imported with pinned Godot NG build2. The copied `scripts/main.gd` includes the selectively merged shutdown guard and log-folder control. This is local-worktree evidence, not a committed-main benchmark.

Four fresh-XDG 120-frame Bakery runs used X11/OpenGL Compatibility, fixed 60 Hz simulation, Performance preset, 100 m view, 75% scale, no adaptive graphics, equipment warmup, no radio, CPU 0–7 and 16–23. A1/A2 used Safe; B1/B2 used Separate. Focus was 120/120 in each run, player and traffic checksums matched, and endpoint PNG SHA256 was identical (`29b013e51e217d8d47bec9d9d8ff3237a0817d75bb72204aa7c54d0ecf48bbac`).

| Run | Median frame ms | p95 ms |
| --- | ---: | ---: |
| A1 Safe | 14.5305 | 16.402 |
| B1 Separate | 11.263 | 13.082 |
| B2 Separate | 10.990 | 12.821 |
| A2 Safe | 15.152 | 16.904 |

Paired Safe-minus-Separate median gains were 3.2675 and 4.1620 ms per frame on this AMD route. Before the launcher edit, the active `tools/run_local_x3d.sh` explicitly passed `--render-thread safe`. A 30-frame smoke passing `--render-thread separate` after that option confirmed `separate true` in the rendering callback. These results do not prove Windows FPS or the entire city's performance.

The local launcher was then changed to default to Separate while accepting `HARBORTOWN_RENDER_THREAD=safe`. Two 30-frame pinned-engine launcher smokes on the isolated active snapshot exited zero, reported the requested render thread, matched player/traffic checksums and produced byte-identical endpoint PNGs (SHA256 `48a8db7db819af03d2389ac53357101350daeab0983ade0ebefd5560e6994e8d`). The committed-main launcher already used the Linux Separate project default; this change adds an explicit Safe override option and brings the active checkout onto the measured default.
