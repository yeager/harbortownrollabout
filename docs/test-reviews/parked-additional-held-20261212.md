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


## Full-fleet full-geometry probe and native LOD readback — 2026-12-12

Cache-only full-geometry batching accepted 61 parked models: 13,949 original mesh instances became 692 material surfaces. Production defaults and helpers remain unchanged. Actual Radeon Renoir / Compatibility viewport was 960 × 600, daylight/dry, with 320/320 focused samples and held-state ABBA/BAAB comparisons.

| View | Original → batched median ms | Calls | Primitives |
| --- | ---: | ---: | ---: |
| Heavy recovery | 22.052 → 18.597 | 9084 → 7553 | 910369 → 1372000 |
| Road paver | 35.300 → 29.565 | 16303 → 12658 | 1612688 → 2738153 |
| Container truck | 37.967 → 31.413 | 18334 → 14953 | 1699308 → 2546693 |
| Bucket truck | 55.119 → 44.983 | 22210 → 18811 | 2183181 → 3029966 |

The first original/candidate city image pair was inspected: overall placement is retained, but vehicle detail differs. Pixel comparisons changed 523/933/461/486 pixels, with maximum channel differences 227/232/224/234. This is one held-scene local run, not Windows RTX 4060 validation, continuous-driving evidence, or grounds to enable the candidate. Full geometry increases primitive counts substantially relative to the original native LODs.

