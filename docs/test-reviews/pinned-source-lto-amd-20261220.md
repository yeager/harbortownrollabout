# Exact pinned-source LTO experiment, AMD Linux

Two separate `git archive a1e61e9170d7ad3283da054b7c7618392f2b8b62` engine trees were built locally. The control and candidate used identical SCons arguments `platform=linuxbsd target=editor optimize=speed debug_symbols=no accesskit=no disable_path_overrides=no -j12`, differing only in `lto=none` versus `lto=full`. GCC 15.3 compiled both. Logs confirm no-LTO build in 4m29s and full LTO in 4m44s, with `Using LTO: full` in the candidate. Binaries SHA-256: no-LTO `4a9161d63c528fb94ab7df09b4bbbe63f7076d182dd289e3d3594307b1738662`; full-LTO `09b911f96c7886e2cd931115390e2520e71efe57c17af8e2df072d7422341341`. Both report `4.8.stable.custom_build` because this diagnostic did not set distribution version labels; their source provenance is the exact Git archive. The installed distribution editor was not an A/B baseline. Neither active tree was edited.

Each binary imported an isolated exact `git archive ba686ee4` game copy. Both completed a focused Station-route warmup. The first A/B/B/A set was excluded from timing because A1 changed one Godot shader-cache file and added four Mesa entries; subsequent runs were cache-stable. A second A/B/B/A used four fresh absolute XDG profiles seeded from that completed A1 cache. All four Mesa and Godot GLES3 shader-cache directories remained byte-identical to their seed. X11/OpenGL Compatibility, safe render thread, 960x600, fixed 60Hz, 130m view, 75% 3D scale, 24m sun shadows, dry night, no adaptive graphics or radio, and X3D cores 0-7,16-23 were held fixed. All runs exited 0 with 120/120 focus, identical per-frame player positions, traffic trajectory checksum 1298381367, median 9,155 draws / 798,252 primitives, and byte-identical final PNGs.

| Order | LTO | Median frame | P95 frame | Median game update |
| --- | --- | ---: | ---: | ---: |
| A1 | none | 15.95 ms | 17.39 ms | 3.0645 ms |
| B1 | full | 15.92 ms | 17.92 ms | 3.0195 ms |
| B2 | full | 17.70 ms | 21.14 ms | 3.3365 ms |
| A2 | none | 16.35 ms | 18.71 ms | 3.1015 ms |

Paired per-frame median savings (A minus B) were +0.0265 ms in A1/B1 (candidate faster 64/120) and -1.541 ms in A2/B2 (candidate faster 15/120). The same full-LTO binary drifted by 1.78 ms across its two runs, so no reproducible FPS improvement is established. Do not change the engine pin or distribution on these Linux results. No Windows native test or performance conclusion follows. Promotion would require matching editor and Linux/Windows templates, package hashes, new lock and Windows validation.

Build logs, import logs, warmups, profiles, cache diffs, CSVs, PNGs and run script are under `/home/yeager/.cache/pinned-lto-a1/`.
