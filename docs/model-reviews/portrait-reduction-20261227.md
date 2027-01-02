# Portrait geometry comparison

For the current defaults, see the [bundled cast review](bundled-cast.md). The following notes describe the earlier local trials.

The two private Tripo portrait exports are fitting studies. No personal source files, private links or new faces are included in the repository. The active game still uses its previous avatars. Keep the existing clothing and control logic until new full bodies pass standing, walking, seated steering and first-person camera checks.

## Geometry and image review

- Axel's logo outline was removed and the upper forehead and fringe rounded. The corrected full model and reduced portrait contain 1,753,650 and 40,314 triangles. The reduced model retains less fine hair detail.
- Alma's original and reduced portraits submitted 1,973,446 and 39,462 primitives in Godot. Preserving 5,095 front-facing texture seam vertices during reduction removed visible triangular forehead patches that normal transfer alone did not resolve. Some necklace and fine hair details remain softer.
- Reimported both reduced GLBs into Blender 5.3.1. Welding coincident UV seam vertices at 0.000001 model units left zero boundary or non-manifold edges. Reviewed front, three-quarter, side and distance views in Godot. The portraits include shirt fragments that need trimming to match the new collars. The original source artwork and the [standing pose reference](https://commons.wikimedia.org/wiki/File:Jookpub_pose_reference_-_Standing_136.jpg) informed the fitting study.

## Isolated rendering check

Linux AMD, NG 26443087b Compatibility, 960 × 600, fixed 60 Hz simulation, safe render thread, no VSync. A private scene displayed two portraits under one directional light with constant ambient light. No gameplay or city simulation. Both pairs were loaded and switched by visibility. Each fresh profile passed a 30 s preflight and 40 s PID guard on CPUs 6–7 and 22–23. Both variants warmed up before measurement. Discarded 20 intervals per block before measuring 90 focused post-draw intervals per block. A is the full pair and B is the reduced pair.

| Order | A mean ms | B mean ms |
| --- | ---: | ---: |
| ABBA | 4.063 | 1.091 |
| BAAB | 4.071 | 1.083 |
| Pooled | 4.067 | 1.087 |

Across 720 samples, p95 fell from 4.307 to 1.258 ms and p99 from 4.378 to 1.365 ms. The two pairs submitted 3,727,096 and 79,776 primitives. Repeated images of the same version matched exactly in each run. The two versions differ visibly. Excluded an earlier candidate with forehead artifacts and its rejected reverse-order run. These figures measure the portrait assets alone and establish neither Windows performance nor a gameplay FPS improvement.
