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


## Follow-up: isolate night illumination from geometry

A frozen night-townhouses scene with 456 Light3D nodes compared off / on / on with only lights ignoring occlusion / on restored / off restored. Bypassing light occlusion changed 36,880 pixels relative to ordinary occlusion and left only 115 pixels different from occlusion off, in the same small car/window rectangle as the daylight residual. Ordinary on restored exactly, and final off restored exactly. Draw calls stayed 14,893 for all three on phases, against 19,533 off. This isolates most of the night discrepancy to light visibility; it does not yet identify a particular faulty bound or justify a production workaround.

A second nine-group isolation run completed successfully. Only group 3 (light indices 152 through 201) changed the ordinary on image: 34,625 pixels. All eight other groups matched that reference exactly. The group contains mixed spot and omni lights, including building, boat and vehicle lights; a smaller isolation is still needed. Group effects need not be additive. The cache fixture's final “cases: 0” line is inherited scaffolding, not a fidelity pass; the actual evidence is its nine saved images and pixel comparison.

The local spot shader uses radial light distance, consistent with the spot AABB's sin(angle) lateral extent; the proposed axial-range mismatch was not supported. Light3D also disables inherited scale. Neither hypothesis is treated as the cause.

Evidence: local `occlusion-light-isolation-20261212/`, `occlusion-light-isolation.gd`, `occlusion-light-groups.gd`, and `occlusion-light-groups-20261212/{lights.json,comparison.json,group-*.png}`. No game default, installed engine or package was changed.


The subsequent ten five-light subgroups (152–201) each matched the ordinary-on reference exactly. All ten PNGs were written, but the process then exceeded its 180-second limit during shutdown (exit 124), so this is not recorded as a clean scenario pass. These negative image results mean that the first group result cannot yet be attributed to an individual lamp. The next comparison must include the complete 50-light group and complementary halves within the same process, checking for combined light-selection effects and repeatability. Evidence: local `occlusion-light-subgroups-20261212/comparison.json` and ten PNGs.


A clean complementary-half run reproduced the complete-group image exactly: 152–201 and 152–176 each changed 34,625 pixels; 177–201 changed zero; the ordinary baseline and a repeated complete group were stable. The light path ordering was identical across runs and all inventory entries 152–201 matched exactly. Evidence: `occlusion-light-combined-20261212/comparison.json`.

The next repeat successfully exited, but graphical inspection found a focus-loss pause overlay in phases 3–6 (571,887 changed pixels). Those phases are invalid for lighting diagnosis and must be excluded. Valid earlier phases again showed 34,625 pixels for 152–176 and zero for 172–176. The fixture must prevent focus-loss pause and assert unobscured gameplay before further subdivision; a process exit of zero alone did not establish capture validity. No production change follows from this partial run.


The corrected frozen-tree fixture completed with exit 0 and asserted that the game pause overlay stayed closed at every capture. Both endpoint images were visually inspected. The 25-light union 152–176 again changed 34,625 pixels, while each of its five disjoint five-light subsets changed zero against the same-process ordinary-on reference. Thus the non-additive result survives focus-loss protection and cannot be dismissed as the earlier pause interruption. It now warrants examination of combined light selection/render indexing, rather than assuming an individually undersized lamp bound. This is a hypothesis, not a confirmed engine cause. Evidence: `occlusion-light-five-frozen-20261212/comparison.json`, seven PNGs, and `occlusion-light-five-frozen.gd`. No timing claim is made under current host memory pressure.


The cumulative frozen run completed cleanly: no bypass, 152–156, 152–161 and 152–166 all matched; adding 167–171 changed 34,625 pixels. Extending through 176 kept exactly the same difference, and the final no-bypass frame restored exactly. This narrows the combination boundary to 167–171 in the presence of the preceding lights; those five alone previously matched. The next check should compare the tower-lobby lights as a named group and capture actual energy/range/bounds, rather than treating a threshold in numeric index as a root cause. Evidence: `occlusion-light-cumulative-20261212/comparison.json` and seven unobscured captures.


