# Traffic body merge on two driving routes — 2026-12-14

Godot NG 4.8 stable1, OpenGL Compatibility, local Radeon Renoir. All runs used dry daylight, 960 × 600, 75% 3D scale, 130 m view, 24 m sun-shadow range, 22 building occluders, no adaptive graphics, and 120/120 focused frames. The existing benchmark-only `--batch-traffic --traffic-lod` candidate merges fixed opaque bodywork while leaving 36 rotating wheels, occupants and four moving cyclist pedals separate. No game model or default changed.

| Route / run | Frame median / p95 ms | Draw-call median | Primitive median |
| --- | ---: | ---: | ---: |
| Station baseline | 48.57 / 54.40 | 13,871 | 1,550,638 |
| Station merged | 48.86 / 55.57 | 13,860 | 1,550,638 |
| Bakery baseline | 57.89 / 72.66 | 14,718 | 3,373,117 |
| Bakery merged | 49.26 / 55.70 | 14,510 | 3,367,005 |
| Bakery baseline repeat | 51.83 / 60.60 | 14,718 | 3,373,117 |

Each route preserved its player-path and traffic-trajectory checksums between variants; all 11 traffic actors moved. The station candidate saved only 11 calls and did not improve frame time. At the bakery, the candidate saved 208 calls and 6,112 primitives; its median was 8.63 ms below the first baseline but only 2.57 ms below the baseline repeat. The repeat recorded an unexplained 30.96-second host stall, making its tail statistics unusable. The process-to-process timing spread prevents a reliable FPS claim from these runs. The candidate's final station image was inspected and shows a normal road scene, but it does not establish close-up material or night-light fidelity for all traffic models.

A separate station experiment that suppressed distant traffic shadows did not change median draw calls or primitives with the sun-shadow range already at 24 m. Its median worsened to 53.83 ms versus 48.57 ms in the independent baseline; the extra per-frame toggle work and host variation both remain possible. This is not a suitable default change.

Next, validate the traffic merge in a same-process paired bakery view and compare representative vehicle images, animation, lights and night materials before considering activation. Windows RTX 4060 performance remains unmeasured. The station baseline CSV is in `~/.cache/harbortown-tests/goal-perf-20261214/player-cost/`; the new candidate, shadow and bakery CSVs are in `~/.cache/harbortown-tests/goal-perf-20261214/traffic-cabin/`. Each run had fresh user data.

## Frozen bakery pair in one process

A cache-only diagnostic held the bakery camera and game state fixed while alternating original and merged traffic bodywork in four 80-sample blocks: original / merged / merged / original. The first run was invalid: its toggle accidentally hid all 3,831 original traffic parts in merged blocks, including parts the merge did not replace. It was discarded. The corrected run toggled only the 1,810 eligible fixed parts replaced by nine merged meshes. Occupants, lights, wheels and cyclist motion stayed separate and visible. All 320 corrected frames retained focus. The fixed view contained a nearby ambulance and distant traffic.

| Block | Median frame ms | Median CPU / GPU render ms | Draw calls | Primitives |
| --- | ---: | ---: | ---: | ---: |
| Original 1 | 23.560 | 20.757 / 18.958 | 10,691 | 1,589,928 |
| Merged 1 | 22.765 | 19.742 / 18.418 | 9,986 | 1,554,234 |
| Merged 2 | 22.474 | 19.266 / 18.308 | 9,986 | 1,554,234 |
| Original 2 | 23.220 | 19.979 / 19.200 | 10,691 | 1,589,928 |

The corrected paired view saves 705 draw calls and 35,694 primitives, with 0.455–1.086 ms lower median frame time in the merged blocks than the two original blocks. The two inspected images differ in 679 pixels, confined to `(902,187)–(959,217)` where distant traffic appears; the nearby ambulance and surrounding city look unchanged. This is a material/LOD fidelity difference, not a pixel match. The held scene does not prove a normal-driving FPS gain or validate night lights, close-ups and all vehicle types.

Both early diagnostic runs printed their complete 320-sample summaries, but the Godot processes remained active for several minutes during shutdown. Both were terminated by their owned process groups with exit code 143. The corrected process occupied about 4 GB of resident memory while lingering. These were completed captures but not clean test passes; the harness issues and clean repetition are described below. The cache-only diagnostic and early corrected CSV/PNG evidence are under `~/.cache/harbortown-tests/traffic-paired-bakery-20261214.gd` and `~/.cache/harbortown-tests/goal-perf-20261214/traffic-paired-corrected/`.

## Clean final repetition

The diagnostic's exit issue was in its harness: it left `Engine.time_scale` at zero before calling the game's quit routine, whose timer uses scaled time. Restoring time scale allowed shutdown. A subsequent run still logged resource leaks because the harness instantiated an extra `SceneTree` to borrow the benchmark merge method. Copying that method into the cache-only harness removed the extra tree. The final run exited with code 0, no logged errors and 320/320 focused samples. This does not identify a production engine leak.

| Block | Median frame ms | Median CPU / GPU render ms | Draw calls | Primitives |
| --- | ---: | ---: | ---: | ---: |
| Original 1 | 24.783 | 21.817 / 19.411 | 10,691 | 1,589,928 |
| Merged 1 | 22.865 | 19.891 / 19.259 | 9,986 | 1,554,234 |
| Merged 2 | 22.790 | 19.781 / 18.742 | 9,986 | 1,554,234 |
| Original 2 | 24.227 | 21.158 / 19.709 | 10,691 | 1,589,928 |

The final repeat preserves the 705-call / 35,694-primitive reduction. The two merged medians are 1.362–1.993 ms below the two original medians. The same 679-pixel distant-traffic difference remains at `(902,187)–(959,217)`. This is a credible held-view improvement with an observed fidelity difference; normal-driving benefit and a clean visual review across traffic types/night remain open. Final CSV and PNGs are in `~/.cache/harbortown-tests/goal-perf-20261214/traffic-paired-final/`.

## Detail-level fidelity check

The same corrected, cache-only paired harness was repeated twice with only the merged replica's `lod_bias` changed from 0.25 to 1.0, then 10.0. Each run exited cleanly with 320/320 focused frames. Baseline calls/primitives stayed at 10,691 / 1,589,928 in all three runs; merged calls stayed at 9,986. Pixel differences against the same-process original block remained confined to distant traffic at the right image edge.

| Merged LOD bias | Changed pixels in first image pair | Merged median primitives | Original block medians ms | Merged block medians ms |
| --- | ---: | ---: | ---: | ---: |
| 0.25 | 679 | 1,554,234 | 24.783 / 24.227 | 22.865 / 22.790 |
| 1.0 | 305 | 1,563,572 | 27.215 / 28.618 | 27.217 / 26.764 |
| 10.0 | 454 | 1,628,848 | 21.054 / 20.672 | 19.524 / 19.965 |

Bias 1.0 minimizes the image difference in this view but does not eliminate it. Bias 10.0 adds more primitives than the original and also fails to match pixels. Whole-process frame medians vary substantially across these sequential trials, so the table is a fidelity/cost check rather than a reliable ranking of frame-time gains. The game's traffic models and benchmark default remain unchanged. Evidence is under `~/.cache/harbortown-tests/goal-perf-20261214/traffic-paired-{final,lod1,lod10}/`.
