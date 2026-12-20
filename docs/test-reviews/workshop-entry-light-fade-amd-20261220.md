# Workshop entry spotlight fade diagnostic (AMD Linux, 2026-12-20)

## Decision
Reject the three-line distance-fade candidate for default/main despite a repeatable local Linux speed gain in one locked benchmark. It changes night illumination across large city areas under the GLES3 32-light cap, and that visual policy has not been approved. The active game/engine files and Git index were not touched. Linux results do not establish Windows performance.

## Light provenance and candidate
The safe-only remote spot at (38, 3.825, -37.57), camera distance ~86.34 m at bakery-route frame 60, is the workshop roller-shutter entrance spotlight built by `_add_entry_light` in committed d9671408 `scripts/main.gd` around line 11354. It is a direct child in `entrance_lights`, `spot_range=6`, and is not in `street_lights`; the 70 m street-light cull does not control it. Clean main runtime trace at frames 59–61 showed `visible=true`, `distance_fade_enabled=false`, default begin 40/length 10. Only these lines were added after `light.spot_angle = 55` in the isolated candidate:

```gdscript
light.distance_fade_enabled = true
light.distance_fade_begin = 64.0
light.distance_fade_length = 16.0
```

Runtime trace confirmed fade enabled, begin 64/length 16 at ~86.34 m. The active dirty worktree already contains these three lines, but committed d9671408 does not. This experiment used `git archive HEAD` to make isolated control/candidate snapshots; no active source was edited.

## Bakery render-thread diagnostic
Current local engine e3d2808d90, GLES3 cap32, safe/separate 120-frame rainy bakery route with airborne rain hidden and ten stills (15, 30, 45, 59, 60, 61, 75, 90, 105, 120). Four runs exited 0. Left crop x10:312/y231:386 differing RGB pixels:

| Frame | Control safe/separate | Fade safe/separate |
| --- | ---: | ---: |
| 59 | 31,841 | 31,819 |
| 60 | 35,679 | 31,804 |
| 61 | 35,712 | 31,757 |

The ~3,900-pixel frame-60/61 excess is removed. About 31,800 background pixels still differ at frame 59; this fixture was not the prior frozen-phase fixture in `gles3-light-order-amd-20261220.md`, so full parity is not established.

## Benchmark confound and corrected A/B/B/A
Initial pinned 4.8 dry-night A/B/B/A was invalid because adaptive graphics remained enabled under `--performance-settings`. A1/B1/B2 switched 3D scale 0.75→0.65 at frame 59 and kept 24 m sun shadows. A2/A3 instead switched sun shadows 24→12 m at frame 60 and kept scale 0.75, cutting ~3,800 draws and ~290,000 primitives per frame. The mandatory frame-59–61 readback stalls are a plausible timing trigger. This is a benchmark configuration confound, not a game improvement. Earlier `abba-*` and `fixed-*` directories document the failed runs; one `fixed-*` control also lost window focus.

The final pinned Godot NG a1e61e917 A/B/B/A used `--no-adaptive-graphics --scale-3d-75 --short-sun-shadows`, 100 m view, dry-night bakery drive, 120 frames, CPU affinity 0–15, fresh absolute XDG profiles. All four exited 0, remained focused 120/120, and held 0.75 scale, 24 m sun shadows, 100 m view. Median draws 9,491.5 and median primitives 1,292,735.5 in all four. A1/B1/B2 per-frame draw/primitives series matched exactly; A2 differed in only two frames by 1 draw / 64 primitives.

| Run | Median frame ms | 120-frame sum ms | P95 ms |
| --- | ---: | ---: | ---: |
| A1 control | 29.813 | 3893.546 | 33.622 |
| B1 fade | 28.428 | 3676.850 | 30.485 |
| B2 fade | 28.8015 | 3774.433 | 33.765 |
| A2 control | 29.102 | 3807.902 | 31.290 |

Paired fade−control median differences: −1.385 ms and −0.3005 ms. This supports a Linux performance gain on this route, with variable magnitude. Evidence: `recheck-{1-control,2-candidate,3-candidate,4-control}`.

## Frozen graphical policy check
Pinned 4.8 `night_occlusion.gd` fixture (copied only into isolated snapshots) froze shader time, seeded scene/traffic, and captured off/on/restored building-occlusion stages after 16 draw frames. Four control/candidate night/day runs exited 0. Added workshop views looking at the entry lamp from ~64, 72, 80 and 86 m. RGB differing pixels between control and candidate, off/on respectively:

| View | Night off/on | Day off/on |
| --- | ---: | ---: |
| Townhouses | 20,605 / 18,328 | 0 / 0 |
| Square | 170,505 / 170,505 | 0 / 0 |
| Waterfront | 80 / 80 | 0 / 0 |
| Depot | 172,791 / 172,540 | 0 / 0 |
| Workshop 64 m | 0 / 0 | 0 / 0 |
| Workshop 72 m | 0 / 0 | 0 / 0 |
| Workshop 80 m | 0 / 0 | 0 / 0 |
| Workshop 86 m | 92,412 / 92,412 | 0 / 0 |

No pop/difference appeared at the sampled 64–80 m positions. At 86 m the candidate materially changes the workshop road lighting, as expected from the fade cutoff. The square and depot changes illuminate broad ground/sidewalk areas because a different set of night lights survives the GLES3 cap; this is a visual-policy blocker. Day images match exactly. Frozen evidence: `frozen-{project,candidate}-{night,day}`. The candidate is rejected; further task/fault checks and source publication were intentionally stopped at this gate.

All evidence is cache-only under `/home/yeager/.cache/harbortown-entrance-light-1220/`. The active dirty game worktree, engine, Git index, branch, remote and release were unchanged by this experiment. No worklist line was added for a rejected product change; the parent can document this result under `docs/Arbetslista.md` if desired.
