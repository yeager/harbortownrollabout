# Packed tram gangways

The moving tram and return train previously rebuilt each bellows and floor using thousands of individual ImmediateMesh calls. The replacement submits two ArrayMesh surfaces with indexed bellows panels and a cached index buffer. The original contour, fold profile, flat panel normals and threshold positions are retained.

On AMD Linux with pinned Godot NG build 2 `26443087b`, a private headless A/B/B/A benchmark generated 80 moving poses per joint. Original runs took 21.042 and 19.066 ms in total. Packed runs took 10.598 and 10.575 ms. This measures mesh generation in isolation, roughly 0.11–0.13 ms saved per joint update. It does not establish a city FPS gain or Windows performance.

`tests/tram_gangway_geometry.gd` compares expanded triangle positions, normals and materials against the previous implementation across 12 poses. The street tram, full-length start, passenger, meeting and road-yield scenarios passed on the pinned engine. A separate AMD OpenGL rendering of the original and packed meshes at the same camera and light produced pixel-identical 640 × 480 captures. The rendered city route and native platform timings remain unmeasured.
