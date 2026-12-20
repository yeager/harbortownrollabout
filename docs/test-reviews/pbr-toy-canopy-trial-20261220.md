# Toy Harbour woven-canopy PBR trial — isolated, 2026-12-20

Source asset: committed `environment/toy_canopy.glb`. The original Bob/Blender review cites [striped storefront photographs, p. 2](https://media.villagepreservation.org/wp-content/uploads/2021/04/14223033/application3.16.15-1.pdf#page=2) and [awning frame/fabric reference, p. 11](https://apolloblinds.com.au/wp-content/uploads/2017/10/Apollo_Awnings.pdf#page=11). This trial keeps its six colors and geometry. No reference pixels were copied.

Blender 5.3.1 imported the committed GLB, generated a 128×128 grayscale woven roughness map, connected it to the Ivory, Coral, Mint, and Ocean fabrics, and exported `toy_canopy_pbr.glb`. Godot NG a1e61e917 imported baseline and candidate in an isolated minimal project. The same 1152×720 X11 Compatibility camera/light setup captured [baseline](images/toy-canopy-pbr-base-20261220.png) and [candidate](images/toy-canopy-pbr-candidate-20261220.png) images with exit 0 and no logged errors. The candidate shows subtle woven highlights; 11,535 of 829,440 pixels differ by more than one RGB unit, maximum channel delta 36. This is a material appearance trial, not an in-city review.

| | Baseline | Candidate |
| --- | ---: | ---: |
| GLB bytes | 86,648 | 96,500 |
| Meshes / primitives / materials | 1 / 6 / 6 | 1 / 6 / 6 |
| Embedded images / glTF texture records | 0 / 0 | 1 / 4 |

The extra map and four texture bindings may add sampling and import cost. This first isolated view could not establish an FPS improvement, so the candidate stayed outside the game pending the in-city follow-up below. Material Maker is not installed; Blender generated the map locally. No active checkout files were changed.

## In-city follow-up

An isolated archive of committed main `528b301f` reproduced the current canopy GLB byte for byte with Bob 0.1.5 and Blender (SHA-256 `2260c52d2b1ae2ed835a607da430e81b094750b05ba236f5e9c971e8c3663dd5`). Two candidate rebuilds also matched (SHA-256 `40e819359eac11f8e3d44357a15b15fb6e2d83847f20c01994349180c93c71df`, 96,540 bytes, 1,308 triangles). Both archives imported cleanly with pinned Godot NG and captured five fixed Toy Harbour day, night and rain views. The game applied 1874×972 to both variants despite the command-line size request. The [baseline](images/toy-canopy-pbr-city-base-20261220.png) and [candidate](images/toy-canopy-pbr-city-candidate-20261220.png) day-detail captures show unchanged geometry; the candidate's uneven highlights look mottled rather than convincingly woven. The in-city visual result does not justify replacing the existing fabric finish.

The first timing series was capped by VSync; the next still had the project's 60 FPS cap and one focus lapse. Both are excluded. The final fixed-camera, VSync-free, uncapped baseline/candidate/candidate/baseline run had 120 focused samples per run and exactly 1,365 draws and 290,506 primitives in every sample. Median frame times were **14.604 / 15.112 / 15.140 / 14.991 ms**. The candidate was about 0.33 ms slower on average, while baseline drift was 0.39 ms, so the small timing cost is uncertain. There is no measured FPS gain. The candidate is rejected on the current visual evidence and remains outside the game. Linux Radeon timing does not establish Windows performance. Logs, all ten in-city captures, and reproducible cache-only build scripts are under `~/.cache/pbr-toy-trial/`.