The next investigation can read existing imported LOD topology instead of generating replacement geometry. The official [RenderingServer API](https://docs.godotengine.org/en/latest/classes/class_renderingserver.html#class-renderingserver-method-mesh-get-surface) documents `mesh_get_surface()` and the `lods` entries containing `edge_length` and `index_data`. A direct Godot 4.8 RC 2 probe on the actual SandCat GLB passed: 34 surfaces, 33 with native LODs, 91 LOD levels, all with nonempty index buffers. This proves readback availability only; decoding indices, combining LODs, distance thresholds, animation, lighting, memory and visual fidelity remain unimplemented/unverified.

Reproduction files under `~/.cache/harbortown-tests/`: `parked-full-fleet-profile.gd`, `parked-full-fleet-day.log`, `parked-full-fleet-day-20261212/{paired.csv,summary.json,snapshot-*.png}`, and `native-lod-readback.gd`. The readback ran through the fresh-userdata scenario launcher and exited 0.


### Native LOD topology round-trip validation

A cache-only decoder/round-trip prototype now reconstructs each native LOD's `PackedInt32Array` from RenderingServer byte buffers and passes those original indices and thresholds to `ArrayMesh.add_surface_from_arrays()`. It verifies exact threshold/key and index-array equality after re-reading the rebuilt mesh. All 34 actual SandCat surfaces and 91 native LOD levels passed. Synthetic 65,535-, 65,536- and 65,537-vertex meshes exercise the 16-bit/32-bit index boundary and passed, including references to the last vertex.

The local 4.8 RC 2 build does not expose `ArrayMesh.surface_get_lods()` through ClassDB; the documented RenderingServer readback is necessary here. An initial synthetic fixture incorrectly gave its LOD as many indices as the base mesh; Godot rejected it. Correcting the fixture to provide a genuinely smaller LOD produced a clean exit with no logged errors. No production mesh or runtime code changed.

Reproduce: `python3 tools/run_godot_scenario.py --timeout 90 -- godot-4.8 --headless --path . --script /home/yeager/.cache/harbortown-tests/native-lod-roundtrip.gd`. This validates lossless individual-surface readback/reconstruction, not the as-yet-unimplemented combined-surface distance selection or performance.


## Native-LOD combined-surface candidate — 2026-12-12

The new cache-only helper combines original imported index topology rather than invoking `ImporterMesh.generate_lods()`. Source errors are scaled by each part's uniform local scale and `lod_bias`; transition errors are rounded upward into logarithmic bins with ratio 1.6 to bound duplicate index-buffer storage. At each combined threshold, every part contributes its original base indices or one of its original native LOD index arrays, shifted by its vertex offset. Group-level bounds and threshold rounding can retain more detail than separate original instances, so this does not promise identical per-pixel LOD selection. Skinned/blend-shaped meshes and nonconformal car transforms are excluded. Material/resource sharing, explicit working-part exclusions and the opt-in boundary remain intact.

The actual pinned [GLES3 LOD selection source](https://github.com/godotengine/godot/blob/5ba7e0ac4/drivers/gles3/storage/mesh_storage.h) and [camera/AABB distance calculation](https://github.com/godotengine/godot/blob/5ba7e0ac4/drivers/gles3/rasterizer_scene_gles3.cpp) were inspected. Native LOD errors are screen-scaled by model scale/bias and distance; replacing many part AABBs with a combined AABB can change selection. Cache format 4 includes native LOD topology and per-part bias in its geometry signature.

### Verified structural and integration checks

- Exact original base/LOD indices, transformed base vertices, mixed indexed/nonindexed sources, uniform-scale and bias compensation passed. Individual imported readback also passed the 16/32-bit boundary cases described above.
- Cache reuse, transform invalidation and bias invalidation passed.
- SandCat: 13 compatible sources become 3 surfaces with 18 combined native LOD levels.
- Actual seven-model scheduler rehearsal passed near/far hysteresis, layer-culling restoration, unchanged collision bounds, live fire-locker opening/closing and work lamps, ladder exclusions, shared workshop repaint/reset and complete separate driving-model selection.

### Held-city daylight measurements

Godot 4.8 RC 2 / Compatibility / Radeon Renoir, actual 960 × 600, daylight/dry, 320/320 focused samples, same-process ABBA/BAAB. 61 parked models accepted: 13,936 sources → 690 surfaces. This is a broader cache-only experiment than the production seven-model opt-in.

| View | Original → native-batch median ms | Calls | Primitives | Changed pixels / max channel |
| --- | ---: | ---: | ---: | ---: |
| Heavy recovery | 23.961 → 20.457 | 9084 → 7556 | 925861 → 928395 | 89 / 167 |
| Road paver | 36.936 → 29.204 | 16303 → 12658 | 1612574 → 1643256 | 253 / 169 |
| Container truck | 39.079 → 31.279 | 18334 → 14953 | 1699122 → 1707874 | 121 / 179 |
| Bucket truck | 49.251 → 42.732 | 22210 → 18811 | 2194273 → 2205843 | 142 / 190 |

All four original/candidate cropped image pairs were inspected. The large shape/glazing differences from regenerated combined LODs are reduced; small detail/edge differences remain. Primitive counts are now approximately 0.27–1.90% above each paired original rather than the much larger full-geometry increase. This is one held-state local run, not sustained driving or RTX 4060 proof. View 0 has noticeable block-to-block timing drift (original block medians 27.307 and 22.122 ms; candidate 25.401 and 19.808 ms), so its pooled median needs particular caution. Views 1–3 have much steadier per-block results. Do not compare absolute timing across older runs as a controlled A/B experiment.

Cache reproduction files: `parked-native-lod-candidate.gd`, `parked-native-lod-check.gd`, `parked-native-lod-topology-check.gd`, `parked-native-lod-integration.{gd,log}`, `parked-native-lod-fleet-profile.gd`, `parked-native-lod-fleet-day.log`, `parked-native-lod-fleet-day-20261212/{paired.csv,summary.json,snapshot-*.png,comparison-crops-*.png}`. Night/rain, continuous transitions/driving, runtime memory/startup and Windows hardware verification remain open. No production source/default changes at this review point.


### Night/rain results and opt-in implementation

The same full-fleet prototype completed a separate night/wet run: 320/320 focused samples, 960 × 600, actual night and wet blends both 1.0, clean exit.

| View | Original → native-batch median ms | Calls | Primitives | Changed pixels / max channel |
| --- | ---: | ---: | ---: | ---: |
| Heavy recovery | 32.789 → 31.308 | 10234 → 8706 | 1129850 → 1132384 | 67 / 93 |
| Road paver | 45.194 → 34.994 | 17402 → 13543 | 1807330 → 1839180 | 181 / 128 |
| Container truck | 41.522 → 35.462 | 18465 → 15084 | 1741872 → 1750624 | 96 / 106 |
| Bucket truck | 52.626 → 44.132 | 22686 → 19283 | 2308823 → 2320361 | 128 / 170 |

All four night crop pairs were inspected. Small detail/edge differences remain, with the original painted body, glass and lighting arrangement retained in these views. This is not a blue-light sequence, near/far transition movie or Windows measurement. Files: `parked-native-lod-fleet-night.log` and `parked-native-lod-fleet-night-20261212/{paired.csv,summary.json,snapshot-*.png,comparison-crops-*.png}` in the local test cache.

After the prototype checks, `scripts/parked_vehicle_batch.gd` was updated to this native-LOD method in the existing **seven-model opt-in experiment only**. The all-fleet experiment is not enabled in normal gameplay. `tests/parked_vehicle_batch.gd` now covers transformed base triangles, shared material identity, separate working parts, cache reuse/transform/bias invalidation, mixed indexed/nonindexed sources, exact original selected LOD topology and 16/32-bit index boundaries; it passed against the actual source helper. The actual `tests/parked_vehicle_lod.gd` also passed against the new source helper with a fresh data directory, covering seven-model hysteresis/culling/bounds/working parts/driving selection. The new structural scenario was added to the future package gate; actionlint and changed-file whitespace checks passed. The released 0.3.1 artifacts remain unchanged.

Default activation, expanding beyond the seven reviewed models, continuous-driving frame pacing, blue-light/transition visuals, runtime memory/startup cost and RTX 4060 verification remain open. Local source implementation does not prove a fix for the reported Windows lag.


## Source seven-model distance and blue-light image sweeps — 2026-12-12

The actual source scheduler/helper at `a33c705dd` was exercised graphically with 13 camera distances per model (60, 54, 51, 49, 46, 44, 40, 44, 46, 49, 51, 55, 60 m), in daylight and both actual player-ambulance blue-light phases at night. Camera distance and the prior hysteresis state determine the expected representation. The same-camera original reference is rendered after each actual state. The city is held stationary; this is a discrete camera-pose sweep, not sustained driving through the threshold.

The corrected full run exited 0 after 273 image pairs and 63 representation changes. All 105 near-state image pairs were pixel-identical. An earlier run completed the same checks/images but left `Engine.time_scale` at zero before the game's delayed quit; its test fixture timed out and is not counted as a fully passed run. The fixture now restores time scale before quitting. No production quit behavior was changed.

Visual review found that the fire station occluded the rally coupe in the first full sweep. Its zero-pixel difference was therefore not useful visual proof for that vehicle. A separate unobstructed rally sweep hid that occluding station, completed 39 image pairs and nine representation changes, and exited 0. Its 15 near comparisons were pixel-identical; its far images now show the actual coupe. The other six vehicles' day/night cropped original/actual pairs and the corrected rally pairs were inspected.

| Model | Maximum changed pixels, daylight far views | Maximum changed pixels, night far views |
| --- | ---: | ---: |
| Rally coupe, unobstructed repeat | 46 | 42 |
| Flatbed recovery | 89 | 70 |
| City bus | 41 | 39 |
| Ladder truck | 334 | 275 |
| Porsje 917 | 36 | 62 |
| Fire engine | 18 | 18 |
| DAM pickup | 103 | 91 |

Images are 960 × 600. Remaining differences are localized detail/edge changes from combined bounds/threshold selection, not evidence of exact far-state pixel equivalence. The ladder truck has the largest reviewed difference; this remains a limitation. Light phases were staged through the game's actual player lighting functions beside each subject; this does not replace the separate photometric blue-spill tests or prove every possible surrounding-light configuration. Windows RTX 4060, all other fleet models and long gameplay sessions remain unverified.

Cache reproduction: `parked-native-lod-transitions.gd`, `parked-native-lod-transitions-final.log`, `parked-native-lod-transitions-final-20261212/{transitions.csv,image-review.json,*-actual.png,*-original.png,comparison-*.png}`; `rally-native-lod-transitions.gd`, `rally-native-lod-transitions.log`, `rally-native-lod-transitions-20261212/{transitions.csv,image-review.json,*-actual.png,*-original.png,comparison.png}`. The failed run's log, image-review summary and selected comparison were retained; its redundant raw PNGs can be recreated from the corrected run and were removed after review.


## Static landmark/primitive-mesh follow-up probe — 2026-12-12

A cache-only variant accepts explicitly supported primitive mesh shapes as well as ArrayMesh, reusing native indices for imported surfaces. Text/trail and other unsupported mesh classes remain excluded. An initial BoxMesh probe exposed that `surface_get_primitive_type()` is not bound on that class in this engine; the variant now reads the primitive type through RenderingServer. A transformed-primitive structural/cache/separate-part check passed after correction.

Five landmark roots and four fuel-pump roots accepted 1,439 compatible source meshes → 103 material surfaces. Police gate panels were explicitly excluded. This experiment is not enabled in the game and has not undergone full door/gate/refuelling/night integration. The four pumps accepted only six sources each: most of their visible parts were not mergeable under the shared-material/transform/finish restrictions. Do not equate total pump geometry with the measured savings or globally share mutable materials. The source factory intentionally creates private materials unless callers supply an immutable shared finish.

The held daylight city probe recorded all 320/320 focused samples and four image pairs at 960 × 600. Its shell session returned 143 after the completion log, so clean shutdown is unverified; this is diagnostic data, not a fully passed scenario or deployable candidate.

| View | Original → candidate calls | Original → candidate median ms | Changed pixels / max channel |
| --- | ---: | ---: | ---: |
| 0 | 25338 → 24202 | 61.845 → 61.060 | 0 / 0 |
| 1 | 25278 → 24048 | 64.734 → 63.945 | 2 / 1 |
| 2 | 25161 → 23887 | 64.569 → 53.930 | 0 / 0 |
| 3 | 25191 → 23859 | 62.882 → 60.027 | 2 / 51 |

The candidate city image for view 2 was inspected and its paired pixel comparison was identical. Timings are not uniformly improved; the large view-2 reduction needs repetition and broader checks. Native primitive support, immutable material ownership, triplanar texture coordinates, part motion, group light limits, culling, startup/memory and Windows behavior must be resolved before considering normal use.

Cache files: `static-native-lod-candidate.gd`, `static-native-lod-check.gd`, `static-native-lod-profile.gd`, `static-native-lod-day.log`, `static-native-lod-day-20261212/{paired.csv,summary.json,snapshot-*.png}`. Production remains the seven-model opt-in only.
