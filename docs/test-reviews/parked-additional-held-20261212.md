# Additional parked-vehicle rendering study — 2026-12-12

Candidate only. The measurement baseline is `9612bcd81`; parked batching is still disabled by default and the seven-vehicle allowlist is unchanged. No RTX 4060 performance fix is claimed.

## Inventory

A fresh headless main scene was inventoried, including hidden geometry. Structural mesh counts are not visible draw calls: fire engine 1156, ladder truck 1092, concrete mixer 839, city bus 746, restored container truck 729, asphalt paver 690 and heavy recovery 590. The existing merger accepted these additional candidates:

| Candidate | Source meshes replaced | Merged material surfaces |
| --- | ---: | ---: |
| Heavy recovery | 578 (579 in the inventory profile) | 17 |
| Asphalt paver | 652 | 8 |
| Restored container truck | 96 | 11 |
| Bucket truck | 117 | 9 |

Occupant/visibility state can change the eligible count. These figures do not prove that interactive parked parts or paint changes remain correct.

## Controlled graphics evidence

Godot 4.8 RC 2, Compatibility, AMD Radeon Renoir, 960 × 600, daylight/dry weather, radio disabled, isolated fresh player data. Same-process ABBA/BAAB blocks with 60 settling frames, 8 warm-up frames per block and 320 focused samples per run. State was held during each A/B block. This is not a continuous-driving test.

The initial street camera showed identical draw and primitive counts in every paired view. Aggregate median frame times were 66.496 versus 66.448 ms. The candidate geometry did not affect this view, so this is not optimization evidence.

The next comparison kept the city visible and aimed the camera at each subject from about 60 m. Draw calls changed as follows (the four candidates are toggled together):

| View target | Original calls | Candidate calls |
| --- | ---: | ---: |
| Heavy recovery | 9891 | 8769 |
| Asphalt paver | 17889 | 16040 |
| Container truck | 19190 | 17707 |
| Bucket truck | 24965 | 23374 |

The default merged `lod_bias=0.25` changed 993, 549, 682 and 841 pixels in paired 960 × 600 images, with maximum channel differences 192–231. The inspected heavy-recovery crop shows altered front/glazing detail; this does not meet a claim of unchanged appearance.

A local-only `lod_bias=1.0` comparison reduced changed-pixel counts to 412, 179, 429 and 529, but large channel differences remain. No production code was changed. Raw timings varied substantially between runs and within A/B blocks: for example the original heavy-recovery view rose from about 23 ms to about 35 ms between runs. Only the draw-call reduction is accepted as robust evidence; no portable percentage FPS gain is accepted.

## Next checks

Separate full-resolution geometry batching from generated LOD differences before changing the merger. Inspect world-space transforms, material/lighting behavior and coplanar surfaces if a no-LOD control still differs. Then check nearby originals, moving camera transitions, repainting, working parts, nighttime blue-light interaction and Windows RTX 4060 driving. Do not expand or enable the optimization before those checks.

## Reproduction files (local cache)

- `~/.cache/harbortown-tests/parked-geometry-inventory.json`
- `parked-extra-held-day-20261212/{paired.csv,summary.json,snapshot-*.png}`
- `parked-extra-far-view-20261212/{paired.csv,summary.json,snapshot-*.png,heavy-crop-*.png}`
- `parked-extra-far-view-bias1-20261212/{paired.csv,summary.json,snapshot-*.png}`
- `parked-extra-profile.gd` is the latest local probe, based on the original workspace's settled day/night profiler and targeting indices 55, 34, 63 and 58. It currently overrides the candidate bias to 1.0.

The probe, inventory, snapshots and source-model restoration experiment remain local. No original family photographs or credentials were exported.

## Documentation checked

