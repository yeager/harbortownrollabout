# Static detail instancing review — 2026-12-12

## Outcome

Keep ordinary rendering as the default. The pump experiment reduces draw submissions while preserving the reviewed appearance, but a longer comparison did not show a reliable frame-time improvement. It is available in the source checkout with `-- --experimental-pump-instancing`; it is not enabled by the performance preset. Published 0.3.1 packages are unchanged. The reported Windows RTX 4060 performance problem remains unresolved.

## Source implementation and ownership

`scripts/static_mesh_instances.gd` groups immutable opaque leaf details only when they already share the same native mesh and material resource. It keeps each group under the original immediate parent and uses the original local transform directly. Parent movement and visibility therefore carry the instances. Separate private materials retain their ownership; the implementation does not deduplicate materials by equal parameter values. Transparent/emissive parts, skins/blend shapes, overlays, custom bounds/ranges and unsupported transforms remain separate. Individual source geometry and visibility must remain immutable after preparation.

Native vertex/index/LOD data is reused. Bounds cover all instances; the group's detail bias accounts for its largest uniform instance scale. Original source nodes remain hidden for reference; collision bodies and localized readouts are retained. The game's only caller is the four fuel dispensers behind the explicit experiment flag.

Godot's [MultiMesh documentation](https://docs.godotengine.org/en/stable/classes/class_multimesh.html) describes grouped visibility and a shared per-object light limit. These constrain wider use; the implementation groups locally and the actual pump scene was reviewed under day/night lighting. This is not a blanket lighting or performance guarantee for arbitrary scene branches.

## Functional and visual verification

- `tests/static_mesh_instances.gd` passed headless and with the Compatibility renderer. It covers shared native resources, exact instance transforms in the renderer-backed run, complete bounds, parent motion/visibility, independent private materials, excluded lamps/glass, scale bias and idempotence. The final headless run also verifies that the independent collision body remains active and retains its pose. The Dummy renderer cannot verify instance-buffer readback, so that assertion is explicitly limited to graphical runs.
- Five texture modes across three camera views exercised local/world triplanar UV1, the actual brushed UV2 detail finish and combined UV1/UV2. All 15 image pairs using the source implementation were pixel-identical at 960 × 600. This result is specific to those fixtures.
- Four actual pumps prepared 86 source details → 32 groups each: 344 eligible sources → 128 groups in total. This is a subset of dispenser geometry, not a 63% reduction in all station rendering.
- The actual city scene completed 36 paired views: four pumps × three camera poses × daylight/two real player blue-light phases at night. Maximum changed pixels per pump were 11 / 9 / 10 / 2; maximum channel differences were 20 / 18 / 20 / 4. Original/instanced views were inspected, including clear front views where a price sign obscured a reverse view. The shape, texture placement, hose/nozzle layout, labels and reviewed lighting were retained; this does not assert universal pixel equivalence.
- The full `tests/pump_prices.gd` passed both without the flag (zero optimized dispensers) and with the flag (four optimized dispensers). Eight meter displays, 24 nozzle prices, all seven languages and the existing wash-lane checks passed. New helper and opt-in pump scenario coverage are included in the future package workflow. Actionlint and changed-file whitespace checks passed.

The 36 graphical pairs and timing probes were captured while the development candidate was automatically prepared. The final opt-in guard was then added without changing the helper or preparation body; the final default/enabled integration runs verify that guard. Reproducing the city fixtures now requires the explicit experiment flag.

## Pump-only held-scene measurements

Godot 4.8 RC 2 / Compatibility / Radeon Renoir; actual borderless 960 × 600, daylight/dry, same-process ABBA/BAAB and 320/320 focused samples. Only dispenser representation was toggled; other city objects retain their normal representation. Clean exit.

| View | Original → instanced calls | Original → instanced median ms | Changed pixels / max channel |
| --- | ---: | ---: | ---: |
| Road | 25338 → 25122 | 67.047 → 64.416 | 1 / 40 |
| Forecourt | 15838 → 15406 | 31.384 → 33.633 | 0 / 0 |
| Close pump | 24412 → 24154 | 48.889 → 49.629 | 0 / 0 |
| Reverse view | 20698 → 20409 | 49.396 → 49.244 | 0 / 0 |

