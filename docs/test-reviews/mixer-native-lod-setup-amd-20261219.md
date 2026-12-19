# Construction mixer native-LOD batch trial — AMD, 2026-12-19

The construction-site cost isolation on 14 December attributed 1,468 close-view draw calls to the two concrete mixers. Its older fixed-chassis batch saved draw calls but raised triangle count and did not improve frame time consistently. This follow-up tried the existing `parked_vehicle_batch.gd` path, which preserves imported LOD index buffers, on only the opaque Graphite trim and Brushed equipment metal meshes immediately below each imported tipper assembly. Wheels, occupants, lights, drum, chute and moving pivots were outside this explicit selection. The experiment changed only a copy of the benchmark under `~/.cache/harbortown-tests/mixer-native-lod-20261219.gd`.

The corrected selection offered 151 source mesh instances per mixer; the helper's safety checks accepted 25 per mixer and merged them into two surfaces per mixer. An earlier invocation accidentally passed an empty explicit selection and is excluded. A later inspection expression used a nonexistent method and caused a script error after the batch returned; that run is also excluded. The process remained active after this error until stopped, so its memory use is not evidence of batch setup cost.

The valid 960 × 600 OpenGL Compatibility runs used the pinned Godot NG build, performance preset, 100 m view, 75% 3D scale, fixed dry night, warm route, 60 Hz simulation, no radio and isolated preferences on the same AMD host. All measured frames retained window focus. Driver path and traffic trajectory checksums matched within each frame-count group. The 60-frame order was candidate/control/control/candidate; the 120-frame order was control/candidate.

| Frames | Run order | Median frame time (ms) | Median draw calls | Median primitives |
| --- | --- | --- | ---: | ---: |
| 60 | candidate / control / control / candidate | 20.84 / 22.16 / 21.38 / 20.92 | 7567 / 7623 / 7623 / 7567 | 692897 / 689781 / 689781 / 692897 |
| 120 | control / candidate | 21.92 / 22.18 | 7648 / 7590 | 718989 / 721355 |

The 60-frame pairs favored batching by 1.32 and 0.46 ms, but the longer pair reversed by 0.26 ms. The candidate saved 56–58 median draw calls while adding 2,366–3,116 median primitives. Paired final images differed in 41/29 pixels at 60/120 frames; the 120-frame maximum channel difference was 12. The candidate screenshot was inspected and showed the expected mixer and construction scene. This is not a repeatable frame-rate improvement, so no production code, asset or graphics default changed. Raw CSVs, logs and images are in `~/.cache/harbortown-tests/mixer-native-lod-20261219-run/`. Further work must reduce more draw calls without increasing triangle count. Linux results do not establish Windows performance.
