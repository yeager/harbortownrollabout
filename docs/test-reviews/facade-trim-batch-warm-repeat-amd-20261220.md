# Facade trim fully warm Station repeat, AMD, 2026-12-20

Control and candidate are the exact isolated `c1b7f8d2` archive pair from `/tmp/facade-batch-isolated.md`. The candidate alone adds `scripts/facade_batch.gd` and a minimal benchmark flag. It groups 171 fixed facade meshes into six surfaces. Installed pinned Godot NG a1e61e917, X11/OpenGL Compatibility, safe render thread, 960x600, fixed 60Hz, 130m view, 75% 3D scale, 24m sun shadows, no adaptive graphics/radio, X3D cores 0-7,16-23. Four fresh absolute XDG profiles received the same union of prior Mesa shader-cache files. `diff -qr` against that seed after every run found **zero** file/index changes. All A/B/B/A runs exited 0 with 120/120 focus, identical per-frame world positions, matching traffic trajectory checksum 1298381367 and byte-identical final PNGs.

| Order | Median frame | P95 frame | Median game update | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| A1 original | 15.84 ms | 17.92 ms | 3.050 ms | 9,155 | 798,252 |
| B1 grouped | 17.19 ms | 21.17 ms | 3.297 ms | 9,115 | 798,368 |
| B2 grouped | 16.54 ms | 21.00 ms | 3.250 ms | 9,115 | 798,368 |
| A2 original | 15.76 ms | 18.38 ms | 3.064 ms | 9,155 | 798,252 |

Paired per-frame median savings (A minus B) were **-1.461 ms** for A1/B1 (candidate faster 16/120 frames) and **-0.7105 ms** for A2/B2 (candidate faster 24/120). The 95th percentiles of paired A-minus-B differences were +0.726 and +0.641 ms respectively. The candidate reliably removes 40 draws but is slower in both fully warm pairs. No CPU/GPU render timers were collected in this fixture; game-update medians are shown, and their ~0.2ms rise alone does not explain the full frame difference. These Linux findings do not establish Windows performance.

**Decision:** reject the facade batch as an FPS change on this route. Do not promote the helper or change defaults on this evidence. Source tree remains untouched. Logs, CSVs and PNGs: `/tmp/facade-warm-{a1,b1,b2,a2}.{log,csv,png}`; seeded profiles `/tmp/facade-warm-{a1,b1,b2,a2}/`, seed `/tmp/facade-warm-seed/mesa_shader_cache`.