[Godot MultiMesh optimization](https://docs.godotengine.org/en/latest/tutorials/performance/using_multimesh.html) explains why spatial grouping matters: instances inside a MultiMesh are not individually culled. [Godot 3D optimization](https://docs.godotengine.org/en/latest/tutorials/performance/optimizing_3d_performance.html) distinguishes automatic Forward+ instancing from manual MultiMesh and discusses occlusion, transparency and LOD. These are engineering references, not benchmark results for this game.


## Follow-up: isolate full-resolution geometry

A fourth 320-focused-sample run forced both originals and merged instances to full detail (`lod_bias=1000000`) in the local probe. Primitive counts matched exactly in all four views: 1,212,299; 1,931,736; 2,091,562; 2,824,093. The same draw-call reductions remained. Image differences fell to 11, 5, 5 and 18 pixels, with maximum channel differences 2, 2, 38 and 42. The heavy-recovery close-ups were inspected and retained the front/glazing detail. This isolates generated LOD selection as the cause of the earlier large differences; it does not prove all lighting/transition cases.

A fifth local run retained normal imported LOD on originals and full geometry on merged instances. Draw counts fell, but candidate primitive counts rose; images differed by 466, 195, 114 and 188 pixels because the two representations now use different levels of detail. Timings remain diagnostic only. Both runs completed with 320 focused samples and no errors. Raw data and JSON summaries are in `parked-extra-no-lod-20261212/` and `parked-extra-full-batch-20261212/` under the same local cache. Probe scripts are `parked-extra-no-lod-profile.gd` and `parked-extra-full-batch-profile.gd`.

Next implementation work should preserve detailed geometry while reducing draw submission, then evaluate the triangle-count/memory tradeoff and actual transitions. The game's batch helper, cache format, default setting and allowlist have not been changed by this experiment.


## Full-geometry candidate: nighttime wet-weather check

A local-only helper removes generated LODs, uses normal `lod_bias=1` and increments its cache-format discriminator to 3. It remains in the local test cache; production helper/default/allowlist and the release candidate are unchanged. A synthetic geometry check passed transformed triangle preservation, shared material identity, exclusion of a working part, cache reuse and invalidation after a source transform changes.

The nighttime wet-weather run completed all 320 focused samples without errors in Godot 4.8 RC 2 / Compatibility / Radeon Renoir, 960 × 600. Logged night and wet values were both 1.0; emergency beacons were off. Four held views gave:

| View | Original → candidate draw calls | Original → candidate median frame ms | Changed pixels / maximum channel difference |
| --- | ---: | ---: | ---: |
| Heavy recovery | 10237 → 9676 | 36.872 → 33.897 | 420 / 125 |
| Asphalt paver | 17402 → 15919 | 55.647 → 57.368 | 194 / 106 |
| Container truck | 18465 → 17067 | 58.685 → 52.927 | 129 / 85 |
| Bucket truck | 22686 → 21288 | 71.558 → 66.854 | 166 / 163 |

Candidate primitives increased because original meshes retained their imported LODs. The first paired whole-city images were visually inspected; pixel analysis still finds differences. One view became slower despite fewer draw calls. This evidence does not justify default activation or an RTX 4060 performance claim. Camera transitions, moving parts/repainting in these four additional models and active blue-light lighting remain unverified.

Reproduction files: local cache `parked-full-geometry-candidate.gd`, `parked-full-geometry-check.gd`, `parked-full-geometry-night-profile.gd`, `parked-full-geometry-night.log`, and `parked-full-geometry-night-20261212/{paired.csv,summary.json,snapshot-*.png}`. The summary script is `summarize-parked-pairs.py`; comparisons select one original and one candidate block per view. This is a held-scene diagnostic, not continuous-driving FPS.


## Candidate integration checks

The full-geometry helper was rehearsed with the actual parked-distance scheduler and the existing seven-model integration scenario. It passed near/far hysteresis, whole-car layer-culling restoration, unchanged collision bounds, live fire-locker opening/closing and work lights, ladder-wheel/shutter exclusions, and selecting a complete separate driving model. Added checks on the rally coupe and pickup proved that original and merged surfaces share the workshop paint material and both follow repaint/reset. This is a local cache rehearsal; the production scheduler/helper were not replaced.

Command: `python3 tools/run_godot_scenario.py --timeout 360 -- godot-4.8 --headless --script /home/yeager/.cache/harbortown-tests/parked-full-geometry-integration.gd`. Final run exited 0 with both paint and seven-model checks passed. Log: `~/.cache/harbortown-tests/parked-full-geometry-integration.log`. An initial probe had mixed indentation and failed to parse; that probe was corrected before the successful run. These checks cover the existing seven models, not the four newly inventoried work vehicles.


## Native shared-mesh instancing experiment

A separate cache-only helper groups identical mesh resources with identical opaque materials, retaining the native mesh rather than rebuilding geometry or LOD. It excludes transparent/emissive/triplanar materials, blend shapes, skins, explicit working parts, nonconformal/negative transforms and custom visibility ranges. Groups remain within one parked vehicle. Godot's [MultiMesh documentation](https://docs.godotengine.org/en/latest/classes/class_multimesh.html) warns that culling and maximum-light limits apply to the entire group; these remain important night/blue-light checks.

A fresh structural inventory found 34 parked models with repeated resource/material pairs and a theoretical total of 2,393 submissions removable before view culling. This is not a measured frame saving. The four targeted candidates accepted container 433 → 71 groups, bucket truck 411 → 93, road mill 340 → 32 and concrete pump 306 → 55. Count differences from the broad inventory reflect stricter transform/material eligibility.

A renderer-backed synthetic check passed resource/material identity, transformed instance placement, complete custom AABB bounds, independent working part, shared repaint and container visibility. The headless Dummy renderer returned identity transforms from its MultiMesh readback and cannot verify GPU instance buffers; the check was rerun successfully under Xvfb/Compatibility llvmpipe. An initial city probe used an incorrect concrete-pump constant; the final run uses the actual `PUMP_TRUCK` constant and exited cleanly.

Godot 4.8 RC 2 / Compatibility / Radeon Renoir, 960 × 600, daylight/dry, 320/320 focused held-scene samples:

| View | Original → instanced calls | Original → instanced median ms | Changed pixels / max channel |
| --- | ---: | ---: | ---: |
| Container | 19335 → 17635 | 38.627 → 40.092 | 0 / 0 |
| Bucket | 24921 → 22498 | 43.698 → 43.585 | 1 / 4 |
| Road mill | 26925 → 24509 | 51.375 → 53.645 | 13 / 43 |
| Concrete pump | 24597 → 23107 | 57.104 → 55.715 | 4 / 11 |

The road-mill candidate city image was visually inspected. Native instancing preserves appearance much better in these views than newly generated combined LODs, but frame time did not improve consistently. Source and candidate primitive counts differed slightly in the first three views due to group-level selection/culling; the fourth matched exactly. No default activation or RTX 4060 gain is justified. Next isolate shadow/light costs and measure continuous driving and transitions, then evaluate Windows hardware.

Local reproduction: `parked-instance-inventory.{gd,json,log}`, `parked-native-instance-candidate.gd`, `parked-native-instance-check.gd`, `parked-native-instance-profile.gd`, `parked-native-instance-day.log`, `parked-native-instance-day-20261212/{paired.csv,summary.json,snapshot-*.png}`. All are under `~/.cache/harbortown-tests/`. Production source and release candidate remain unchanged.


## Existing distant-shadow setting: cost isolation

A separate held-city probe toggled only the existing `limit_parked_vehicle_shadows` setting and called its actual updater; no batching was built. All four cameras were approximately 60 m from their named subjects. The existing setting suppresses parked shadows beyond 26 m and restores them within 24 m. Godot 4.8 RC 2 / Compatibility / Radeon Renoir, 960 × 600 daylight/dry, 320/320 focused samples, clean exit:

| View | Original → limited shadows calls | Original → limited median ms | Changed pixels / max channel |
| --- | ---: | ---: | ---: |
| Container | 19335 → 18467 | 38.103 → 37.676 | 312 / 10 |
| Bucket | 24921 → 22070 | 44.414 → 43.009 | 9396 / 133 |
| Road mill | 26925 → 23772 | 51.012 → 48.305 | 20285 / 123 |
| Concrete pump | 24597 → 23087 | 50.483 → 47.666 | 9376 / 139 |

GPU median render time also fell in these held views (34.879 → 31.717, 41.865 → 37.013, 52.278 → 42.449, 48.632 → 43.684 ms). This is an explicit quality tradeoff: vehicle shadows disappear, visible in the inspected road-mill view. It is already part of the existing Performance preset; this experiment changes no defaults. The small total-frame improvements do not explain or resolve all reported RTX 4060 lag. Continuous-driving frame pacing, city geometry and lighting still need investigation.

Local files: `parked-shadow-cost-profile.gd`, `parked-shadow-cost-day.log`, `parked-shadow-cost-day-20261212/{paired.csv,summary.json,snapshot-*.png}`. The CSV's generic `batched` column means the shadow limit is enabled in this probe; no batching is performed.