The named tower-group run completed cleanly: all eight tower lights alone, its five spots alone and three omnis alone matched the baseline. Prefix 152–167 and 152–168 matched; 152–169 changed 34,625 pixels. Inventory confirms the spots have range 4.8 m and the omnis 5.2 m, far from the affected parking area. Native source exposes a distinct global OpenGL limit: `rendering/limits/opengl/max_renderable_lights` defaults to 32 per light type, whereas this game's `max_lights_per_object=32` does not raise it. `_setup_lights` stops collecting each light type at that global limit before sorting the collected lights. That provides a concrete alternative explanation for combined-group effects, requiring a fresh-process capacity comparison. Evidence: `occlusion-light-tower-20261212/{comparison.json,lights.json}` and pinned native `servers/rendering/rendering_server.cpp` / `drivers/gles3/rasterizer_scene_gles3.cpp`.


The first capacity-256 experiment confirmed the overridden setting at startup, then terminated with exit 137 before any PNG was saved. No image/fidelity conclusion can be drawn. The owned temporary `override.cfg` was confirmed removed afterward. Current memory pressure prevents treating this failed run as evidence against or for the capacity hypothesis; the next attempt should use a smaller isolated scene or a lower capacity with checked buffer/memory use. The regular project and installed engine remain unchanged.


## Global light capacity: successful 64-light comparison

A fresh-process override of `max_renderable_lights=64` completed all five frozen night-townhouses captures. Ordinary occlusion on now differs from off by only 115 pixels in the original daylight car/window rectangle (820,318)–(847,331); bypassing light occlusion produces exactly the same 115-pixel difference. On restored exactly, as did off. Thus the large 36,993-pixel night difference is eliminated in this view without bypassing lights. The whole-image fixture correctly exits 1 because the remaining 115 pixels are still different; it is not a full fidelity pass.

Draw calls were 20,421 off and 15,780 on, versus 19,533 / 14,893 under the old global cap. Extra light passes increase work; no FPS benefit or general default recommendation is established. The owned worktree `override.cfg` was removed and its absence checked. Evidence: `occlusion-light-capacity64-20261212/{results.json,comparison.json,night-townhouses-*.png}`. Broader day/night views, timing and Windows RTX remain necessary before adopting a setting.

A small independent stock-RC2 graphical probe confirms the global capacity itself: 40 separate omni-lit tiles yield exactly 32 illuminated tiles at the default 32 and 40 at capacity 64. The first draft used a nonexistent Environment enum and failed to parse; removing that unnecessary setting fixed the fixture. The isolated project is local at `light-capacity-minimal-project/` and does not load game assets. This supports the source-level cap finding, while the actual-city comparison above establishes the parking-view effect.


### Wider 64-light capture: partial, stopped by host OOM

The 16-view frozen suite at capacity 64 was terminated with exit 137 after seven complete day cases (21 PNGs), before the cab/night cases and final results JSON. Kernel diagnostics identify the exact owned engine PID as an OOM victim at approximately 4.42 GB anonymous RSS; the host also had substantial unrelated shared-memory use. This confirms resource exhaustion, not a clean scenario result, and does not by itself attribute memory growth specifically to the light setting. The temporary override was removed and checked absent.

All seven complete off→on→off comparisons restored exactly. Forecourt, close pump, waterfront and tram saloon matched exactly on/off. Drive and square differed by one pixel each; townhouses retained the same 115-pixel rectangle. These reproduce the earlier day residuals. Evidence is `occlusion-city-capacity64-20261212/partial-comparison.json` and 21 images; no full-suite pass, night coverage or timing claim is made. Additional work must bound capture memory and complete the remaining views before adopting capacity 64. No game setting or package changed.


### Bounded night follow-up and reusable cap probe

A separate two-view night process at capacity 64 completed without resource exhaustion. The tram saloon matches exactly with occlusion off/on/off; the cab retains only the original three-pixel difference at (554,287)–(558,288), with exact off restoration. The strict fixture exits 1 for that known residual. Evidence: `occlusion-tram-night64-20261212/{results.json,comparison.json,night-*.png}`. This completes these two night cases, not the remaining city night views or performance measurements.

The 40-tile light-limit reproduction is now versioned as `tools/opengl_light_capacity_probe.gd`, launched by `tools/run_light_capacity_probe.py`. The runner creates an asset-free temporary project and uses the existing fresh-profile scenario wrapper, without editing the game's project settings. Both capacities passed on stock RC2 / actual Radeon OpenGL: 32/40 at capacity 32 and 40/40 at capacity 64. These are diagnostic assertions about the engine limit, not a game-quality or FPS test.
