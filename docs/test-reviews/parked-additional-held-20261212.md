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
