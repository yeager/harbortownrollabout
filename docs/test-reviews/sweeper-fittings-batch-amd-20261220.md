# Street-sweeper fitting batch isolation, AMD

**Final decision:** reject the candidate. The last, fully warm moving-sweeper follow-camera ABBA is the valid FPS comparison. Earlier incomplete imports, stalled tests and the playable-sweeper route are retained below as excluded diagnostics.

An exact `git archive 6ff0e5bf` was extracted into `/tmp/sweeper-clean` and `/tmp/sweeper-candidate`. The candidate selectively ports only the uncommitted sweeper fitting batch hunks; it does not include unrelated road/collision edits. No active files were changed. The candidate patch is `/tmp/sweeper-fittings.patch`.

The installed pinned Godot NG a1e61e917 imported the candidate with exit 0 under fresh absolute XDG paths. The `tests/street_sweeper.gd` headless scenario did not reach its first output after 2 minutes 22 seconds (0.8% CPU, zero-byte log), so it was interrupted. This is not a pass or a candidate failure. This initial run provided no structural, graphical or FPS evidence; later sections record the completed checks.

The import and route problems were addressed in the follow-ups below.

## Import completion and control comparison

The first candidate import had exited 0 but left only 473 MiB in `.godot`, versus 515 MiB in the control. Its direct scenario timed out with parse errors for unimported GLBs; that run is excluded. A second pinned import completed at 514 MiB. The exact-main control then passed `tests/street_sweeper.gd` in 8.4 seconds, and the isolated candidate passed the same test in 6.9 seconds. Both printed sweeper yielding, four wheels rolling, 22 leaves per surface, following traffic stopping/resuming, and the player clearing twelve piles with one reward. These are scenario pass times, not comparable FPS measurements. Structural and graphical checks followed.

## Structural and graphical check

A cache-only review script loaded the same exact-main game in both isolated projects. The moving street sweeper contained 13 MultiMesh nodes with 848 instances in control and 25 MultiMesh nodes with 906 instances in the candidate: the selective batch added 12 groups covering 58 fitting instances. The pinned street-sweeper scenario passed in both.

Under AMD X11/OpenGL, a held close camera captured day and night. Draw calls were 6,230/4,885 in control and 6,139/4,793 in candidate (91/92 fewer); primitives were 925,960/811,093 and 926,344/811,093. A 400x360 crop covering the sweeper was pixel-identical in both lighting modes. Full frames changed only 226 day and 143 night pixels at far-right animated foliage. PNGs are `/tmp/sweeper-visual-{clean,candidate}/{day,night}.png`, logs `/tmp/sweeper-{clean,candidate}-visual2.log`. This supports the moving model only; the playable model still needs a dedicated view.

A short pinned Station route with `--vehicle=43` selected the playable sweeper and completed 120 focused frames; its baseline traffic checksum was 4034126187. A first candidate warmup matched the checksum. Before a comparable A/B/B/A could run, copying shader caches into four fresh profiles failed with `Disk quota exceeded`, leaving incomplete profiles; the loop was stopped. No frame-time comparison is valid. The local temporary copies consumed about 2.8 GiB. A quota-safe comparison followed on the root filesystem. Linux evidence does not establish Windows performance.

## Exact-main playable-sweeper route check

After moving the two isolated projects to `/home/yeager/.cache/harbortown-sweeper-abba` to avoid `/tmp` quota pressure, four pinned 120-frame Station drives ran in A/B/B/A order with `--vehicle=43`, fixed settings, X3D affinity and fresh absolute XDG profiles. All had 0/120 unfocused frames and traffic checksum 4034126187. However, **all four runs reported exactly 13,486 median draws and 1,111,622 median primitives**. Thus this route has no structural response to the moving-sweeper batch and cannot establish its FPS effect. Frame medians were 16.06, 16.53, 16.58 and 16.62 ms; these must not be interpreted as a batch comparison. Mesa cache files remained identical to their seed, but 51 Godot shader-cache files differed in each profile. The route selected the playable sweeper; the candidate's batch hook is only on the separately moving sweeper. A follow-up needs a camera route that holds that moving sweeper in view, plus a separate audit if batching the playable model is desired. No product change or FPS claim follows.

## Moving-sweeper follow-camera ABBA

A cache-only `tools/sweeper_follow_bench.gd` camera tracked the separate moving sweeper for 180 rendered frames and sampled the last 120, under pinned a1e61e917, X11/OpenGL, fixed 60 Hz and X3D affinity. All four fresh XDG profiles were seeded with identical Mesa and Godot shader caches; both cache trees stayed byte-identical to their seeds after every run. All runs had 120/120 focus and moving-sweeper pose checksum 3627015112. The moving actor was visible throughout the captured route.

| Order | Median frame | P95 | Median draws |
| --- | ---: | ---: | ---: |
| A1 original | 16.001 ms | 17.074 ms | 6,120 |
| B1 grouped | 16.584 ms | 18.227 ms | 6,027 |
| B2 grouped | 16.636 ms | 17.543 ms | 6,028 |
| A2 original | 16.356 ms | 17.554 ms | 6,119 |

The candidate saved 91–93 draws but was slower in both adjacent comparisons. Final images were byte-identical within each mode (A1=A2, B1=B2); each cross-mode pair differed in the same 470 pixels inside a 24x25 region near the cab occupant, requiring visual diagnosis before any fidelity claim. This fixed camera experiment rejects the fitting batch as an FPS change on the AMD route. No Windows inference follows. Evidence is under `/home/yeager/.cache/harbortown-sweeper-abba/follow-abba-{a1,b1,b2,a2}.{log,png}` and the seeded profiles there. Do not promote the patch.
