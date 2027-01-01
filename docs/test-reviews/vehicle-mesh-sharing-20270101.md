# Shared identical meshes in eleven vehicle models, 2027-01-01

Base 34ec8151. A scan of `vehicles/*.glb` found 6,514 of 23,159 mesh primitives byte-identical to an earlier primitive with the same material in the same file, about 48 MB of vertex data. Vertices were already welded (8,415,452 stored, 8,411,428 unique) and every import already generates LODs.

## Change

`python3 tools/dedupe_glb_meshes.py vehicles/NAME.glb` points every unskinned node at the first mesh whose primitives, materials, weights and extras are identical, then drops unreferenced meshes, accessors and buffer views and repacks the binary chunk. Node names, order, transforms, hierarchy, materials and kept vertex data are unchanged. Re-exporting a model from Blender restores the duplicates, so run the tool again after an export.

Applied to eleven vehicles that have no import script and were not otherwise edited that day: heavy recovery truck, hooklift truck, garbage truck, off-road vehicle, tipper truck, long-nose truck, shopping trike, electric pickup, luxury saloon, vintage car and emergency doctor SUV.

## Results

Files shrank from 56.2 MB to 40.3 MB. As assembled by the game:

| Vehicle | Mesh parts | Unique meshes | Mesh data MB |
| --- | ---: | ---: | ---: |
| Heavy recovery truck | 405 | 389 → 173 | 4.63 → 2.64 |
| Hooklift truck | 254 | 243 → 139 | 2.99 → 1.58 |
| Garbage truck | 492 | 483 → 311 | 3.69 → 2.62 |
| Off-road vehicle | 275 | 269 → 175 | 1.56 → 1.08 |
| Tipper truck | 412 | 374 → 263 | 2.66 → 1.89 |
| Long-nose truck | 416 | 380 → 237 | 4.89 → 3.84 |
| Shopping trike | 396 | 386 → 221 | 3.52 → 2.77 |
| Electric pickup | 289 | 282 → 198 | 2.81 → 2.17 |
| Luxury saloon | 219 | 215 → 132 | 1.94 → 1.29 |
| Vintage car | 138 | 138 → 106 | 1.45 → 1.02 |
| Emergency doctor SUV | 131 | 104 → 88 | 9.21 → 8.30 |
| Total | 3,427 | 3,263 → 2,043 | 39.35 → 29.20 |

Mesh data counts vertex, attribute, index and LOD index bytes of each unique mesh. Draw calls are unchanged, so no frame-rate gain is claimed.

`docs/ModelRegister.md` counts triangles in stored meshes, so its totals for these eleven files fall even though the rendered triangles are the same.

## Verification

- A separate script compared every node before and after: properties and resolved geometry, material and transform were identical in all eleven files.
- Pinned Godot NG 26443087b, Linux Compatibility on llvmpipe, 960 × 760, full city loaded and paused, seed 74, fresh profiles. Each vehicle was loaded through the game and rendered from front quarter, rear quarter, side and top. Original and shared models were compared in separate processes after a 12-frame warm-up.
- Side and top views: zero differing pixels for all eleven vehicles.
- Quarter views: the only differing pixels were two distant background patches (4 and 934 pixels) at the same screen position for every vehicle. Two runs of the unmodified models differ in the same patches.
- 24 of 25 related scenarios passed headless, covering heavy recovery, towing, hooklift, container mechanism, long-nose truck, garbage truck, electric pickup, tipper, off-road course, doctor car, vehicle names and fleet parking. `heavy_recovery_swap_resume` fails at its line 36 assertion with the original model as well.

## Limitations

This ran on a two-core cloud machine with software rendering, not the AMD workstation. Load time was too noisy to report. GPU memory and Windows were not measured. Lamps, doors and other moving states were covered only by the listed scenarios, not by image comparison.

## Bulldozer on AMD Linux

On main at 278ffeda, the largest remaining duplicate payload among unskinned vehicles was in the bulldozer. After a Blender export, run `python3 tools/dedupe_glb_meshes.py vehicles/bulldozer.glb` before importing. The existing dozer finish importer sets materials by material name and requires no changes.

The GLB shrank from 6,348,384 to 3,783,572 bytes and the imported scene from 5,368,237 to 2,982,709 bytes. Unique meshes fell from 261 to 126. All 261 mesh paths retained their transforms, surface arrays, LOD indices, material names and albedo colors. Shadow mesh presence, first shadow surface arrays and LODs also matched. The register counts 105,920 stored triangles after sharing. Both scenes still contain 188,192 triangles across all mesh instances before fitting the animated belts.

Godot NG 26443087b, RADV Raphael, Vulkan Forward+, 960 × 760, separate processes. Sample renderer buffer memory after 12 empty frames and subtract that baseline from each loaded reading. Fit the gameplay tracks and advance by (0.32, 0.08) once per view. Use a 33° camera aimed at (0, 1.55, 0), a shadowed directional light rotated (−50°, −32°, 0°) and white ambient energy 0.55. Capture after 20 frames per view.

| Camera position | Draw calls before | After | Changed pixels (OpenCV) |
| --- | ---: | ---: | ---: |
| Rear (0, 3, −12) | 638 | 368 | 0 |
| Rear quarter (9, 5, −10) | 573 | 302 | 0 |
| Side (13, 2, 0) | 572 | 299 | 0 |
| Front (0, 3, 12) | 644 | 338 | 0 |

Renderer buffer use above baseline fell from 8,318,344 to 4,663,816 bytes in every view. These are isolated model measurements. A separate forced-draw timing trial varied from 5 to 29 ms per frame with the desktop game running. Two timing processes stalled on shutdown. No gameplay FPS or Windows conclusion follows. The appearance score stays at 60/100.

Graphical `track_shoe_transforms` passed through reversal, turning and loop transitions. Headless `construction_site` passed including pallet contact, re-entry and 66–68 mm blade clearance.

## Recovery retest on AMD Linux

The earlier line 36 failure checks command arguments. Run `tests/heavy_recovery_swap_resume.gd` with `-- --seed-bus`, then `-- --resume` in a new process sharing the same isolated user data. Repeat in a fresh directory with `-- --seed-truck` and `-- --resume`. All four processes passed on 278ffeda with headless fixed 60 FPS. Both loaded convoys retained their delivery destination after reboarding.
