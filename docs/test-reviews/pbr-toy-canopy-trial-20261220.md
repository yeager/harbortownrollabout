# Toy Harbour woven-canopy PBR trial — isolated, 2026-12-20

Source asset: committed `environment/toy_canopy.glb`. The original Bob/Blender review cites [striped storefront photographs, p. 2](https://media.villagepreservation.org/wp-content/uploads/2021/04/14223033/application3.16.15-1.pdf#page=2) and [awning frame/fabric reference, p. 11](https://apolloblinds.com.au/wp-content/uploads/2017/10/Apollo_Awnings.pdf#page=11). This trial keeps its six colors and geometry. No reference pixels were copied.

Blender 5.3.1 imported the committed GLB, generated a 128×128 grayscale woven roughness map, connected it to the Ivory, Coral, Mint, and Ocean fabrics, and exported `toy_canopy_pbr.glb`. Godot NG a1e61e917 imported baseline and candidate in an isolated minimal project. The same 1152×720 X11 Compatibility camera/light setup captured [baseline](images/toy-canopy-pbr-base-20261220.png) and [candidate](images/toy-canopy-pbr-candidate-20261220.png) images with exit 0 and no logged errors. The candidate shows subtle woven highlights; 11,535 of 829,440 pixels differ by more than one RGB unit, maximum channel delta 36. This is a material appearance trial, not an in-city review.

| | Baseline | Candidate |
| --- | ---: | ---: |
| GLB bytes | 86,648 | 96,500 |
| Meshes / primitives / materials | 1 / 6 / 6 | 1 / 6 / 6 |
| Embedded images / glTF texture records | 0 / 0 | 1 / 4 |

The extra map and four texture bindings may add sampling and import cost. No matched gameplay frame-time result exists, and the isolated view cannot establish an FPS improvement. This candidate is **not ready to integrate**: the build must be made reproducible in `tools/build_toy_canopy.py`, reviewed in the actual Toy Harbour street under day/night/rain lighting, and measured against committed main. Keep the existing GLB until then. Material Maker is not installed; Blender generated the map locally. No active checkout files were changed.
