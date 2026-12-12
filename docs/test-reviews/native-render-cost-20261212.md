# Native rendering investigation — 2026-12-12

## Outcome

Continue investigating ordinary-driving render submission and dirty spatial bounds. The geometry experiments below do not justify default activation: fewer submissions did not reliably reduce whole-frame time, and the merged geometry changed pixels. The Windows RTX 4060 lag and intermittent blue surfaces remain unresolved. No runtime, rendering default or released package changed in this investigation.

## Paired graphical experiments

Actual Radeon Renoir, Godot 4.8 RC 2 / Compatibility, 960 × 600, daylight/dry. Each experiment completed 640/640 focused samples and clean exit. The two moving-tram views use four blocks per view, ABBA / BAAB order, 60 settling frames and 80 measurements per block. The ordinary main callback is stopped and time scale is zero; both articulated trains are explicitly placed through the same 80 route positions, 0.1 m apart, during each measured block. These are diagnostics, not ordinary driving. Focus loss/regain within an interval is monitored in the new primitive experiments; the earlier detached-source fixture only checks endpoints.

| Experiment | Interior baseline → candidate ms | Exterior baseline → candidate ms | Result |
| --- | ---: | ---: | --- |
| Detach meshes from already-instanced seat sources | 69.132 → 67.8975 | 41.3055 → 42.1845 | Setup cost falls, whole-frame benefit is mixed |
| Native instancing of equivalent direct-child primitives | 64.4365 → 64.344 | 38.270 → 37.203 | Insufficient interior improvement |
| Merge eligible fixed primitive geometry by equal finish | 66.742 → 72.010 | 38.6085 → 40.623 | Slower and image differences; reject activation |

Absolute timings across these invocations are not an A/B comparison. Actor randomization, host conditions and effective baseline geometry differ between experiments. The detached-seat experiment uses source `39d167a3b` with `--experimental-tram-seats`; the other experiments use `ba72ef619` with existing optimization flags off.

**Detached seat sources:** 688 layer-zero originals temporarily use `mesh = null` while their existing native instances continue drawing. All original meshes and per-surface overrides are restored and asserted after the run. Median setup CPU drops 2.6995 → 2.053 ms inside, 2.750 → 2.1235 ms outside. Final image pairs are pixel-identical. This does not establish a uniform frame-time improvement. It remains cache-only.

**Equivalent primitives:** 496 immutable direct-child parts become 88 native groups across the six carriages. Mesh arrays and stored material properties are compared exactly after hashing; arrays, material/shadow/LOD/GI state and parent visibility are preserved. Final image pairs are pixel-identical. Interior calls 31687.5 → 31217.5, primitives 3675036 → 3678978; exterior calls 20422 → 19687, primitives 2369599 → 2371207. Setup CPU drops 2.493 → 2.1715 and 2.4165 → 2.130 ms. Group culling can submit more triangles; smaller call counts alone do not prove a win.

**Merged primitives:** 1106 eligible fixed parts become 80 surfaces. Moving doors, steps, people, controls and wheel/pantograph ancestors are excluded. Transparent, emissive and triplanar materials are excluded. The candidate handles only primitive meshes; imported ArrayMesh LODs are untouched. Every emitted vertex position is checked against the transformed source, with original index counts retained. A fresh-profile headless audit passed for all six carriages. The initial prototype incorrectly called an ArrayMesh-specific index-count method on BoxMesh; using the actual index arrays fixed that cache-only prototype.

Merging reduces interior calls 31629.5 → 30422 and exterior calls 20422 → 18546, while setup drops 2.535 → 1.850 and 2.389 → 1.775 ms. Render CPU/GPU and whole-frame times nevertheless increase. Final pairs differ at 519 / 31 pixels, maximum channel differences 166 / 13. Both primitive candidates' interior and exterior images were inspected. Precise causes of the merged shading/raster differences are not established; unchanged vertex positions do not prove pixel equivalence. No model or quality score is updated.

**Zero-energy lights:** a separate held fuel-station test temporarily hides 24 visible lights whose energy is exactly zero. The same light remains zero when toggled; all are restored at completion. Four blocks per each of two stationary camera views use the established renderer-comparison controls. Overview median 30.789 → 30.8585 ms; close 41.004 → 40.0195 ms. Calls/primitives are unchanged and final pairs pixel-identical. Overview blocks 29.267 / 30.4975 / 31.5975 / 31.2605; close 41.5045 / 40.1755 / 41.8865 / 39.4275 ms. Drift and this small mixed result do not establish an important speedup; no light behavior changes.

These four experiments total 2560 focused measurements. Their data cannot be pooled into one FPS estimate.

