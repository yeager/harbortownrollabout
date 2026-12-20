# Lotten galvanised fittings batch, AMD Linux, 2026-12-20

The game was tested from an isolated archive of `eddc5736` using pinned Godot NG `a1e61e917`. The active product patch is a surgical insertion into the later main tree. Linux measurements below do not establish Windows performance.

## Selection and build

Lotten's GLB has 654 nodes, 652 leaf meshes, 16 materials, no skin or animation. Its largest single opaque material group is 296 fixed `Galvanised fittings` meshes, 48,112 triangles. The model also contains 188 `Painted aluminium` meshes, 31,400 triangles. A two-material runtime trial improved local ferry-view frame time but changed 10,183 ferry pixels in a 960×600 end image. Isolated material tests found nearly all of this came from Painted aluminium: its unshaded near-view image differed by about 35,052 pixels, whereas galvanised-only differed by 11 pixels. Painted aluminium remains unmodified.

`tools/build_lotten_batch.gd` imports the source `vehicles/lotten.glb`, transforms the 296 fixed fittings into ferry-local coordinates, preserves their imported material and UVs, and saves `vehicles/lotten_galvanised_batch.res`. It checks material identity and exact part count. Two independent builds produced the same 1.8 MB resource, SHA-256 `8185737613c47b2bea7fbfb667d15798b51f0f16445020280ba0ec6f2b28b15b`, with 53,579 vertices and 48,112 triangles. All 296 source parts use Godot shadow casting `ON`, as does the prebuilt batch; the builder asserts this flag. At ferry creation the game adds this mesh and hides its 296 original rendered parts. The original GLB hierarchy and named nodes remain for radar, navigation lights, collision and ferry interactions. The batch is constructed before those named-node lookups.

## Visual and interaction checks

Pinned headless `ferry_passenger`, `ferry_motion_replay` and `boat_wakes` scenarios passed for the prebuilt-resource candidate. Matched standalone X11/OpenGL Compatibility captures from 9 m and 40 m, by day and night, differed from the original in respectively **452, 399, 104 and 104 pixels**; the prebuilt version matched the prior galvanised-only runtime trial exactly. The ferry-following game end image is an evening **rain/wet-road** scene. It differed in **1,523 of 576,000 pixels**, all in ferry bounding box `(313,173)` to `(589,359)`; the original and candidate each reproduced their own end image exactly in repeated runs. Differences are tiny bright edges, fittings and reflected light, rather than a missing part or changed silhouette. The precise rasterization source is unproven; merging alters per-object culling/light assignment and increases drawn primitives. The original/candidate wet-scene crops were inspected side by side: railings, windows and ferry silhouette remain intact, with isolated bright-edge and reflection pixels. The precise rasterization mechanism remains unproven.

Private original/candidate/enhanced-difference crop: `~/.cache/harbortown-lotten-batch-eddc/prebuilt_abba/lotten-prebuilt-comparison.png`. Full captures, CSV and logs are in that same cache.

## Comparable ferry-view frame times

The original bakery route did not display Lotten and is excluded. Both test copies used the same 600-frame drive and traffic simulation with a camera following Lotten, so the ferry remained visible. Settings: AMD X3D CPUs `0-7,16-23`, safe render thread, X11/OpenGL Compatibility, 960×600, fixed 60 Hz simulation, Performance preset, 100 m view, 75% 3D scale, 24 m sun shadows, no adaptive graphics, equipment warmup or radio. A 97-file shader cache was warmed and unchanged through the accepted A/B/B/A runs. Every run exited 0 with 600/600 focus, identical per-frame player position and identical graphics settings.

| Run | Variant | Median frame | P95 frame | Median game update | Median draw calls | Median primitives |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| A1 | Original | 11.297 ms | 13.248 ms | 2.837 ms | 2,057 | 195,762 |
| B1 | Prebuilt galvanised batch | 10.913 ms | 12.168 ms | 2.808 ms | 1,467 | 282,290 |
| B2 | Prebuilt galvanised batch | 10.907 ms | 12.221 ms | 2.840 ms | 1,467 | 282,290 |
| A2 | Original | 11.367 ms | 13.202 ms | 2.837 ms | 2,057 | 195,762 |

Per-frame paired median savings were **+0.4485 ms** in A1/B1 and **+0.4805 ms** in A2/B2 (original minus batch). Draw calls fell 590 but triangles drawn rose by 86,528 because the merged surface has a larger culling box. This is a repeatable local ferry-visible Linux gain, not a city-wide or Windows claim. The additional primitive cost and bounded visual differences are the main limitations.
