# Verified perspective far-plane correction — 2026-12-12

The local Godot 4.8 RC 2 test build corrects the standalone far-plane disappearance and the missing villa roof in the original city view. It does **not** establish overall occlusion fidelity, acceptable frame rate, Windows/NVIDIA behavior or readiness to change graphics defaults. The wider city comparison still has lighting/detail differences, especially at night.

## Build and reproduction

- Exact source commit: `5ba7e0ac415f3c73859c42241a0c4c174f7d29a1`; immutable source archive SHA256 `d0599c0ff10ba9da1458c55b4ec00bc081d8882b47d12a75575bbfb5aea02031`.
- SCons 4.11.1, Linux x86_64 `template_debug`, path overrides enabled, no debug symbols or LTO. The initial two-job compilation was gracefully interrupted to resume at four lower-priority jobs after memory availability improved. Both logs are retained. The final build completed successfully.
- Actual binary: `4.8.rc2.occlusion_test`, 85,544,784 bytes, SHA256 `33b97abefdb362e08eabe02052744e96a5845be4d316a049f9d7f29e17b6d8b5`. This is a separate runtime test binary. The installed editor and release templates have not been replaced.
- [Patch and build instructions](../engine-patches/README.md). The common ray generator now converts the perspective far limit using the same forward dot product used for its near limit. Orthographic rays keep their former limit. See the [original regression investigation](building-occlusion-20261212.md) and its pinned upstream source links.
- The committed `tools/occlusion_far_plane_probe.gd --expect-fixed` passed on actual Compatibility / Radeon Renoir. Perspective off/on/off red counts became **2,016 / 2,016 / 2,016** instead of **2,016 / 0 / 2,016**. Green control counts stayed **5,776**; orthographic red counts stayed **1,332**.
- The standalone probe also passed with the actual Vulkan Forward+ and Forward Mobile backends on the same Radeon; banners were inspected to exclude fallback. Full-game image comparisons below use Compatibility.
- A further cache-only matrix passed 20 cases: perspective and orthographic left/right/top/bottom/corner positions, short and long far planes, near-object and central controls. Exact off/on/off red pixel counts match in every case.

## Real city images

The actual revised game produced eight held viewpoints in daylight and at night, with parking-distance suppression disabled. Each case records occlusion off/on/off with identical camera, frozen time, native LOD 1, scale 1, AA off and sun shadow range 45 m at 960×600.

All 16 final off states exactly restored their initial off image. Nine on/off pairs were pixel-identical: forecourt, close pump, waterfront and saloon in both lighting modes, plus the night square. The former 490-pixel missing roof/chimney region in the forecourt is now an exact match in both daylight and night.

Seven pairs still differ: day drive one pixel (max channel delta 36), day townhouses 115 (29), day square one (5), day cab three (12), night drive 66 (26), night townhouses 36,993 (192), night cab three (12). The affected townhouse/car/fence images were inspected. The largest night difference visibly changes illumination around the parking area. Its cause is not established by this work. The strict image fixture therefore exits 1; it is not reported as an all-green visual suite. This rules out default activation based on the far-plane fix alone.

## Functional scenarios

The custom runtime passed `building_occlusion`, `graphics_quality`, `suburban_villas`, `street_tram` and `tram_passenger`. The weather-shelter behavior also passed its assertions, but the initial immediate exit reported two leaked objects and one resource; a verbose repeat exited cleanly. The weather fixture now uses the game's existing `_finish_quit(false)` path on success and the equivalent exit-code-preserving path on failures. It stops audio and allows queued cleanup. Final fresh-profile stock-editor and custom-runtime runs both passed without the exit errors. No weather or boarding assertion was removed.

## Normal driving measurements

Four independent fresh-profile 30-second captures used the same custom binary in off/on/on/off order. Normal callbacks, traffic, audio and HUD remained active. Every run actually moved about 20 m, reversed until a traffic car constrained backing, and finished with recovery inactive. All 1,546 gameplay intervals retained focus. Entry intervals were excluded. CSV dimensions, scale, complete columns and recorded occlusion state were checked.

| Block | Occlusion | Focused intervals | Median ms | p95 ms | Median calls | Median rendering CPU ms |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 0 | off | 347 | 84.26 | 105.77 | 24,738 | 54.76 |
| 1 | on | 454 | 63.63 | 82.96 | 15,516 | 35.49 |
| 2 | on | 433 | 67.24 | 90.57 | 15,411 | 37.76 |
| 3 | off | 312 | 83.88 | 110.89 | 24,382 | 54.66 |

The two off medians were 84.26 / 83.88 ms and the two on medians 63.63 / 67.24 ms. Rendering setup stayed around 13.2–13.7 ms and ordinary update around 8.1–8.5 ms; the large reduction is in the rendering work. CPU/GPU timings are overlapping measurements, not additive frame budgets. These values measure enabling occlusion on the corrected binary; patch-only speedup was not measured. These are local short-route results with host variability, different wall-time traffic trajectories and an ordinary debug runtime. They do not prove 60 FPS, a city-wide benefit or Windows RTX performance. Residual night image changes still prevent default activation.

## Evidence and limits

Local evidence is under `~/.cache/harbortown-tests/`: `godot-occlusion-native-20261212/{manifest.json,build.log,build-four-jobs.log}`, `occlusion-far-plane-fixed-20261212.log`, `occlusion-far-plane-matrix-fixed-20261212.log`, `occlusion-city-fidelity-fixed-20261212/{results.json,pixel-summary.json,*png}`, `occlusion-native-scenarios-20261212.json`, its per-scenario logs and `occlusion-weather-clean-exit-{stock,native}-20261212.log`. The initial failed exit and verbose follow-up remain available. Driving records, CSV summaries and final images are in `occlusion-native-driving{,-summary}-20261212.json` and `occlusion-native-drive-*-20261212/`. No raw image, binary, archive or private configuration is published with this review.

The patch is a locally verified correction for one engine regression. It has not been submitted upstream or adopted into packages. Further lighting/visibility analysis and Windows RTX testing remain open.
