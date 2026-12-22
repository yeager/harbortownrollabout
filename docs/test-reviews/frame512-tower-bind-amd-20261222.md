# Tower office first-use bind attribution — AMD Linux

This supersedes the earlier review's unknown individual owner and corrects its route-frame label. No product performance improvement is claimed. The diagnostic work did not change game runtime or the installed engine.

## Provenance and matched control

Game runtime source is archived main `f905d2f1`, with `scripts/main.gd` SHA-256 `153bda797ef8e410f29e329271c2c1ebf01d26905c3340952964089fdda8f123`. The isolated benchmark adds route markers and a MeshInstance3D/MultiMeshInstance3D public-RID owner map. Diagnostic engine source derives from pinned Godot NG build 2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb`, with local render-stage and bind timers; binary SHA-256 `89c4869b3565970f869efdf89d5de65359f8ffd4cf6fbeef9f3bd057ee76b352`. Product binary `/home/yeager/.local/bin/godot-4.8` SHA-256 `634b19fa0e10c9b5b45c70616bc1f9ac7cb19741391d2479644ec9637dfba252`.

Evidence directories: `run-klWHsO` (diagnostic) and `product-ArojSK` (product), under `/home/yeager/.cache/hb-frame513-evidence`. Both use the same persistent fixture, Safe render thread, X11 Compatibility, 960×600, fixed 60 Hz simulation, rainy Bakery drive, 100 m view, 75% 3D scale, 24 m sun shadows, no adaptive graphics/radio, warm-equipment, 600 samples, X3D cores 0–7/16–23 and fresh absolute XDG directories. The earlier preliminary diagnostic omitted --scale-3d-75 and is excluded from matched attribution.

Both accepted runs retain 600/600 focus, player checksum 3378601536 and endpoint(40.27648,2.879671), traffic start/finish 1522419590/4171852641 and trajectory 1327399636. Endpoint decoded RGB images have zero differing pixels. Diagnostic median 17.78 ms/P95 24.66 ms versus product 17.23 ms/P95 22.73 ms are an instrumentation context check, not an optimization comparison. CSV frame 512 is 50.204ms diagnostic /50.224 ms product; frame 513 is 24.665ms /24.430ms.

## Correct frame mapping

`tools/station_frame_times.gd:863` prints HB_ROUTE_MARK at loop entry, before simulation and `await process_frame`. That same positive loop iteration appends its elapsed time and is written as CSV frame=i+1. Marker 512 (drawn 576, usec 33539745) precedes the expensive draw; marker 513 (drawn 577, usec 33589956) follows it. Their interval 50.211ms matches CSV frame 512 at 50.204 ms within marker overhead. Therefore the expensive render is **CSV frame 512**, engine draw 577, HB scene frame 580. Calling it route 513 from the following marker was off by one. Historical filenames containing frame513 remain identifiers only.

## Exact owners

| Owner | Geometry local ID | Material local ID | Instances | Pass | Bind time |
| --- | ---: | ---: | ---: | --- | ---: |
| Sjöstadstornet/Tower office back walls |26046|12576|394|Opaque element 4153|17.095ms|
| Sjöstadstornet/Tower office glazing |26050|12580|394|Alpha element 7|15.732ms|

The public-RID map gives both exact geometry and material IDs, rather than inferring owners from neighboring allocation IDs. Engine RID low 32 bits correspond to `get_local_index`; renderer `sort.geometry_id` stores the mesh local index. Their shader versions are 13168369729550 (shader local 20) and 105441447116835 (shader local 43). Both use variant 1, specialization 26477179. HB scene 580 total 37.317ms includes opaque 19.581ms and alpha 15.997ms; culling 0.315ms; viewport 3D 37.817ms. The two expensive binds explain most measured pass wall time, but the timer does not separate compilation, driver linking or other binding work.

## Lighting and mitigation gate

Variant 1 is color instancing; specialization 0x194027b has omni overlap without spot/area/reflection/lightmap/fog, sky radiance and directional shadow PSSM2/PCF5 lighting in the base pass. It identifies lighting state, not the exact lamp node. Tower facade batching is built in `scripts/main.gd` functions `_build_quay_tower` and `_add_tower_facade_batch`. Its back-wall emission material and transparent office pane remain unchanged.

The unpublished candidate at `/home/yeager/.cache/hb-frame513-evidence/tower-candidate/equipment_warmup.gd` adds only exact live tower mesh resources as one-instance MultiMeshes in the existing omni-only offscreen region. Parser check passed. It has not been GPU tested. Prior corrected quay warmups matched shader identity but regressed warm-route median/P95 and were rejected. Require exact early variant/specialization evidence, route bind removal, paired product timing and graphical parity before accepting this new owner-targeted candidate. No Windows performance conclusion follows from this Linux evidence.

The variant and light-state interpretation comes from the pinned engine’s `drivers/gles3/shaders/scene.glsl` modes and `drivers/gles3/rasterizer_scene_gles3.cpp` variant selection, per-instance light caches and directional shadow specialization. This establishes instanced color rendering with omni overlap and directional shadows; the bind timer alone does not establish compile-only cost.
