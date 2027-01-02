# Mipmaps and levels of detail on fitted bodies

Fitted bodies load from GLB at run time. Godot's editor import adds mipmaps and levels of detail, but run-time loading uploads the decoded image as is and keeps only the full mesh. Parked cars already prepare their own 1024 px textures and LODs. The driven car, the shared patrol car, both helicopters and the four museum aircraft did not. Each sampled three 2048 px textures without mipmaps.

[fitted_body_detail.gd](../../scripts/fitted_body_detail.gd) registers a glTF extension for files in the fitted body folder. It adds mipmaps, shell LODs with the same settings as parked cars, and anisotropic filtering. Plain mipmaps were tried first and blurred the side lettering at 14 to 20 m.

![Patrol and medical helicopter at 20 m, before and after](../verification/fitted-body-mipmaps.jpg)

Left is before, right is after, enlarged from 960 × 760. Most of the speckles on the medical helicopter disappear.

## Measurements

Game `b09ca8db`, Compatibility renderer, Mesa llvmpipe on two cores, switched within one process.

Flicker is the mean change in brightness levels (0 to 255) per quarter pixel of camera rotation, in a crop around the vehicle that includes some background:

| Distance | Patrol helicopter | Medical helicopter |
| --- | --- | --- |
| 14 m | 2.99 → 2.72 | 1.27 → 1.01 |
| 20 m | 3.94 → 3.52 | 1.74 → 1.35 |
| 35 m | 5.41 → 4.63 | 2.80 → 2.11 |
| 60 m | 7.10 → 5.80 | 4.44 → 3.24 |

Frame primitives fell by up to 49,000 in the helicopter and patrol views. Frame time changed by −2.7% to +5.7% across nine software-rendered views, with the increases at 7 m, so no speedup is claimed. That timing used plain mipmaps, without anisotropic filtering. Draw counts did not change.

Loading a body took about 60 to 100 ms longer, and about 200 ms longer for the vacuum truck with its 4096 px texture. This happens at startup for the permanent bodies and when changing vehicle. Mipmaps add a third to the texture memory of these bodies, about 16 MiB each at four bytes per pixel.

## Checks

- `tests/fitted_body_detail.gd` checks ten models and that parked textures stay at 1024 px. It fails when the extension is not registered.
- `tests/vehicle_body_catalog.gd`, `tests/vehicle_panel_stability.gd`, `tests/aviation_museum.gd` and `tests/hospital_helicopter.gd` passed with fitted bodies on the pinned engine.
- `tests/vehicle_gallery_drive.gd -- --local-bodies` drove five fitted bodies. Its parked-car check ran out of its 45 second decoding limit on this machine, with and without the change. See the workstation retest below.

## Radeon workstation

The 26443087b Linux editor drove the 50 fitted choices in two groups of 28 and 22 with 26 parked bodies per run. Both 26443087b and 84f437b4b checked ten runtime assets and all 106 catalog files. The newer engine repeated the A-tractor, vacuum truck and crossover drives, museum and hospital helicopter tests. The crossover retained working signals and readable dial centres in 28 matched views with and without the extension.

For the driving comparison, the asset was the optimized tridem from a5d45a11 in an isolated folder with its portrait. On the integrated Radeon under Weston, use the pinned editor, Mesa Compatibility, 960 × 760, disabled VSync and the X3D cores. Alternate plain and enabled launches in ABBA BAAB order. One additional enabled run stalled on shutdown after writing all captures. It was stopped and repeated. The eight completed runs each travelled 29.97 m. All four image comparisons showed the same differences, with 1,768–2,084 pixels per frame changing by over 16 channel levels.

| Metric | Plain | Extension |
|---|---:|---:|
| Median selection call | 800 ms | 992 ms |
| Median elapsed frame | 38.79 ms | 38.57 ms |
| 95th percentile frame | 51.45 ms | 53.91 ms |
| Median GPU frame | 11.39 ms | 11.96 ms |

Selection measures the menu callback only. Frame metrics are medians of six leg statistics in each of four runs per condition. In the first group the median frame took 2.24% longer and in the second it took 1.09% less time. GPU time rose 8.07% and 3.07% respectively. The primitive count fell 0.14% with no change in draws. Keep this as an image quality comparison. The truck chase camera does not demonstrate a speed gain.

