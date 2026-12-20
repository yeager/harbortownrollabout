# Workshop entry spotlight distance fade diagnostic (AMD Linux, 2026-12-20)

## Decision
Reject the three-line candidate for default/main at present. It removes the additional frame-60/61 safe/separate lighting transient in this fixture, but safe/separate image divergence persists, and the pinned dry-night A/B/B/A workload changes between runs. There is no reliable FPS improvement. No active game/engine files, Git index, branch, remote or release were changed by this experiment.

## Provenance
The safe-only remote spot at (38, 3.825, -37.57), camera distance ~86.34 m at frame 60, is the workshop roller-shutter entrance spotlight built by `_add_entry_light` in committed `scripts/main.gd` around line 11354. It is a direct child under `/root/AxelsUtryckning`, in `entrance_lights`, with `spot_range=6`; it is not in `street_lights`. Thus `_update_street_light_render_distance` and its 70 m cutoff do not control it. Clean main runtime trace at frames 59–61 showed `visible=true`, `distance_fade_enabled=false`, default begin 40/length 10. The active dirty worktree already contains the three candidate fade lines, but committed d9671408 does not. The experiment used `git archive HEAD` of d9671408 in this cache and did not edit the active file.

## Candidate
Only these lines were inserted after `light.spot_angle = 55` and before `parent.add_child(light)` in isolated `candidate/scripts/main.gd`:

```gdscript
light.distance_fade_enabled = true
light.distance_fade_begin = 64.0
light.distance_fade_length = 16.0
```

Candidate runtime trace confirmed fade enabled with begin 64/length 16 at the same ~86.34 m distance. The renderer should exclude it beyond 80 m. This is a narrow alternative to the rejected global 32→64 cap and full-sort proposals.

## Graphical route
Current local engine build e3d2808d90, GLES3 cap32, both safe and separate render threads, 120-frame rainy bakery route with airborne rain hidden and ten stills at frames 15, 30, 45, 59, 60, 61, 75, 90, 105, 120. Four runs exited 0. Left crop x10:312/y231:386 differing RGB pixels:

| Frame | Control safe/separate | Candidate safe/separate |
| --- | ---: | ---: |
| 59 | 31,841 | 31,819 |
| 60 | 35,679 | 31,804 |
| 61 | 35,712 | 31,757 |

The ~3,900-pixel frame-60/61 excess is removed, but a ~31,800-pixel background divergence remains even at frame 59. This fixture is not equivalent to the prior frozen-phase fixture in `gles3-light-order-amd-20261220.md`, where hidden-rain 3D parity was exact. It therefore does not prove complete render-thread parity. Full still pixel differences for frame 60: 104,394 control, 100,446 candidate. Other control/candidate crop counts: frames 15 5705/6339, 30 5452/4612, 45 5346/4176, 75 29868/29846, 90 3/0, 105 1/5, 120 11/25.

## Pinned 4.8 dry-night route
Same route options, safe thread, fixed 120 frames, CPU affinity 0–15, fresh absolute XDG profiles. All five runs exited 0 and remained focused 120/120. The initial A/B/B draws matched exactly per frame; later A/A controls dropped draw calls around frame 55 although camera coordinates and occlusion-enabled flag stayed identical. The end image of A1 versus A2 differs in ~271,710 RGB pixels, confirming materially different workload. The cause of the draw drop is not established by logs; changing occlusion/visibility state is a plausible hypothesis, not a finding.

| Run | Median frame ms | 120-frame sum ms | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| A1 control | 28.461 | 3711.424 | 9488.5 | 1,292,595.5 |
| B1 fade | 27.8835 | 3620.144 | 9488.5 | 1,292,595.5 |
| B2 fade | 28.307 | 3697.596 | 9488.5 | 1,292,595.5 |
| A2 control | 28.059 | 3698.698 | 6804 | 1,004,465 |
| A3 control | 27.5735 | 3591.202 | 6804 | 1,004,465 |

No valid paired ABBA result follows from mismatched draws. A1 versus B1 end still differs by 4,117 RGB pixels; visual policy for that difference was not established. Night/day/fault/task checks were intentionally not run after the performance gate failed. Linux measurements do not establish Windows performance.

## Evidence
All paths below are cache-only under `/home/yeager/.cache/harbortown-entrance-light-1220/`: `project` and `candidate` snapshots; `control-{safe,separate}` and `candidate-{safe,separate}` route logs, CSV and ten stills; `abba-{1-control,2-candidate,3-candidate,4-control,5-control}` logs, CSV and end images. The active worktree contained pre-existing changes and was preserved.
