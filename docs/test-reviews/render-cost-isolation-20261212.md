# Render cost isolation — 2026-12-12

Diagnostic investigation against source commit `78d7a0376`, not a production graphics change. Windows RTX 4060 performance remains unresolved.

## Method and limits

Godot 4.8 RC 2 / Compatibility / Radeon Renoir, actual borderless 960 × 600, daylight/dry, 3D scale 1, mesh LOD threshold 1. V-Sync and frame cap disabled. Fresh isolated user data in each invocation. Two held camera views at the actual fuel station: forecourt overview and dispenser close-up. The main callback is stopped after scene setup; time scale is zero during sampling. This measures rendering in held scenes, not normal driving, loading stalls or gameplay frame pacing.

Each mode uses a separate process with four same-process blocks per view: A/B/B/A for the overview, B/A/A/B for the close-up; 60 settling frames per block followed by 80 samples. A is original appearance; B is the named diagnostic. Compare A/B only within each run. Different runs have different baseline timing and must not be used to calculate additive component costs. Render CPU/GPU timers overlap and must not be summed.

- **Flat:** replace mesh overrides with one opaque unshaded gray material and remove overlays, restoring original overrides afterward. 87,565 mesh nodes were recorded. This intentionally destroys the appearance, transparency and shader behavior; it is a broad cost bound, not an acceptable replacement or a controlled test of one material feature. Geometry primitive totals match; draw calls change slightly because pass/material behavior changes.
- **Detail:** disable only `detail_enabled` on the 2,518 unique active BaseMaterial3D resources that had it enabled. Base colors, ordinary shading, main textures and geometry remain. Original detail flags are restored. Mesh resources and gameplay source are not modified.
- **Shadows:** disable shadow generation on scene Light3D nodes, retaining their lighting, then restore each original shadow flag. This is a separate quality tradeoff, not shadow-preserving optimization.

Godot's [GPU optimization documentation](https://docs.godotengine.org/en/latest/tutorials/performance/gpu_optimization.html) distinguishes submission, material-state, pixel and shadow costs. The latest documentation may describe unreleased behavior; the experiments above use the actual local 4.8 RC 2 renderer.

## Results

| Diagnostic | View | Original → diagnostic median ms | Original → diagnostic calls |
| --- | --- | ---: | ---: |
| flat | Forecourt | 30.702 → 24.802 | 15828 → 15848 |
| flat | Close pump | 53.678 → 39.375 | 24377 → 24443 |
| detail | Forecourt | 38.178 → 39.445 | 15828 → 15828 |
| detail | Close pump | 49.890 → 45.956 | 24377 → 24377 |
| shadows | Forecourt | 39.593 → 33.963 | 15828 → 12618 |
| shadows | Close pump | 57.165 → 50.019 | 24377 → 19484 |

All three invocations exited successfully: 640/640 focused samples each, 1,920 total. Flat and detail primitive counts match their originals (1,313,782 in the overview and 2,453,048 in the close-up). Removing shadows reduces them to 1,008,252 and 1,922,338. Baseline variation between invocations is substantial; the gray-material reductions must not be added to shadow/detail reductions.

The shadow overview blocks were 38.942 / 34.166 / 33.849 / 39.761 ms (A/B/B/A); the close-up blocks were 50.294 / 57.038 / 57.393 / 49.329 ms (B/A/A/B). Both comparisons support a local shadow cost, but disabling all shadows still leaves expensive rendering. Detail-only overview blocks were 40.087 / 41.111 / 38.343 / 33.603 ms, showing drift and no consistent benefit; close-up blocks were 46.008 / 50.522 / 49.650 / 45.916 ms. Blanket removal of finish details is not justified.

Captured overview images for flat, original/detail-disabled and shadow-disabled modes were inspected, plus the detail-disabled close-up. The gray test visibly destroys the scene; the detail test removes surface finish while retaining the scene's colored shaded appearance; the shadow test visibly changes roof and canopy shading. These are diagnostic views, not visual-equivalence tests or approved replacement quality.

No gameplay source, graphics defaults or release artifacts changed. The next supported direction is reducing actual scene submission/geometry work while preserving material ownership, culling and interactions, alongside more selective shadow work. An inventory should identify high-cost roots/material groups before another narrow batching experiment. Windows/NVIDIA, normal driving and long stalls still need direct investigation; none of these held-scene comparisons proves an RTX fix or a portable speedup.

## Evidence

Cache-local `render-cost-isolation.gd` and `render-cost-isolation-manifest-20261212.json`; each `render-cost-{flat,detail,shadows}-20261212/` holds `paired.csv`, `summary.json` and eight `snapshot-*-block-*.png` files. Corresponding `render-cost-{flat,detail,shadows}.log` files contain device, node counts, focus and final quit state. These raw diagnostic materials stay outside public packages.

Reproduce using the isolated scenario launcher with graphics and `-- --output-dir=/absolute/cache/path`, plus `--diagnostic-detail` or `--diagnostic-shadows`; absence of either selects the destructive flat-material diagnostic. No optional pump or vehicle batching flag is passed. The flat run parsed the initial harness before the detail branch was added; its executed flat and sampling paths are unchanged in the retained harness.
