# Separate render-thread Linux stability soak

An isolated editor built from exact Godot NG `490fb26fa3127d410965fcfd077d84f1aca2ade1` ran on a clean `git archive` game snapshot `2b97b472`. The active engine and the game's pinned `a1e61e917` editor/templates remained unchanged.

A cache-only extension of `tests/render_thread_atlas.gd` exercised 1,200 text-atlas steps and 1,862 drawn frames in X11/OpenGL Compatibility separate-thread mode. It exited 0 with no unfocused frames, script/runtime errors or visible atlas corruption in the final glyph image. The only warning was the engine's existing separate-thread experimental warning. Evidence: `~/.cache/harbortown-rt-sync-490/atlas-soak-1200.{log,png}`.

A separate actual bakery-to-bridge city route ran 600 frames in evening rain with all 11 traffic actors moving. It exited 0 with 600 CSV records, 0 unfocused frames and no script/runtime errors; the final 960×600 image shows intact wet road, bridge, traffic and HUD. The experimental warning remained. Player checksum was `3378601536` and traffic trajectory checksum `3741569840`. Median frame time was 24.84 ms, P95 47.01 ms and maximum 285.38 ms over this longer route. These timings are not paired with a safe-thread control and therefore do not demonstrate an FPS gain. The slower part of the longer route also limits generalization from earlier 120-frame ABBA runs. Evidence: `~/.cache/harbortown-rt-sync-490/city-soak/{run.log,frames.csv,end.png}`.

CSV review found 120-frame block medians of 24.24, 24.67, 26.59, 25.58 and 23.39 ms. Large spikes occurred at frames 89, 160, 219 and 409 without corresponding game-update or draw-count jumps. Crucially, this soak accidentally used `taskset -c 16-23,24-31`: cores 24–31 are outside the documented 96 MiB X3D L3 set `0-7,16-23`. It also started with cold shader cache and populated about 108 MiB during the route. Those confounders further prohibit comparison of its frame times with the earlier focused X3D ABBA. The run remains valid as a stability check.

A corrected warm-cache 600-frame ABBA comparison then used the same frozen game and exact isolated editor on the documented X3D cores `0-7,16-23`. All four fresh profiles started with the same 97 shadercache files (121,843,550 bytes); the SHA-256 manifest of their names and contents was `ad1d3244613466d55c56d92a08ad13b3e3f7114807457e92db3460c42f89751c` before and after each run. Each run exited 0 with 600/600 focused frames, matching player checksum `3378601536` and traffic trajectory checksum `3741569840`, and no script/runtime errors. The bakery route did not log a tram trajectory checksum. The first attempted warm-cache series had an incomplete seed and is excluded.

| Run | Safe A | Separate B | Separate C | Safe D |
| --- | ---: | ---: | ---: | ---: |
| Median frame time, ms | 25.70 | 15.11 | 13.68 | 18.14 |
| P95 frame time, ms | 31.05 | 19.32 | 17.56 | 20.60 |

Separate was faster in both adjacent comparison pairs, but safe A to D drifted by 7.56 ms in median frame time and game-update time also changed. The size of the gain is therefore uncertain. The separate runs had recurring spikes at frames 89, 160, 219 and 409, although none exceeded 33.3 ms in both runs. Separate final images were byte-identical; safe final images differed by 3,555 pixels with rain active, and cross-mode images differed by 4,364–4,395 pixels. Thus this does not establish rain-particle parity. Provenance, CSVs, logs and images: `~/.cache/harbortown-rt-sync-490/warm600-abba2/`.

These are Linux-only stability and performance observations for the isolated engine revision. They do not verify Windows/macOS behavior, full platform packaging or rain-particle parity, and do not justify changing the game engine pin.
