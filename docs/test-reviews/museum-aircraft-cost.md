# Museum aircraft rendering trials on Linux

The four installed Tripo aircraft keep their existing meshes. The following trials used Godot NG 26443087b on the local AMD Linux machine. These results do not establish Windows performance.

## Vertex ordering

Meshoptimizer 1.2.0 reordered indices and vertex attributes per surface. An exact comparison of oriented triangles with all attributes and texture bytes passed. Each GLB remained the same size with one validator warning and no errors. A simulated 16-entry FIFO cache reported fewer misses on each main shell, but frame time did not improve consistently.

The Compatibility renderer ran at 960 × 760 in the paused city with seed 74. Each close view used two warm-up blocks followed by four blocks per variant, eight settling frames and 24 measured frames per block. The second run reversed the order. The table gives median elapsed milliseconds per frame, original → reordered. Concurrent load varied substantially.

| Aircraft | First run | Reverse run |
| --- | --- | --- |
| Mustang | 29.40 → 35.90 | 9.27 → 8.92 |
| Spitfire | 38.05 → 43.64 | 9.65 → 8.78 |
| DC-3 | 43.99 → 43.62 | 9.14 → 9.08 |
| Mosquito | 31.56 → 41.69 | 11.12 → 10.38 |

OpenCV found zero differing pixels in all six paired captures per run, including two wider views. Repeat only under stable GPU load or on a different target.

## Reduced meshes

Generating LODs for all four at load time cost about 157 ms. Loading precomputed indices for the three single-surface aircraft took 28–32 ms. Six paired AMD screenshots matched, but the timing comparison did not show a reliable GPU saving. A separate shadow proxy test was invalid because the Mosquito needs two surfaces. No experimental geometry or runtime loading changes shipped.
