# Moving traffic model range on X3D · 19 December 2026

This investigation used cache-only copies of the bakery/station profiler and the active game worktree, which contains 328 pre-existing local changes. It does **not** prove performance for committed main. The pinned Godot NG `a1e61e917` ran Linux X11, OpenGL Compatibility, safe render thread and the 96 MiB L3 X3D cluster. No game or engine source or default was changed.

The first 120-frame traffic-distance inventory found only two actor centres beyond 70 m inside the bakery camera frustum: an A-tractor at 68.3–78.9 m and a moped at 71.4–96.0 m. Their model hierarchies contained 562 and 26 surfaces at setup. These are structural counts, not submitted draw calls. Beyond 80 m only the moped centre remained inside the frustum, so an 80 m whole-model limit had little opportunity.

An initial 70 m candidate called `hide()` and `show()` on distant traffic model roots per frame, leaving simulation, collisions, lights and audio running. A seeded-cache X3D control/candidate/candidate/control bakery series had 120 focused frames per run, matching player/traffic/tram checksums and no runtime errors. Candidate medians were **23.636 and 17.621 ms** against adjacent controls **15.824 and 16.161 ms**. It saved 412 median draws but was slower in both pairs and visibly removed distant vehicle pixels. The root-toggle variant was rejected.

A distinct candidate set Godot's native `visibility_range_end=70` once on 3,535 traffic `GeometryInstance3D` nodes, leaving model roots and non-geometry systems alone. The following matched, warm-cache ABBA trials used 120 focused frames per run and identical trajectories/settings:

| Route | Control 1 | Native range 1 | Native range 2 | Control 2 | Median draw reduction |
| --- | ---: | ---: | ---: | ---: | ---: |
| Bakery, evening rain | 16.084 ms | 15.612 ms | 15.943 ms | 16.265 ms | 412 |
| Station, dry night | 12.857 ms | 12.834 ms | 12.859 ms | 12.729 ms | 218.5 |

The bakery candidate improved by 0.472 and 0.322 ms in its adjacent pairs, but station changed by +0.024 and −0.130 ms (control minus candidate). At the bakery endpoint, the native range altered 35 RGB pixels in a distant traffic crop; station altered 95 traffic pixels. Same-mode endpoints differed by only small HUD/rain changes. Individual mesh parts returned in stages near the 70 m threshold, creating a visible pop risk. The second route gives no repeatable gain, and the graphics difference is not justified by this small Linux-only improvement. No production setting was adopted. A committed-main comparison would still be required before any future adoption, and Linux results do not establish Windows performance.

Private inventory, scripts, logs, CSVs and images: `~/.cache/harbortown-traffic-distance-inventory/`, `~/.cache/harbortown-traffic70/` and `~/.cache/harbortown-traffic-native70/` (including `station/`).