A separate headless check timed four fresh shell decodes per condition for each of eight bodies. The old tridem took 273 ms without the extension and 439 ms with it. The crossover went from 94 to 176 ms and the A-tractor from 162 to 276 ms. This includes parsing, texture creation, building the mesh and generating the scene. The test did not isolate the cost of each processing step.

### Repeat the drive

Use the [replay](../../tools/fitted_truck_replay.gd) in the editor build. Set VEHICLE_DIR to the absolute directory containing tridem.glb and tridem.png and GODOT to the pinned binary. Start from the project root and run each invocation with a fresh directory. For the plain condition append --plain after the final argument. The same procedure with the extension enabled and different asset directories compares [mesh revisions](fitted-road-20270102.md#vacuum-truck-vertex-reuse).

```bash
run=$(mktemp -d "$HOME/.cache/harbortown-truck.XXXXXX")
mkdir -p "$run/data" "$run/config" "$run/cache"
export XDG_DATA_HOME="$run/data" XDG_CONFIG_HOME="$run/config" XDG_CACHE_HOME="$run/cache"
export HARBORTOWN_VEHICLE_BODIES="$VEHICLE_DIR"
python3 tools/benchmark_memory_guard.py --min-available-mib 4608 -- \
  taskset -c 8-15,24-31 "$GODOT" --display-driver wayland --audio-driver Dummy \
  --rendering-method gl_compatibility --resolution 960x760 --windowed --disable-vsync \
  --fixed-fps 60 --script res://tools/fitted_truck_replay.gd -- --police-occluder
```

The replay warms up for 60 frames. Each LEG line gives the zero-based leg, median elapsed time, nearest-rank p95, median GPU time in milliseconds, total draw calls and primitives across 57 frames and end position. CAPTURES gives the location of seven PNG files.

## Remaining

Test Windows and exported builds separately. The source of the intermittent Wayland shutdown stall remains unknown. These textures are still uncompressed in video memory.

## Reusing fitted shell detail

A separate instrumented Linux run on Godot NG `26443087b` measured five fresh glTF imports apiece for tridem, red, steel, trail, patrol and helicopter before the change. Median shell simplification took 97.875 ms, mipmap generation across the textures took 45.400 ms and assigning anisotropic filtering took 0.035 ms. The timers surrounded each processing step inside the extension. Image decoding and texture upload were outside the mipmap timer.

The parking worker and the driving loader used to simplify the same body independently. [Shell levels](../../scripts/shell_levels.gd) now retain up to 24 MiB of index data per process, plus dictionary overhead. A SHA-256 digest covers each surface's primitive type, format and full input arrays in order. Changed geometry gets a new entry. Only the index arrays and distance thresholds are reused. The new import supplies the material, surface name and full-resolution textures. Blend shapes bypass reuse. The mutex only protects lookup, insertion and eviction. Simultaneous misses can both compute the same levels without waiting for one another's simplification.

### Parked to driving replay

Compare `0ab1fe0c` with the revised loader using [the same replay](../../tools/fitted_shell_replay.gd) for both. Use the command under [Repeat the drive](#repeat-the-drive) with the script path changed to `res://tools/fitted_shell_replay.gd` and set HARBORTOWN_VEHICLE_BODIES to `res://vehicle_bodies` with all six bodies present. Each LOAD line records the key, parking decode and driving import in microseconds. The replay calls both synchronously to isolate the work, then renders the driving shell at three fixed offsets. The gallery test separately exercises background loading and assembled vehicles.

Pinned Linux Radeon Compatibility at 960 × 760, four pairs of fresh processes, baseline first in pairs 1 and 4. Each loaded the vacuum truck, red grand tourer, stainless coupe, orange crossover, sleeper and orange fastback in that order. All 72 PNG pairs matched pixel for pixel in OpenCV. The workstation was busy.

| Phase | Baseline median | Revised median | Baseline total | Revised total |
| --- | ---: | ---: | ---: | ---: |
| First parking decode | 337.7 ms | 366.5 ms | 9.142 s | 9.618 s |
| Driving import after parking | 347.3 ms | 254.2 ms | 9.499 s | 6.675 s |

Driving imports improved in 23 of 24 comparisons. First loads pay for hashing and storing levels. Across both phases the six-body totals went from 4.973 to 3.864 s, 4.559 to 4.900 s, 4.859 to 4.006 s and 4.249 to 3.523 s. The second pair regressed. Aggregate elapsed time fell 12.6% for this sequence. A driver choosing a previously unseen vehicle can still stall. These timings exclude the rest of the menu callback and establish no steady frame rate or Windows improvement.

[Surface checks](../../tests/shell_levels.gd) compared all 56 bodies against direct simplification on both Linux engines (`26443087b` and `84f437b4b`). Input arrays, surface names, formats, primitive types, distances and indices matched. The test supplied independent materials and recorded at most 24,949,956 bytes of indices. Both builds passed `fitted_body_detail` and `vehicle_gallery_drive -- --local-bodies '--vehicle=Vacuum truck' '--vehicle=Long-nose truck'`, preparing 26 parked bodies and checking shutdown during decoding. A final run of the replay script in tools saved all 18 views under the isolated user directory and matched the first baseline exactly.

## Embedded texture decoding

On Linux Radeon Compatibility with pinned Godot NG `26443087b`, a separate probe extracted the encoded maps from the same six bodies used by the parked-to-driving replay. It ran three rounds per resolution. Each row gives the median of 18 per-body sums in milliseconds. Texture creation included a rendering server sync after the last texture, with a sync before starting the timer. This is a CPU wall-clock measurement, including any renderer wait. The probe logged all 36 samples before stalling on Wayland shutdown.

| Resolution | PNG or JPEG decode | Halving | Mipmaps | Texture creation and sync |
| --- | ---: | ---: | ---: | ---: |
| Parking | 111.12 | 14.41 | 7.10 | 10.25 |
| Driving | 104.06 | — | 25.39 | 30.48 |

The first experiment used two shared worker pool tasks alongside the importing thread. Four pairs of fresh processes against `2df43915` produced 72 identical image pairs but the combined loading time rose from 14.614 to 15.184 seconds. In an instrumented follow-up, the importer waited another 61.5 ms for the other maps of the stainless coupe after decoding its first driving map in 26.8 ms. This probe also needed manual termination after completing its captures. The shared worker pool approach was discarded.

### Dedicated image decoders

[The fitted image loader](../../scripts/fitted_images.gd) starts up to two temporary threads per import on systems reporting at least four logical CPUs. The importing thread handles the first image while the helpers decode the second and third embedded maps. The importer joins both before returning. Workers only use encoded bytes and independent images. Each later callback checks the exact encoded bytes and MIME type before accepting a result. Other maps, failed thread starts, mismatches and smaller CPU configurations use serial decoding. No additional cache survives the import. Thread stacks, encoded slices and overlapping image buffers can increase peak memory during loading.

The [six-body replay](../../tools/fitted_shell_replay.gd) compared the dedicated threads with `2df43915` in eight fresh processes under the same settings as the previous replay. The revised loader ran first in pairs 1 and 4. All 72 rendered image pairs matched pixel for pixel. Wayland shutdown stalled on the first baseline and third revised run. Both processes were stopped after all six timings and 18 images were saved. All four pairs are included.

| Phase | Serial median | Dedicated median | Serial total | Dedicated total |
| --- | ---: | ---: | ---: | ---: |
| Parking decode | 331.6 ms | 275.5 ms | 9.012 s | 7.980 s |
| Driving import after parking | 262.4 ms | 181.8 ms | 7.221 s | 5.965 s |

Combined times fell from 4.034 to 3.126 s, 3.601 to 3.444 s, 3.777 to 2.886 s and 4.821 to 4.490 s. Aggregate time fell 14.1%. Driving imports improved in 22 of 24 comparisons. The classic fastback's median driving import rose from 104 to 119 ms and the red grand tourer's median parking decode rose from 424 to 448 ms. The host was busy. Do not extrapolate these timings to idle hardware, steady gameplay FPS or Windows.

[The map test](../../tests/fitted_images.gd) compared the imported textures against independent serial decoding on Linux builds `26443087b` and `84f437b4b`. Both matched all 170 embedded maps across 56 files at both resolutions, including mip levels, and rejected a stale prefetched map. Both passed `fitted_body_detail` and the local gallery drive with Classic fastback, Long-nose truck and Vacuum truck selected. The gallery prepared 26 parked vehicles and drove four variants through the picture menu.
