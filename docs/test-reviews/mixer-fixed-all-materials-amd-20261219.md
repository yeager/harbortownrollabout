# Construction mixer fixed-chassis material batch — AMD, 2026-12-19

The preceding Graphite trim/Brushed equipment metal trial offered 151 source meshes per mixer but the batch helper accepted only 25. An inspection of the pinned Godot NG scene showed that all 126 rejected parts were already hidden (principally the tipper components displaced by the concrete mixer). This follow-up selected every direct mesh child of the imported tipper assembly, across materials, while keeping wheel subtrees, occupants, mixer drum, chute and lights under their own roots. The existing native-LOD helper's visibility, material and geometry checks still applied. Only cache copies of the benchmark and, for the fine-LOD test, the helper were changed.

Each mixer offered 240 mesh instances. The helper accepted 94 and merged them into 11 surfaces; among the rest, 130 were hidden, 11 failed material rules and four had unsuitable mesh topology. A probe counted one more eligible mesh before material-group size filtering. The coarse helper used its normal 1.6 LOD transition bucket step. The fine cache copy used 1.05 to defer less extra geometry. A 60-frame construction-site avenue comparison used the same pinned engine, AMD OpenGL Compatibility renderer, performance preset, 100 m view, 75% 3D scale, fixed dry night, warm route and isolated preferences as the earlier trial. A further 120-frame control/fine pair used those same settings. Every measured frame retained focus, and the paired driver and traffic trajectory checksums matched.

| Frames | Variant | Median frame time | Median draw calls | Median primitives |
| --- | --- | ---: | ---: | ---: |
| 60 | Control | 22.16 ms | 7623 | 689781 |
| 60 | Coarse 1.6 | 23.48 ms | 7427 | 705303 |
| 60 | Fine 1.05 | 22.11 ms | 7427 | 700435 |
| 120 | Control | 20.49 ms | 7648 | 718989 |
| 120 | Fine 1.05 | 21.44 ms | 7450 | 723571 |

The fine variant saved 198 median draw calls in the longer pair but added 4,582 median primitives and was 0.95 ms slower. The 60-frame fine variant was within 0.05 ms of its control, with 10,654 more primitives. The coarse variant was slower in its single short run. Final 60-frame control/fine images differed in 532 pixels; the candidate image was inspected and showed the expected construction scene. At 120 frames the paired final images were pixel-identical because the mixer was no longer prominent in that frame. These results do not support a production batch. The remaining mixer draw cost needs a representation that preserves per-part LOD and reduces triangles as well as draw calls. Raw logs, CSVs and images are in `~/.cache/harbortown-tests/mixer-native-lod-20261219-run/`. Linux results do not verify Windows performance.
