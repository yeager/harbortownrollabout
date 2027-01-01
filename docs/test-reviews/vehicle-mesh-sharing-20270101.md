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

## Five models using the shared surface importer

Base 610b8a03 on AMD Linux. Run `python3 tools/dedupe_glb_meshes.py vehicles/{lotten,ride_on_mower,ice_cream_van,tractor_snow_blade,snowmobile}.glb` in Bash after re-export. Reimport using Godot NG 26443087b. The stock `model_surface_import.gd` runs unchanged. Normalizing every mesh reference to its primitive signatures and every embedded image to its bytes gave identical documents after excluding the storage tables. This also checked the snow blade's wear and abrasion images.

### Isolated Forward+ measurements

Each process loads one model at a time at 960 × 760 on RADV Raphael. Subtract the empty viewport's buffer reading after 12 warmup frames. Fit the snowmobile belt and advance it by (0.18, 0.04) before each capture. Aim a 34° camera at the combined mesh bounds from 1.72 times the longest dimension along normalized directions (0, .14, 1), (1, .5, 1), (1, .1, 0) and (0, .22, −1). Use white ambient energy 0.55 and a shadowed sun rotated (−50°, −32°, 0°). Wait 12 frames per view. Mesh bounds matched. OpenCV found zero differing pixels in all 20 pairs.

| Model and visual reference | Meshes before → after | Renderer buffer bytes before → after | Quarter-view draw calls before → after |
| --- | ---: | ---: | ---: |
| [Lotten](../model-reviews/lotten-access.md) | 659 → 316 | 6,792,232 → 3,512,688 | 1,470 → 838 |
| [Ride-on mower](https://www.husqvarna.com/in/ride-on-front-mowers/r214c/) | 255 → 174 | 6,878,816 → 4,371,504 | 520 → 368 |
| [Ice cream van](https://www.wayke.se/artiklar/kopa-bil/hemglassbilarna-staeller-om-fran-diesel-till-el) | 490 → 249 | 6,349,332 → 3,844,604 | 1,071 → 616 |
| [Tractor snow blade](https://www.argnaniemonti.eu/eng/products-detail/hydraulic-snowplough-runner-mini-with-springs-for-50-hp-tractors/33/) | 174 → 99 | 4,575,372 → 2,637,292 | 352 → 210 |
| [Snowmobile](https://www.yamaha-motor.ca/fr/neige/motoneiges/sur-piste/sidewinder-l-tx-le-eps-2024/2024-SW1NLLPQL) | 182 → 104 | 2,174,664 → 1,332,480 | 245 → 191 |

![Revised models in table order, four comparison views each](../verification/shared-fleet-five.jpg)

The five GLBs together went from 21,714,160 to 13,191,332 bytes. Scores stay unchanged. These comparisons establish visual preservation. They do not measure likeness to the linked references. Runtime batches such as Lotten's 296 galvanised fittings already reduce draws in town.

### Gameplay checks

Fresh profiles passed `ferry_boarding_walk` at both landings, `mower_perimeter` with both driver grips and seven mowing passes, `ice_cream_route -- --continuous` with all three customers, and `tractor_grit` with winter traction and controls. Graphical `snowmobile_tread` passed 4,096 tread positions and 67 steering angles per ski.

### Ice cream van in town

A paused town on Linux Forward+ retained its runtime fittings. Swap only the 451 instances that still reference imported van meshes and keep their in-game materials. Aim at local (0, 1.3, 0) from (6, 3, 7) and (−6, 3, −7), with the far plane at 35 m. Use 25 warmup frames per view, then 12 settling frames before each sample block. In each process compare four original and four shared blocks per view. A is original and B is shared. The table reports the median of the four block readings per configuration. Each block uses the upper middle reading after sorting.

| Order and frames per block | View | CPU ms A → B | GPU ms A → B | Draw calls A → B |
| --- | --- | ---: | ---: | ---: |
| ABBA BAAB, 32 | Front | 14.98 → 14.50 | 15.06 → 14.84 | 5,994 → 5,642 |
| ABBA BAAB, 32 | Rear | 13.71 → 13.92 | 20.23 → 21.14 | 6,472 → 6,112 |
| BAAB ABBA, 48 | Front | 16.50 → 12.59 | 14.18 → 14.47 | 6,388 → 6,040 |
| BAAB ABBA, 48 | Rear | 19.93 → 20.08 | 20.47 → 20.63 | 6,516 → 6,155 |

Compare within each process because baseline scene counts varied between launches. The van saved 348–361 calls. Front captures matched exactly. The first rear comparison changed 6,608 pixels in the background vegetation, with 6,638 changing between two consecutive shared blocks. The reverse run gave 6,571 versus 6,498. GPU time was higher from the rear in both trials. The advantages are smaller files, lower buffer use and fewer draws. Neither a gameplay FPS gain nor Windows performance is established. Both Wayland benchmarks required termination during shutdown after logging all samples.

## Thirty-seven further models compared after import

Base ef51de2c, rechecked unchanged on c5e0e59d. `tools/dedupe_glb_meshes.py` was applied to every remaining file in `vehicles/` with repeated primitives, except models edited elsewhere that day and the articulated dumper. 3,013 meshes now share an earlier one. The 37 files went from 98,579,620 to 78,480,240 bytes. The aircraft tug had nothing to share.

Files: A-tractor, motorhome, caravan, ambulance helicopter, asphalt paver, supercar, grand tourer, camper van, classic estate, classic fastback, electric kick scooter, food truck, gullwing coupe, hooklift container, ladder truck, telehandler, motorboat, compact MPV, police minibus, police helicopter, classic cruiser, rally coupe, road roller, kebab van, tandem roller, taxi, track coupe, three tram models, tractor unit, all-terrain vehicle, wheel loader, winter tool carrier, work carrier wheels, patrol outboard and patrol radar.

The articulated dumper is excluded. Its collision bake records the SHA-256 of `articulated_dumper.glb`, and `load_compound` asserts when the file changes. Rebake the proxies in the same change if that model is ever shared.

### Imported scene comparison

`tools/imported_vehicle_signatures.gd` writes one line per node of every imported scene in `vehicles/`: path, class, transform, visibility, shadow and LOD settings, and per surface a digest of the vertex arrays, the native LOD indices, the format and the material properties. Pinned Godot NG 26443087b, headless, after a full reimport on each side.

Before and after were identical across all 151 files: 23,618 nodes and 23,211 surfaces. Many of these models use import scripts that restyle parts by name, so this confirms no shared mesh picked up another part's finish.

### Renders and scenarios

Eighteen drivable models from this batch were loaded through the game and rendered from four angles, 72 images per side, on llvmpipe at 960 × 760. The only differing pixels were the same two distant background patches in the quarter views, plus one background pixel in one side view. As assembled, their 6,397 mesh parts use 4,269 unique meshes instead of 5,346 and 36.8 MB of mesh data instead of 43.1 MB.

82 of 91 related headless scenarios passed. Seven articulated dumper scenarios failed on the unchanged dumper model in this environment, and `rally_gauge_marks` and `vehicle_panel_stability` need a graphical display.

### Limitations

Software rendering on a two-core cloud machine. The non-drivable models, including the trams, helicopters, boats and rollers, were covered by the import comparison and scenarios but not by image comparison. Frame time, GPU memory and Windows were not measured.