The forecourt slowdown justified a longer repeat: two views, 60 settling frames per block and 80 samples per block, 640/640 focused samples, clean exit.

| Repeated view | Original → instanced calls | Original → instanced median ms | Original → instanced render CPU / GPU ms |
| --- | ---: | ---: | ---: |
| Forecourt | 15828 → 15396 | 27.164 → 28.200 | 25.200 / 24.595 → 26.137 / 25.594 |
| Close pump | 24377 → 24119 | 40.256 → 40.438 | 38.290 / 36.996 → 38.455 / 37.078 |

Forecourt block medians in A/B/B/A order were 27.129 / 27.379 / 28.572 / 27.253 ms. Close-view medians in B/A/A/B order were 40.350 / 40.528 / 40.161 / 40.576 ms. Reducing calls did not produce the requested frame-rate gain here, so default activation is rejected. Absolute values from different runs are not controlled cross-run comparisons. Rendering timers overlap work and should not be summed as independent costs.

## Broader probes retained for research

A cache-only shared-resource instancing variant allowed triplanar finishes across five landmarks and four pumps: 1,080 sources → 200 groups. It completed 320 focused samples with a clean exit. Original → candidate median ms were 68.384 → 73.001, 71.795 → 70.259, 66.007 → 65.177 and 66.454 → 63.475. Draw calls fell by 850–880, with 1 / 6 / 0 / 0 changed pixels. This also did not provide a uniform timing improvement.

A separate content-key variant compares native packed surface buffers, UV/LOD data and shadow topology across distinct mesh resources while retaining material identity. It accepted 2,343 sources → 464 groups. Its structural key checks reject geometry, UV, LOD-threshold and shadow differences and preserve private material independence. An initial fixture queried global transforms before entering the scene tree; deferring it corrected that fixture error. Six local/world brushed-detail comparison pairs with distinct identical mesh resources differed by at most 25 pixels and seven channel values.

The broader content-key scene completed 320 focused samples and a clean exit. Original → candidate median ms were 66.028 → 74.888, 71.478 → 63.013, 68.947 → 69.277 and 72.017 → 64.860. Calls fell by 1,649–1,871, with 1 / 0 / 4 / 3 changed pixels. It remains cache-only; its mixed timings do not justify adding it to normal gameplay. Source instancing uses exact shared resources, not this content-key technique.

## Local evidence and reproduction

All captures use fresh user data through `tools/run_godot_scenario.py`.

Under `~/.cache/harbortown-tests/`:

- Source helper fixtures: `static-parent-triplanar-render.{gd,log}` and `static-parent-triplanar-render-20261212/{summary.json,mode*-original.png,mode*-instanced.png}`.
- Actual pumps: `pump-parent-instancing-render.{gd,log}` and `pump-parent-instancing-render-20261212/{pairs.csv,summary.json,pump*-original.png,pump*-instanced.png,comparison-*.png}`. Add `--experimental-pump-instancing` when running the fixture against the final source.
- Timing: `pump-parent-instancing-profile.{gd,log}`, `pump-parent-instancing-profile-20261212/{paired.csv,summary.json,snapshot-*.png}`; `pump-parent-instancing-profile-repeat.gd`, `pump-parent-instancing-repeat.log` and `pump-parent-instancing-repeat-20261212/{paired.csv,summary.json,snapshot-*.png}`. These source fixtures likewise now require the flag.
- Integration logs: `pump-instancing-default-final.log`, `pump-instancing-enabled-final.log`.
- Earlier prototypes: `static-triplanar-render*`, `static-content-triplanar-render*`, `static-native-instance-*`, `static-native-content-*`; these are diagnostic local code/data, not shipped features.

Long gameplay, other renderers/platforms, memory/startup effects and the reported Windows/NVIDIA issue remain open. No model quality rating or portable FPS improvement is claimed.
