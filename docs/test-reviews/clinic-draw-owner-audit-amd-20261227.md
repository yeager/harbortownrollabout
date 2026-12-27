# Clinic draw-owner audit, AMD, 27 December 2026

This is a read-only measurement of game main `c81be1e7` using pinned Godot NG `26443087b`, OpenGL Compatibility at 1280 × 800 and a fresh absolute XDG profile. It follows the [core clinic quality review](../model-reviews/clinic-whole-building-20261227.md). No game or engine source, GLB or material was changed.

## Current-city root attribution

The diagnostic loaded the actual city, finished startup, paused simulation and fixed day/night light. At each front camera it waited 12 completed render frames before recording counters with the target visible, hidden and restored. Every accepted row restored **exactly** to its original draw and primitive counters. The values below are **net hide/restore deltas**, including shadow passes and any scenery revealed by hiding the clinic. They are not a GPU timer or guaranteed pure per-object command count.

| Target and view | Day net draws / primitives | Night net draws / primitives |
| --- | ---: | ---: |
| Core clinic, front near | 655 / 59,084 | 337 / 31,174 |
| Core clinic, front far | 645 / 49,116 | 328 / 24,818 |
| Imported GLB child of core, front near | 576 / 57,368 | 297 / 30,310 |
| Imported GLB child of core, front far | 566 / 47,400 | 288 / 23,954 |
| Western repeat at (−490, 17), front near | 575 / 55,876 | 309 / 31,262 |
| Western repeat at (−490, 17), front far | 575 / 46,132 | 288 / 23,072 |

The core has 325 MeshInstance3D descendants; the repeat has 288. Subtracting separately measured core and imported-child net deltas suggests roughly **79 extra daytime near-view draws** from core-only entrance treatment and labeling, but that is an attribution estimate rather than a timed benefit. An earlier unpaused repeat probe failed exact counter restoration in three views as the world changed; its numbers were excluded. All rows above use the paused, stable A–hide–A gate. The source probe and logs remain in the private local cache at `/home/yeager/.cache/ht-clinic-draw-20261227/`.

## Why an atlas alone is not a draw fix

The delivered `environment/vardcentral.glb` contains 288 mesh primitives, 56,376 indexed triangles and 13 materials. All primitives have UV0 and normals, but none uses an image, normal map or metallic-roughness map. The largest material groups are 108 dark frame primitives, 49 galvanized steel, 45 **opaque** blue-glass primitives and 33 white trim; four clear entry-glass primitives use blending. A UV/PBR atlas could change normal and roughness response while keeping the separate meshes; **it would not remove their draw submissions**. Any actual draw consolidation would have to join fixed geometry and preserve separate transparency, runtime-named entrance parts, local light/shadow attribution, localization and the distinct core-only treatment.

That joining route has already faced relevant negative gates. The [clinic imported-draw audit](clinic-imported-draw-audit-20261221.md) recorded a frame/glass runtime grouping that saved 96 Bakery-route draws but changed 1,446 clinic-window pixels, increased submitted primitives and was slower in both warm paired frame comparisons. Its opaque-only and 2 m spatial-cell variants also changed window pixels. Rebuilding the unmerged clinic from its Blender builder changed 32,178 pixels against the committed GLB, so re-export currently lacks a visually identical baseline. The [fully warm facade-trim repeat](facade-trim-batch-warm-repeat-amd-20261220.md) removed 40 draws yet was slower in both paired comparisons. Those candidates remain rejected; this audit did not repeat them.

An immutable-geometry UV bake could be investigated for **visual quality** with model-only and current-city day/night architectural checks, without a draw or FPS claim. A new performance candidate needs a reproducible geometry/normal baseline, no-op image stability, matched gameplay and graphics, and guarded fully warm A/B/B/A timing before promotion. Linux draw counters do not establish Windows performance.

**Result:** the clinic is a persistent draw owner in these views, but this audit establishes no safe FPS improvement, PBR upgrade or product change.

## Recessed clinic occlusion experiment