## Native stack sampling during ordinary driving

Linux `perf stat -e task-clock -- true` was denied with `perf_event_paranoid=4`. The system setting was left intact. GDB can launch and trace an owned child, so the diagnostic uses only its own isolated game process with fresh user data. No unrelated process was attached or stopped.

Official symbols were obtained from the [Godot 4.8 RC 2 release](https://github.com/godotengine/godot-builds/releases/tag/4.8-rc2). Archive SHA-256 `026289a203da44bebb2683b089390c26f2ce12b45ca00d220dd704850895fc3a`, binary/symbol Build ID `685539540f462b8f8aa34736c350e8017a67ab71` and GNU debuglink CRC were verified. This matches the installed engine's `5ba7e0ac4` source version.

The initial attempt expanded full debug information while the game was paused. Those long debugger stops exhausted the ordinary 30-second capture window after only a few frames, and the fixture's movement assertion failed. Its two stack snapshots, one already in error-reporting code, are excluded from statistical conclusions. Its frame times are not performance evidence.

The corrected method keeps debug information unloaded while the game runs, samples instruction addresses, then resolves them offline against the verified symbol table. It bounds the workload by 360 actual frames, using normal callbacks, traffic, audio, HUD and quarter-throttle forward/reverse controls on the established fuel-station segment. It collects 90 stop snapshots at nominal 0.25-second intervals between completed collections; each records up to 24 physical frames per thread, without arguments or locals. The game moved x −209 to −189.472 m and exited normally. GDB remained about 110 MB RSS in an observed sample, instead of the full-symbol attempt's multi-GB resident set.

These are wall-stop snapshots, **not CPU-event percentages**. Debugger pauses perturb scheduling and timing. A single limited route and Radeon/GL run cannot establish Windows behavior or a precise frame-cost decomposition. Bounded stack depth and optimized/LTO symbols can omit inline/source-line detail.

| Main-thread observation | Snapshots containing it, out of 90 |
| --- | ---: |
| `RenderingServerDefault::_draw` | 75 |
| `RasterizerSceneGLES3::render_scene` | 57 |
| `RendererSceneCull::update_dirty_instances` | 17 |
| `SceneTree::process` | 13 |
| `RasterizerSceneGLES3::_fill_render_list` | 12 |
| `DynamicBVH::update` | 10 |

Counts overlap; do not add them. Main-thread top addresses are in Godot in 59 snapshots, libc in 23 and Mesa/Gallium in eight. libc frames occur under rendering, uniform binding, worker waiting and window checks; they are not all established as GPU waits or all active CPU work. Nearest-symbol decoding and separate addr2line probes support coarse function names, not blame on an exact optimized source line.

The engine's [rendering update path](https://github.com/godotengine/godot/blob/5ba7e0ac415f3c73859c42241a0c4c174f7d29a1/servers/rendering/renderer_scene_cull.cpp) and [GLES3 draw path](https://github.com/godotengine/godot/blob/5ba7e0ac415f3c73859c42241a0c4c174f7d29a1/drivers/gles3/rasterizer_scene_gles3.cpp) are the next concrete investigation areas. Test transform-update suppression only on already replaced, non-rendering source nodes before considering broader changes: [Node3D notifications](https://docs.godotengine.org/en/latest/classes/class_node3d.html#class-node3d-method-set-notify-transform) are enabled by renderable nodes for correctness. This report does not propose blanket suppression or a verified engine patch.

## Evidence and cleanup

Local cache roots under `~/.cache/harbortown-tests/`:

- `tram-seat-detached-sources-20261212/`, `tram-primitive-groups-20261212/`, `tram-primitive-merge-20261212/`, `zero-energy-lights-20261212/`: CSV, summary JSON, paired images; sibling logs record completion.
- `tram-primitive-merge-audit-20261212.log`, cache-only helper/harness sources and `native-and-primitive-manifest-20261212.json` record structure checks and source hashes.
- `native-driving-addresses-20261212/`: raw and decoded stacks, executable maps, copied symbol table, address checks and summary. Its sibling log records normal exit and 90 samples. `sample-godot-addresses.gdb`, `native-driving-frames-profile.gd` and `decode-native-samples.py` retain the sampling method.
- `godot-symbols-4.8-rc2/manifest.json` and `cleanup.json` retain provenance. After checking for open readers, the owned archive and full symbol file were deleted: **1816255978 bytes recovered**. The decoded symbol table and result data remain. No original project files or unrelated applications were cleaned up.

Only this review and precise work-list/memory entries are published; raw host/process data and generated captures stay local. `git diff --check` passes. No portable FPS improvement is claimed.
