# Lotten hidden-mesh release rejected (AMD Linux)

The published Lotten galvanised batch hides 296 original `MeshInstance3D` fittings but retains the GLB hierarchy for named ferry interactions. An isolated game copy of main `38ab6c8c` additionally set `mesh_node.mesh = null` after hiding each selected fitting. The active game tree was untouched. Pinned Godot NG build 2 imported the candidate and passed `ferry_passenger`, including crossings, moorings, waves and resume.

A first graphical 120-frame Bakery pair was invalid for timing because another X11 graphical review overlapped it. It retained route and focus parity, identical draws/primitives and a pixel-identical endpoint. After that review completed, an uncontended 120-frame A/B/B/A showed a timing difference that shrank from 0.787 to 0.095 ms paired median; this was too unstable to promote.

An uncontended graphical 600-frame Bakery evening-rain A/B/B/A then used fresh absolute XDG profiles, 960 × 600 OpenGL Compatibility, separate render thread, fixed 60 Hz simulation, Performance preset, 100 m view, radio/adaptive graphics off and equipment warmup. All four runs exited zero, retained focus for 600/600 frames, and matched player checksum `3378601536` and traffic trajectory checksum `1327399636`. Median draws and primitives were 9,970.5 and 2,075,283 in every run. All four endpoint PNGs were pixel-identical.

| Run | Variant | Median frame | Median render CPU |
| --- | --- | ---: | ---: |
| A1 | Published hidden meshes | 13.27 ms | 6.126 ms |
| B1 | Clear hidden mesh resources | 13.67 ms | 6.286 ms |
| B2 | Clear hidden mesh resources | 13.96 ms | 6.534 ms |
| A2 | Published hidden meshes | 13.76 ms | 6.434 ms |

Per-frame paired median A−B was **−0.289 ms** for A1/B1 and **−0.146 ms** for A2/B2; negative values mean the candidate was slower. Paired render-CPU medians were −0.105 and −0.116 ms. Clearing the invisible meshes did not reduce rendered work and did not improve Linux FPS. Retain the published batch and hidden source meshes. No Windows claim follows.

Raw logs, CSVs and images: `/home/yeager/.cache/lotten-release-trial/long/`. The isolated candidate is `/home/yeager/.cache/harbortown-lotten-release-candidate/`.
