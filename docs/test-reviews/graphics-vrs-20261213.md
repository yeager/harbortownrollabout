# VRS integration — 2026-12-13

## Engine correction

Published source commit `a97a563999a4aa03ecd8891c2d8aa2642824781c` in yeager/godot-ng corrects the actual VRS conversion shader. Documented palette bytes 0/85/170/255 now decode to fragment sizes 1/2/4/8 independently of the maximum supported shading-rate exponent. A documented 2x2 map previously became 1x1. Fragment-density-map output now uses reciprocal fragment sizes instead of subtracting the logarithmic input from 1. Existing shading-rate maximum/aspect handling remains unchanged. Attachment-VRS and multiview capability names are exposed at existing enum slots 2/0.

The regression probe reads the production vertex/fragment shader and renders all 16 color pairs into offscreen integer-rate and normalized-density targets. It verifies both one-view and two-view passes with reversed X input in the second layer. All 96 output pixel pairs pass on RADV Renoir and llvmpipe LLVM 22.1.8. The previous shader fails at requested X=2 (actual encoded rate 0 instead of 4); the scenario wrapper detects the logged assertion. The negative control is not a successful/leak-free run. The corrected local native build compiles in 106 seconds and repeats the GPU/capability probe successfully. This local combination binary is not a tagged/pinned engine release.

[Build 4 CI](https://github.com/yeager/godot-ng/actions/runs/49132431809) is building the exact committed source for Linux, Windows and macOS. Publication remains pending archive review. It also adds both Microsoft Direct3D runtime notices inside the template archive, pins/checks both DLLs and rejects missing, additional, changed or symlinked dependencies before packaging. Two package-verifier unit tests (five negative alterations) and four SDK tests pass. Staged/outgoing gitleaks scans passed before the source/tag push. No official Godot PR/issues.

## Game integration

The new graphics_vrs helper offers Balanced/Performance only when an actual Forward+/Mobile device reports attachment VRS or rasterization rate map support. It is hidden on older engine bindings, unsupported hardware, Compatibility and headless backends. Default settings preserve the startup mode; new profiles keep VRS off. Requested settings survive unavailable-device fallback.

The maps are small immutable 128x72 RGB8 textures, generated once per quality level and cached. Their centers retain 1x1 shading; the periphery requests only 2x2, without 4x4/8x8 modes. Reapplying an unchanged setting does not regenerate the map or request another conversion. Reset restores the original mode, texture and update policy. DLSS failure recovery preserves the original VRS baseline alongside HDR calibration. All six translation catalogs pass 1075 messages.

The VRS scenario passes capability combinations, map colors/center coverage, cache reuse, unchanged update policy, fallback, restoration, save/load and DLSS-recovery baseline tests. Full-game headless menu checks pass actual capability filtering and seven locales. Local hardware lacks attachment VRS; these settings and shader-conversion tests are not proof of actual coarse scene shading, readable peripheral details, UI output, resize correctness or an FPS gain. Such hardware acceptance remains open. Game packaging CI includes this scenario but has not run the local game changes yet.

## Exact tagged city rendering

With host memory pressure gone, the original project root passes the complete graphical graphics_scaling scenario using exact tagged engine 3, version `4.8.rc2_harbortown3.harbortown.e685e7627`. It checks seven menu locales and fresh override-file preservation, then captures a real 1280x720 city view in native, FSR1 and FSR2 modes. All three images were inspected: the expected reconstruction/edge differences are visible, with no obvious new full-screen color corruption in this view. The isolated scope peaked at 8427565056 bytes and exited cleanly. The two previous GLOBAL OOM attempts remain recorded failures; they are not erased by this later pass.

The tagged engine also passes the full graphics_quality scenario after VRS integration, covering Nearest/legacy-DLSS migration, Windows-profile choices, adaptive rollback, persistence and reset. This does not establish Windows execution or an RTX performance gain. Static city views do not cover motion, rain/night or all locations. Engine 4 must still be verified before replacing the game lock/installed commands; engine 3 lacks the new VRS script flags and template-runtime notices.

Evidence: `~/.cache/harbortown-tests/engine-native3-review/` (vrs-palette-native.log, vrs-palette-lavapipe.log, vrs-negative-final.log, vrs-game-menu.log, graphics-quality-vrs.log, scaling-city.log and scaling-city/*.png).

Sources: [Godot VRS palette](https://docs.godotengine.org/en/latest/tutorials/3d/variable_rate_shading.html), [Vulkan density maps](https://docs.vulkan.org/refpages/latest/refpages/source/VK_EXT_fragment_density_map.html), [fork implementation notes](https://github.com/yeager/godot-ng/blob/a97a563999a4aa03ecd8891c2d8aa2642824781c/misc/harbortown/VRS.md).

## Tagged Forward+ driving attribution

A separate exact-tag engine-3 run completes 480/480 moving, focused frames over 52.632528 m with fixed 1/60 s simulation steps, 130 m range, 75% scale and zero adaptive changes. Saved settings pass the scenario's invariants and its final city image was inspected. Scope peak: 4869267456 bytes. No traffic body/visibility/shadow experiments were enabled.

After excluding the initial interval, medians are frame 33.210 ms, game update 7.808 ms, engine frame setup CPU 9.860 ms, viewport render CPU 6.667 ms and viewport GPU 5.815 ms, with 6926 draw calls. Frame p95/p99 are 40.806/48.134 ms. These timers overlap and must not be added as independent frame-time components. The single 716.444 ms maximum coincides with a 676.104 ms previous diagnostic/log interval; do not attribute that maximum solely to gameplay. Typical diagnostic interval median/p95 is 0.125/0.209 ms.

This baseline points toward CPU scene preparation/submission and gameplay work before further pixel-shading cuts on this Radeon system. It is not a before/after improvement, an RTX/Windows result or a global FPS guarantee; the diagnostic hides gameplay UI and uses a controlled route. Next performance work should attribute and reduce the high submission/culling cost while preserving images and simulation. Evidence: drive-forward-plus.log and drive-forward-plus/{cost.csv,summary.json,final.png} in the same cache review directory.
