# Modern graphics support — 2026-12-13

Requested scope: modern graphics options from the rolling five-year period 2021-12-13 through 2026-12-13, in both godot-ng and Harbortown Rollabout. This is an active implementation inventory, not a declaration of full support. Preserve performance as the first priority and evaluate every feature on supported hardware. Older foundational techniques remain relevant options alongside newer vendor SDKs.

| Area | Current engine evidence | Game / remaining integration |
| --- | --- | --- |
| Temporal reconstruction / native AA | FSR 2.2, MetalFX spatial/temporal; optional experimental NGX SR/DLAA added in a26461d8 | Named FSR1/FSR2 and capability-filtered MetalFX spatial/temporal choices implemented locally; GPU primitive/settings tests pass. One real static city view passes native/FSR1/FSR2 on tagged engine 3; motion/rain/night, Apple hardware, engine-4 pin and RTX validation pending |
| Newer AMD reconstruction | Built-in renderer still FSR2.2 | Integrate applicable current FSR SDK upscaling backends, pin SDK and validate hardware/API; do not relabel FSR2 |
| Intel reconstruction | No verified XeSS backend in current branch | XeSS SR integration, capability reporting and matched runtime distribution |
| Frame generation | No verified NGX/FSR/XeSS/MetalFX frame generation | Separate swapchain/pacing, UI exclusion, motion/disocclusion, VRR and latency tests; measure real and generated FPS separately |
| Low latency | V-Sync / frame caps exist | Inspect Reflex, XeLL and vendor-neutral queue control; input-to-display latency must be measured, not inferred from FPS |
| HDR display output | DisplayServer HDR APIs present | Request/active-status and reference-white/peak-nit choices implemented locally, gated by platform/device/backend support. Save/load and unsupported-output tests pass. Verify actual HDR display, OS switching, UI/subviewport white levels and calibration |
| Variable rate shading | Production palette corrected and capability flags exposed in a97a5639; ordinary/two-view conversion GPU probes pass | Balanced/Performance maps, hardware gating, cached updates, save/load/reset and seven-locale menu checks implemented locally. Engine-4 CI and actual attachment-VRS/Metal scene quality, resize and performance checks pending; default off |
| Reflections / indirect light | Forward+ SSR, SSIL, SSAO; reflection probes, LightmapGI, SDFGI/VoxelGI APIs | SSR/SSIL options implemented locally, default off; settings/seven locales and three daytime city views checked on AMD Vulkan with the local NGX engine. Cost, night/motion and published-engine validation pending. GI requires scene preparation, not just a menu switch |
| Hardware ray tracing / reconstruction | RenderingDevice exposes ray-query/pipeline APIs; no verified scene-level RT lighting | Acceleration structures, material/lighting integration, denoising, synchronization and fallback; ray reconstruction depends on genuine traced inputs |
| AA / filtering / output | MSAA, FXAA, SMAA, TAA, anisotropy, resolution scale | Existing settings; audit sample levels, sharpening, high-refresh caps, presentation modes and persistence |
| Backend selection / distribution | Windows Vulkan/D3D12, Apple Metal/MoltenVK and Compatibility backends exist | Windows D3D12 files now forced into exports, pinned/checked against SDK and notices staged; small real export passes. Explicit backend UI and real device validation pending |
| GPU-driven geometry / streaming | MultiMesh, LOD and occlusion APIs; shadow MDI experiment remains default off | Audit meshlets/mesh shaders, GPU-driven culling and geometry/texture streaming; preserve exact images and prove frame-time/memory gains |
| Shader/pipeline compilation | Native shader/pipeline cache facilities | Investigate game prewarming and compile stalls; do not assume this explains the previously reported blue artifacts |
| Materials / post effects | PBR, volumetric fog, glow, tonemapping and other environment APIs | Audit useful controls, quality levels, localization and cost; avoid effects that compromise children's readability |

## Vendor feature matrix, 2027-01-01

Checked against the game on `a8d25fb1`, the pinned engine `26443087b` and godot-ng main `ad4d54a76d`. Every vendor feature needs Forward+; the default Compatibility renderer has none of them. "Compiled" means it builds and falls back safely. Nothing in this table has run on an RTX, Arc or Radeon RX card yet.

