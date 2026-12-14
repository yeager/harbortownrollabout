# Separate render thread trial — 2026-12-14

Godot NG 4.8 stable1 `a1e61e917` / Compatibility / Mesa Radeon Renoir. Both runs used isolated `XDG_DATA_HOME`, dry daylight, 960 × 600, 75% 3D scale, 130 m view, 24 m sun shadows, 120 normal driving frames, the same route fixture and no adaptive graphics. The executable received `--render-thread safe` or `--render-thread separate` before `--script res://tools/station_frame_times.gd`.

Safe mode finished with 120/120 focused frames, player path checksum `3032991912`, traffic trajectory checksum `1298381367`, 65.10 ms median frame time and 81.18 ms p95. Its CSV is under `~/.cache/harbortown-tests/render-thread-20261214/safe-a.csv`.

Separate mode reported main callback thread 1 and rendering callback thread 5, then crashed during/after city setup before producing a frame CSV. Exit code was 132. The engine printed `FATAL: Index p_index = 0 is out of bounds (size() = 0)` in `cowdata.h:208`, followed by null allocation and `_copy_on_write()` errors. The engine also warns that separate rendering is experimental and can cause crashes. The separate run's city-ready wall time was 68.5 s versus 22.4 s for safe mode, but this single failed startup is not a controlled setup-time measurement.

Do not enable the separate thread in game or engine defaults. There is no frame-time comparison because the candidate never reached a measured frame. The Windows RTX 4060 capture is still missing locally; a Windows result cannot be inferred from this Radeon crash.