At ac5bf141 the experiment used `-- --clinic-occluders` and was disabled by default. The follow-up below supersedes that option. Run `godot-4.8 --headless --script res://tests/building_occlusion.gd` with and without `-- --no-clinic-occluders` in fresh profiles.

The imported wall is concave. A full box would cross the recessed entrance. The candidate stops at local Z 3.29, 18 cm behind the vestibule back at 3.47. The headless check requires each shell to be visible and opaque. It checks every triangle against a box inflated by 5 cm and verifies a single ray exit. All seven passed. The shared camera guard bypasses viewport occlusion near or inside a blocker.

Linux Godot NG 26443087b, Compatibility, Mesa llvmpipe, Xvfb 960 × 600, far plane 130 m. With simulation held, four fixed views matched byte for byte. Draws fell from 3,799 to 3,076 at the central clinic, 7,313 to 4,843 at the western repeat, 2,613 to 1,202 at the entrance and 6,612 to 6,053 along the street.

A moving camera followed X = −507 + 1.3 × frame, Y = 5.98, Z = 2, looking along (10, −5, 0). The first 34-frame blocks showed small discrepancies. The pinned engine cycles nine jitter offsets in modules/raycast/raycast_occlusion_cull.cpp. Repeated ABBA with 12 settling frames and 24 captured frames per block to align the cycle. Both controls and both enabled passes reproduced their own PNGs exactly.

| Lighting | Control draws | Enabled draws | Frames with differences | Total changed pixels |
| --- | ---: | ---: | ---: | ---: |
| Day | 142016 | 124232 | 15/24 | 21 |
| Night | 115065 | 97281 | 11/24 | 17 |

Isolating the western repeats at X −490 and −448 changed six and fourteen daytime frames respectively. This rules out a simple jitter-phase mismatch. Investigate the distant feature around pixel (540, 60) in the first frame before considering default use. No gameplay FPS or hardware claim.

Graphics settings passed with the option enabled. The separate ambulance shadow isolation tool reported an image mismatch at phase 0.18, offset (3, 2, 7), with the clinic experiment disabled. The same failure occurred when the experiment was registered and the camera guard was explicitly disabled for isolation. Both runs reported 1,029 versus 1,002 draws. No ambulance shadow settings or test tolerances changed.

## West avenue glazing and clinic coverage

The moving-route discrepancy traced to the patrol car at approximately (−414, 0, 11). Hiding the car removed the difference. Exempting its meshes from occlusion did not. The glass surfaces in Roof and cabin shared one instance depth and render priority, so changing the visible draw list could change their alpha order. A fixed priority trial removed the discrepancy. The production import instead gives rear glass a separate bounding box so depth ordering can follow the camera from either side.

Compared the previously imported car to the new scene in Godot NG 26443087b. All three surface arrays and formats matched for both visible and shadow geometry. Index counts remain 1410, 96 and 144. The GLB is unchanged. The importer keeps the existing surface finishes. Reviewed front and rear views. The patrol display distance test restored 931 parts and preserved collision bounds.

Repeated the earlier 36-frame blocks using the actual new import. All 24 daytime and 24 nighttime PNGs matched byte for byte between both control passes and both enabled passes. Checked automatic viewport bypass inside each clinic. With building occlusion active, all seven clinic boxes now participate by default. Use `-- --no-clinic-occluders` for the old coverage. The geometry test verifies 37 cores by default and 30 with this switch.

### Separate timing run

Same 960 × 600 Linux software renderer and camera path, 130 m range. No screenshot readbacks. Held simulation, 18 initial warmup frames per lighting condition, followed by ABBA BAAB, 12 settling frames and 24 measured frames per block. A and B both used the fixed glazing. Each value below is mean milliseconds per frame in one block.

| Light | Clinics | Block means (ms) | Median (ms) | Draws per 24 frames |
| --- | --- | --- | ---: | ---: |
| Day | Off | 94.63, 75.37, 76.14, 79.51 | 77.82 | 142171 |
| Day | On | 69.99, 71.52, 81.55, 71.75 | 71.63 | 124387 |
| Night | Off | 96.89, 72.71, 73.49, 73.34 | 73.41 | 115065 |
| Night | On | 65.49, 64.65, 65.36, 66.57 | 65.42 | 97281 |

