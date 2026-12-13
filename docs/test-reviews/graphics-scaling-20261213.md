# Scaling and Windows rendering-runtime integration — 2026-12-13

## Implementation

`graphics_scaling.gd` stores named FSR1/FSR2/MetalFX spatial/temporal requests, selecting Forward+ on restart. MetalFX choices require an active Metal driver and the device's actual feature flags. Metal is written only as a macOS override, preserving portable Windows/Linux profiles. Unsupported requests retain their saved name and use bilinear rendering. Existing unnamed scaling profiles, including Nearest, remain outside this helper's request map.

MetalFX temporal input-scale bounds come from RenderingDevice limits. The float32 Vector2 conversion is rounded inward where needed so a boundary value does not accidentally fall outside native double limits. Quality settings and adaptive resolution respect these bounds; requested scales remain saved and the caption reports when hardware limits constrain the effective percentage. Renderer icons map to the existing five atlas regions rather than indexing past the atlas when choices are added.

Renderer selection loads a fresh copy of the override file before updating it. This preserves later edits and does not resurrect removed keys from a stale menu snapshot. Ordinary graphics preferences remain in preferences.cfg; the backend override is graphics.cfg.

## Verification

- Headless scaler tests pass capability combinations, named save/load, portable driver overrides, inactive fallbacks, FSR1/FSR2 viewport modes, float32 bounds and 2000 adaptive steps respecting a simulated hardware minimum.
- The latest full-game headless menu test passes seven locales, renderer atlas bounds, preservation of a later override-file value and removal of an old key, plus three native/FSR1/FSR2 viewport states. It ran alone in an owned 2 GiB systemd scope; recorded peak 1783070720 bytes. This is settings/menu coverage, not graphical rendering.
- Existing full graphics-quality/Nearest/legacy-DLSS regression passes with Forward+.
- Small real RADV Vulkan GPU fixture passes: native, FSR1 and FSR2 produce distinct nonempty 640x480 captures, inspected visually. This is a primitive integration fixture, not city quality, motion or FPS proof.
- Six catalogs pass all 1072 messages.
- Full original-root graphical scaling replay was killed twice by the host's GLOBAL OOM killer, not a logged renderer assertion. First kernel victim PID 2239928 at 16:10:23; second PID 2243809 at 16:18:49. The second test was isolated in an owned MemoryMax=6G scope but peaked at 5843402752 bytes; kernel constraint was global, not the scope limit. /tmp was a 13 GiB tmpfs resident workload and an unrelated Git pack process reached about 9 GiB RSS. Other project files/processes were not changed. The repeated log path was overwritten by the bounded retry; kernel journal and scope peak retain failure evidence. Neither attempt establishes a city pass. Wait for adequate host memory before repeating a heavy replay; do not run two full game instances together.

## Windows runtime export correction

Godot's Windows exporter defaults Direct3D 12 extra libraries to Auto, which excludes them when the project starts in OpenGL. The game allows changing renderers later. Windows preset now explicitly exports the Agility SDK DLLs into the x86_64 subdirectory even with OpenGL as default. The existing installer includes subdirectories.

`packaging/windows/d3d12-runtime.json` pins SDK 1.618.5 DLL and license hashes. Official NuGet archive was downloaded over HTTPS; the separate flat-container SHA512 endpoint returned 404, so no independent SHA512 verification is claimed. Both actual DLLs from CI Windows artifact 16678868287 match the corresponding official NuGet bytes exactly. The installed matched build-1 template DLLs match too. Runtime license text is included with only line-ending/trailing-whitespace normalization; a non-whitespace content check passed. The original license hash is retained in provenance. No SDK binaries/headers are committed.

`stage_windows_runtime.py` validates both template and exported DLL bytes before staging license/provenance, and rejects unexpected paths/corruption. Fourteen installer/DLSS/Windows-runtime Python tests pass. A small actual Godot Windows export using matched build-1 editor/templates with default OpenGL and forced D3D12 succeeds; both DLLs appear at the expected x86_64 paths and the validator/notices pass. Fixture `windows-d3d-export-fixture-k38qw4vn/review.json` records its six files. Initial attempt failed because the fresh test XDG directory had no templates; explicit custom template paths in the fixture resolved this preparation issue. The fixture is NOT a game release and was not executed on Windows.

## Remaining gates

A static full-city scaler view now passes as recorded below; moving/night/rain captures, actual Metal hardware and temporal bounds, Windows D3D12 execution, real RTX DLSS and performance/latency measurements remain open. Build 3 passed archive review; the later build 4 must pass CI/archive review before game pin/install and end-to-end exported-game claims. No new game release/push or installed-command change for these additions.

Evidence is under `~/.cache/harbortown-tests/ng-focus-hv2nqkth/pairedmodels/`, including graphics-scaling-fixture-20261213*, graphics-scaling-city-20261213*, and windows-d3d-export-fixture-k38qw4vn/.

## Exact engine build 3 verification

GitHub workflow [49124619006](https://github.com/yeager/godot-ng/actions/runs/49124619006) passed all seven native build jobs and packaging for source `e685e762728177545ff32e1714a468d418fbfdf1`. The tagged release remains a draft pending complete distribution review and game integration. Downloaded editor ZIP and desktop-template TPZ match engine-build.json sizes and SHA256 hashes; both ZIP CRC checks, member/path inspection, ELF/PE/Mach-O signatures and nested macOS archive checks pass. Both platform DLSS runtimes and their license bytes match pinned provenance. Archive extraction also passes gitleaks. These are archive integrity checks, not Windows/macOS execution.

The installer successfully installed the candidate under its exact source revision with a separate cache-local command. Reported version: `4.8.rc2_harbortown3.harbortown.e685e7627`. The system `godot-4.8` command and committed game lock remain unchanged. The actual release candidate passes `graphics_dlss`, `graphics_scaling`, `graphics_modern` and `graphics_quality` headless scenarios, each using an isolated save directory. Logs: `~/.cache/harbortown-tests/engine-native3-review/`. Full city scaler rendering, RTX evaluation, HDR display and Apple MetalFX checks remain outstanding.

The same tagged build also passes the real RADV Vulkan native/FSR1/FSR2 primitive fixture. All three images were inspected; their distinct edge reconstruction is visible without obvious full-frame corruption. This remains a 640x480 static primitive test, not a city or performance acceptance. Candidate logs/images: `~/.cache/harbortown-tests/engine-native3-review/scaling-gpu*`. The game packaging workflow now includes the modern/scaling settings scenarios alongside its existing graphics checks; this local workflow change has not run in game CI yet.

## Later full-city pass and next engine pin

The exact tagged engine-3 full-city scaling replay now passes after host memory pressure cleared. Native/FSR1/FSR2 1280x720 city images were inspected; scope peak 8427565056 bytes. Details and preserved earlier failure evidence are in [the VRS review](graphics-vrs-20261213.md). Motion/night/rain remain open. Next intended game pin is now build 4, source a97a5639, which adds VRS script flags and the complete Windows runtime notices to templates. Build 3 stays a reviewed candidate, not the new installed game standard.
