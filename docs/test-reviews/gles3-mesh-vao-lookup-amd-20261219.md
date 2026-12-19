# GLES3 mesh VAO lookup diagnostic on AMD · 19 December 2026

An isolated editor from Godot NG `490fb26fa3127d410965fcfd077d84f1aca2ade1` counted consecutive identical lookup keys in `RasterizerSceneGLES3::_render_list_template`. The frozen game came from commit `2b97b472dd7fc4ac82a8e5c43a6c4b8ce1c53c4a`. The diagnostic did not skip or change a VAO lookup. It distinguished ordinary mesh surfaces from mesh-instance surfaces and included the surface pointer or instance RID, vertex-input mask and motion-vector flag in the adjacency check.

The 120-step bakery drive used X11/OpenGL Compatibility, the 96 MiB L3 CPU set `0-7,16-23`, safe render threading, fixed 60 Hz simulation, Performance preset, 100 m view, 75% 3D scale and evening rain. All 120 samples retained focus. Player checksum `2959828472` and traffic trajectory checksum `3535524723` matched the earlier route; the run exited 0 without runtime errors. The instrumented frame times are not an FPS comparison.

| Render pass | Ordinary surface lookups | Identical adjacent keys | Share | Mesh-instance lookups | Identical adjacent instance keys |
| --- | ---: | ---: | ---: | ---: | ---: |
| Opaque color | 752,432 | 109,568 | 14.56% | 6,551 | 0 |
| Transparent color | 14,624 | 1 | 0.01% | 0 | 0 |
| Shadow | 721,828 | 76,652 | 10.62% | 3,202 | 0 |
| **Total** | **1,488,884** | **186,221** | **12.51%** | **9,753** | **0** |

These are totals from 151 renderer frame IDs between route start and end, including frames outside the 120 timed samples. Per renderer frame, median ordinary lookups and adjacent repeats were 4,904/700 for opaque color, 96/0 for transparent color and 4,562/463 for shadows. The mesh-instance key diagnostic did not include current and previous vertex-buffer IDs, so its zero repeat count is descriptive, not a basis for a cache. Sorting groups some ordinary surfaces, but most calls would still use the existing short locked lookup. Earlier GLES3 uniform-upload suppression removed far more calls without a reliable frame-time win. A one-entry adjacent VAO cache therefore has weak expected value and was not implemented or benchmarked.

The diagnostic patch and raw log are at `~/.cache/harbortown-rt-sync-490/vao-diagnostic.patch` and `vao-diag-run/run.log`. The modified editor was saved as `vao-diag-godot.linuxbsd.editor.x86_64`; the isolated source was restored and its ordinary editor rebuilt successfully. The active engine worktree remains clean. Linux counts do not establish Windows performance.