The first controls were slower than later repeats. Excluding them preserves the direction of both median changes. Daytime blocks overlap. The camera guard was refreshed before timing each draw. These measurements cover the camera sweep on llvmpipe only. Live driving, physical GPU and Windows performance remain unverified.

## West clinic live drive

Run the following on the pinned engine in four fresh XDG profiles, using Xvfb and llvmpipe with ten workers. Copy the same warm Mesa cache into each profile. Append `--no-clinic-occluders` on runs one and four only.

```sh
godot-4.8 --rendering-method gl_compatibility --windowed --resolution 640x400 \
  --script res://tools/station_frame_times.gd -- --west-clinic --view-130 \
  --no-adaptive-graphics --daylight --no-radio --drive --frames=150 \
  --csv="$XDG_DATA_HOME/run.csv" --min-drive-progress=20
```

The benchmark resizes to 960 × 600. It advances the ambulance and traffic in fixed 1/60 s steps with the chase camera active. Each timed drive covers 20.37 m eastward after warmup. Times below are wall milliseconds, with nearest-rank p95.

| Clinic coverage | Mean | Median | p95 | Max | Total draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Off | 152.43 | 149.45 | 181.91 | 336.73 | 1086399 |
| On | 113.44 | 105.77 | 250.08 | 453.51 | 847076 |
| On | 109.21 | 101.59 | 233.96 | 402.59 | 847071 |
| Off | 110.98 | 109.13 | 120.67 | 265.15 | 1086321 |

All 150 recorded positions matched across runs and every traffic trajectory checksum was 2178687816. Coverage saved 22% of draws. The second control nearly matched the enabled mean times and both enabled p95 values exceeded both controls. Control game update medians also drifted from 7.67 to 5.57 ms. This leaves the live FPS benefit uncertain. Investigate long frames before expanding coverage. Hardware GPU and Windows performance remain untested.

## First visits and Mesa cache reuse

With clinic coverage enabled, frames 10, 19, 20, 33, 37, 76, 85 and 91 exceeded 230 ms in both original drives. A third drive with `--render-times --engine-times --draw-scheduler` reproduced those exact eight spikes. Each had 5.2–6.4 ms of gameplay updates, under 0.6 ms runnable wait and at least 226 ms of render thread CPU time. Frame 33 took 413 ms including 404 ms between render callbacks. Traffic and scheduler delays do not explain this pattern.

To separate first visits from repeat visits, start with the same menu-warmed cache used above. Save the two final off/on XDG cache directories from the original four drives as A2 and B2. With the game stopped, populate a scratch directory once and give each further run an independent copy.

```sh
mkdir -p "$seed"
cp -a "$A2/mesa_shader_cache" "$seed/"
cp -a "$B2/mesa_shader_cache" "$seed/"
# Inside each fresh test profile, before starting the same command
mkdir -p "$XDG_CACHE_HOME"
cp -r "$seed/mesa_shader_cache" "$XDG_CACHE_HOME/"
```

Leave Godot user data and configuration fresh each time. The copies contain only local Mesa cache data. Run in reverse order to the original comparison.

| Clinic coverage | Mean | Median | p95 | Max | Total draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| On | 100.14 | 101.87 | 116.77 | 159.10 | 847058 |
| Off | 159.94 | 160.84 | 185.19 | 212.66 | 1086547 |
| Off | 179.34 | 179.67 | 205.73 | 227.82 | 1086565 |
| On | 146.64 | 152.14 | 184.00 | 193.44 | 847475 |

Every replay matched the original positions and traffic checksum. In each of the three original enabled runs, 56 Mesa cache files had modification times after route start. In both enabled replays that count fell to zero and the eight previously slow frames took 88–193 ms. This implicates first-use Mesa shader work. It does not identify a specific shader. Both controls still touched four cache files including the index.

The repeat visits retained the 22% draw reduction. Median game update times varied from 5.76 to 9.06 ms across these runs. Avoid projecting a stable FPS gain from these timings. First visits still stall on llvmpipe. Keep first visits and repeat visits separate in future comparisons and check hardware before adding startup work.
