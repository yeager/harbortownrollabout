# Bridge trim batching experiment

A fresh AMD OpenGL starting-camera inventory identified hundreds of individual bridge trim meshes. The candidate grouped the kerbs, footway paving and drip strips into spatially chunked MultiMeshes. Deck and edge-beam collision and camera solids remained unchanged.

## Results

A held-scene graphical comparison used the pinned Godot NG build, AMD Mesa OpenGL Compatibility, daylight and a 1024 × 640 viewport. The diagnostic reconstructed individual boxes from the same transforms and dimensions, then alternated individual, batched, batched and individual rendering. Each block used 20 settling draws and 64 measured frame intervals.

| Camera | Individual 1 | Batch 1 | Batch 2 | Individual 2 | Draw calls |
| --- | ---: | ---: | ---: | ---: | ---: |
| Starting street | 26.040 ms | 29.075 ms | 19.549 ms | 20.849 ms | 23,886 to 23,597 |
| Bridge approach | 16.812 ms | 16.694 ms | 17.052 ms | 16.469 ms | 6,474 to 6,015 |

The host was under other CPU load and the starting-camera timings drifted substantially. The bridge approach also failed to show a consistent improvement. The four inspected camera captures retained the bridge appearance, with small differences around the trim and unrelated moving objects. The comparison does not establish a gameplay FPS gain or Windows performance.

## Decision

The candidate was removed. Revisit only with a quieter, pressure-guarded route comparison or evidence that these meshes dominate a newly measured bottleneck. Draw-count reduction alone was insufficient for acceptance.