| Vendor | Feature | Status | What it needs |
| --- | --- | --- | --- |
| NVIDIA | DLSS Super Resolution and DLAA | In the pinned engine and the game menu, Vulkan on Linux and Windows. Compiled, fallback tested | First run on RTX hardware |
| NVIDIA | DLSS Frame Generation and Multi Frame Generation | Missing | Streamline integration with swapchain ownership. Streamline lists Vulkan fixes for `sl.dlss_g` and is Windows-oriented; Linux support is unconfirmed |
| NVIDIA | Reflex | Missing | `VK_NV_low_latency2`, which Streamline 2.14.0 uses for Vulkan. Required before frame generation |
| NVIDIA | DLSS Ray Reconstruction | Plumbing on engine main only | A ray-traced compositor. The game is rasterized, so not applicable today |
| AMD | FSR 1 and FSR 2.2 | In the pinned engine and the game menu | Motion, rain and night checks |
| AMD | FSR Upscaling 4.1 and FSR 3.1 through FSR SDK 2.4 | Engine main only, Windows Vulkan, compiled. Game menu entry added, shown when the engine contains it | Engine release with the SDK staged, hardware run. SDK 2.4 supports Vulkan at parity with DirectX 12 |
| AMD | FSR Frame Generation | Missing | FSR SDK 2.4 frame generation on Vulkan, including its swapchain variant |
| AMD | Anti-Lag 2 | Missing | Not yet investigated |
| AMD | FSR Ray Regeneration and Radiance Caching | Not applicable | Ray tracing, and DirectX 12 only |
| Intel | XeSS Super Resolution 3.0.2 | Engine main only, Windows Vulkan, compiled. Game menu entry added, shown when the engine contains it | Engine release with the SDK staged, hardware run. Works on other vendors' GPUs too |
| Intel | XeSS Frame Generation and XeLL | Missing | DirectX 12 on Windows only, so the engine's D3D12 backend rather than Vulkan. No Linux binaries |

The menu entries are inert on the pinned engine, which lacks both viewport modes. `tests/graphics_scaling.gd` passed headless on the pinned engine and on a godot-ng `ad4d54a76d` build without the SDKs, where the modes exist but no device supports them. Godot NG `b1d0a1c9` adds `has_xess_support()` and `has_fidelityfx_support()`, so the game offers a compiled scaler from OpenGL too; once Forward+ Vulkan has queried the device, an unsupported scaler is hidden. Both tiles were exercised with `tests/graphics_scaling.gd -- --game --menu-only` in seven locales and viewed in the Swedish settings screen, using a throwaway engine that reported both backends as compiled. No SDK was linked and no scaler ran.

Driver-level features such as NVIDIA Smooth Motion, AMD Fluid Motion Frames and Radeon Super Resolution need no game support.

Suggested order: run DLSS on the RTX card, expose XeSS and FSR SDK upscaling in the menu once an engine release carries them, then FSR Frame Generation on Vulkan, Reflex, DLSS Frame Generation, and last the Intel DirectX 12 path.

