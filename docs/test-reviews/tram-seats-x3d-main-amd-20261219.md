# Tram seat instancing on X3D and committed main · 19 December 2026

The optional `--experimental-tram-seats` mode had previously removed hundreds of draws but suffered multi-second render stalls on the older Radeon setup. The current X3D workstation, normal 75% 3D scale and warm shader cache gave a distinct reason to revisit it. The game and pinned Godot NG `a1e61e917` stayed unchanged.

A first 360-frame tram-approach ABBA on the active game worktree (328 pre-existing local changes) saved 652 median draws and had no multi-second stalls. Candidate medians were 15.681/15.720 ms versus adjacent controls 16.036/16.322 ms. This result cannot establish an effect for committed main. An initial attempt in a clean `git archive` of main `49e3e9db` was also excluded: its older profiler accepted `--tram-approach` without implementing that route, so the train was mostly absent and draw counts were identical. Only five route-selection lines were then copied into a cache-only profiler inside the archive; no game code was changed.

The corrected archive route ran past the tram (world X −250.765 to −201.227). `tests/tram_seat_instances.gd`, `tests/tram_full_length_start.gd` and `tests/tram_passenger.gd` passed with the opt-in flag and pinned editor. Separate archive-derived control and candidate seed runs populated a shared Godot shader cache, then four fresh profiles ran 360 frames each in control/candidate/candidate/control order. All 1,440 frames retained focus; player, traffic and tram paths and graphics settings matched, there were no runtime errors or shader-cache writes during the timed route, and the previous frame-144/240 multi-second stalls did not recur.

| Measure | Control 1 | Seats 1 | Seats 2 | Control 2 |
| --- | ---: | ---: | ---: | ---: |
| Median frame (ms) | 18.2125 | 18.2110 | 18.5490 | 18.5700 |
| P95 frame (ms) | 23.343 | 22.988 | 23.086 | 22.525 |

The opt-in mode removed 652 median draws with unchanged median primitives, but its adjacent median gains were only **0.0015 and 0.0210 ms**. A committed-main control/candidate end-image pair differed in 133 pixels, confined to a red vehicle at the right image edge (x922–953, y333–348; maximum channel difference 9). No tram or seat difference was observed in those endpoint views. The test gate and absence of old stalls are useful, but they do not prove an FPS benefit on committed main. Seat instancing remains opt-in. Linux measurements do not establish Windows performance.

Private logs, CSVs, screenshots and cache-only route script: `~/.cache/harbortown-tram-main-49e3e9db/`; active-worktree screen: `~/.cache/harbortown-tram-seats-x3d/`. Earlier context: [tram seat instancing](tram-seat-instancing-20261212.md).