Sources: [AMD FSR SDK 2.4](https://gpuopen.com/amd-fsr-sdk/), [Intel XeSS](https://www.intel.com/content/www/us/en/developer/topic-technology/gamedev/xess.html), [XeSS platform table](https://intel.com/content/www/us/en/developer/topic-technology/gamedev/xess2.html), [Streamline changelog](https://github.com/NVIDIA-RTX/Streamline/blob/main/changelog.txt).

## Current engine base

The latest-base requirement supersedes the earlier RC2 pin. Official Godot 4.8 stable (`6b1d9928daae3867beddb1110a99468b4b09cf34`) is merged into godot-ng as `a1e61e9170d7ad3283da054b7c7618392f2b8b62`, tag `harbortown-4.8-stable-1`, with published fork changes preserved. [Desktop build 49141801171](https://github.com/yeager/godot-ng/actions/runs/49141801171) is running. Stable packages and the game pin await review; installed RC2 build 4 remains interim. Historical checks below remain scoped to their recorded engine revisions.

## Acceptance per feature

Record source/SDK revision, licensing and distributable files; distinguish compiled backend, runtime availability, user request and active mode. Validate save/load/reset and incompatible combinations. Verify real game images during movement, resize, camera cuts, rain/night and emergency lights. Measure CPU/GPU frame time, p95/p99, memory and latency where relevant. Report untested devices honestly. Keep unsupported modes out of selectable controls or explain their inactive state. No issues or PRs against official Godot.

## Sources inspected

- [Godot resolution scaling](https://docs.godotengine.org/en/latest/tutorials/3d/resolution_scaling.html)
- [Godot HDR output](https://docs.godotengine.org/en/latest/tutorials/rendering/hdr_output.html)
- [Godot variable rate shading](https://docs.godotengine.org/en/stable/tutorials/3d/variable_rate_shading.html)
- [Godot environment effects](https://docs.godotengine.org/en/latest/tutorials/3d/environment_and_post_processing.html)
- [AMD FSR SDK](https://gpuopen.com/amd-fsr-sdk/)
- [Intel XeSS releases](https://github.com/intel/xess/releases)
- [NVIDIA Streamline changelog](https://github.com/NVIDIA-RTX/Streamline/blob/main/changelog.txt)

Documentation and vendor pages can evolve; pin actual implementation revisions rather than assuming a product name establishes platform support.

## First implementation evidence

`tests/graphics_modern.gd` passes settings defaults, save/load, reset, Forward+-only SSR/SSIL, preserving requested choices across renderer changes, MSAA 8x and high-refresh cap application. Six translation catalogs pass all 1058 messages. Full game menu checks pass seven locales. Three actual daytime city captures (off, SSR, SSIL) were inspected with local SDK-enabled godot-ng on Radeon/RADV Renoir in Forward+ Vulkan; no obvious new full-screen artifacts observed. This is a limited view check, not a feature-wide quality or performance conclusion.

The initial graphical run with installed engine 1 in the original game root failed with `Element limit reached` before capture. The successful run used the release worktree and newer local engine, changing two variables; it does not identify or prove a fix for that resource failure. Keep this failure open and reproduce under controlled matching source/build conditions before publishing a new engine/game pair. Logs and images are in `~/.cache/harbortown-tests/ng-focus-hv2nqkth/pairedmodels/modern-graphics-city[-ng]-20261213*`.

## HDR10 displays

Select Graphics → HDR output → HDR10 display on a supported Forward+ or Mobile backend. Enable HDR in the desktop first. The preset requests linear HDR with AgX and automatic peak tracking. Windows defaults to 203 nits reference white. Saved manual overrides take priority where supported. Wayland manages both values and macOS manages reference white. The status shows current reference white followed by peak in nits. These are rendering targets, not panel measurements.

Godot NG 26443087b supplies linear HDR to the compositor, which handles display encoding. The game does not submit a native PQ swapchain or override desktop metadata. A Linux Wayland Vulkan llvmpipe window probe using the game settings reported HDR active, 426 and 10000 nits, then HDR off after disabling. Concurrent read-only HDMI-A-1 DRM inspection showed BT2020_RGB and HDR_OUTPUT_METADATA EOTF 2 with descriptor 0. The desktop already had HDR enabled. The maximum bpc property is a limit. Actual link depth, color accuracy, monitor switching, Windows and macOS remain unverified.

## HDR foundation

`graphics_hdr.gd` distinguishes backend capability, saved request and active display output. The game exposes request/reference-white/peak choices only on HDR-capable device/platform backends. Default luminance settings retain the startup/OS values; changing unrelated settings avoids repeated unchanged swapchain requests. The status label updates once per second while visible so display/OS changes do not leave a stale active claim. Headless/unsupported backends avoid unsupported display calls and preserve the saved request.

Modern-settings tests cover capability combinations, saved HDR selections and inactive SDR fallback; the preexisting full graphics-quality test passes with Forward+ as well. Localization checks pass all 1066 messages in six catalogs. HDR-enabled display color, calibration, screen switching and subviewport output are not verified locally and remain acceptance gates.

HDR implementation now also selects AgX instead of the city's SDR-only Filmic/ACES tonemapping and replaces SDR-only soft-light glow while HDR is requested on a capable backend. Disabling restores the original environment settings. Existing and newly created reversing subviewports receive HDR 2D with their original setting restored on disable. Idempotence/restoration tests pass, and DLSS failure recovery preserves the original HDR calibration baseline. Real HDR display validation remains pending.

The resource failure is now attributed to index-buffer RID capacity; see [capacity investigation](test-reviews/rendering-index-capacity-20261213.md). It is separate from the HDR display-capability checks.

Scaling and Windows-runtime details, including the unresolved full-city OOM attempts, are recorded in [the integration review](test-reviews/graphics-scaling-20261213.md).

The later exact-tag city pass and new VRS source/capability work are recorded in [the VRS integration review](test-reviews/graphics-vrs-20261213.md). Engine build 4 supersedes build 3 as the next intended game pin because it includes the VRS bindings and complete Windows template notices.
