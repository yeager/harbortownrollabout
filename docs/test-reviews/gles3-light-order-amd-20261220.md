# GLES3 frame-60 cap32 light selection diagnostic (AMD Linux, 2026-12-20)

All experiments are cache-only. Active game and engine files, pin, Git history and remote were not changed. Engine source is a detached e3d2808d90 worktree; the game fixtures are isolated snapshots. `global-ranked-candidate.patch` is diagnostic only and is **rejected** as a product change.

## Actual input and truncation

In the rainy bakery route at frame 59, safe and separate rendering both submitted 51 global lights and selected the same 32 spot lights. At frame 60 (camera approximately x=-38.393, y=5.98, z=2.602), safe submitted 52 and separate 51. The additional safe-only light was remote street spotlight RID 352646879772855 at (38, 3.825, -37.57), input index 26, accepted before the global 32 spot cap. Gate spotlight RID 79078937853961 at (-21.81, 2.694, -6.742) occurred in both inputs (safe index 48, separate index 47). It was dropped by safe's first-32 cap and accepted by separate. The gate light ranked sixth by camera distance in both full inputs; the remote safe-only street light ranked 50th of 52. This directly explains the left sidewalk transient. The global list alone is sufficient for this attribution; no per-mesh cap alteration was tested. Trace logs: `input-safe/run.log` and `input-separate/run.log`.

## Cache-only ranking prototype

The patch sorts positional light inputs by type, camera distance and RID before the existing per-type cap; directional lights retain original order. Two LocalVectors are reserved once per `_setup_lights` call; there is no per-light allocation. Only the global GLES3 path changes. The signed-loop warning was fixed and the isolated editor rebuilt cleanly. `global-ranked-candidate.patch` holds the final patch, not applied to the active engine.

With the ranking candidate at cap32, both modes accepted the gate light at frame 60. Safe/separate ten rainy route stills at frames 15, 30, 45, 59, 60, 61, 75, 90, 105, 120 differed by 2,252–4,767 ordinary rendered-rain pixels; frame 60 dropped from the baseline 19,546 pixels to 2,707, including left sidewalk crop x10–311,y231–385 from 16,910 to 64. In a separate pair with airborne rain rendering hidden, all ten 3D images matched exactly; only 0–2 HUD pixels differed in each still. Thus the residual in this fixture is rendered rain, with the global light transient removed. Both 120-frame runs exited successfully.

## Dry-night safe-thread A/B/B/A

Identical 120-frame bakery route on AMD Linux, e3d2808d90 control A and ranking candidate B, fixed 60 simulation FPS, fresh profiles, CPU affinity 0–15. All runs exited 0, remained focused 120/120, had median 9,582 draw calls and 1,293,599 primitives. End 3D images matched exactly (6–8 HUD pixels varied).

| Run | Median frame ms | P95 ms | 120-frame sum ms |
| --- | ---: | ---: | ---: |
| A1 control | 29.372 | 31.489 | 3510.935 |
| B1 ranked | 29.726 | 32.682 | 3567.800 |
| B2 ranked | 30.478 | 32.630 | 3673.120 |
| A2 control | 28.9295 | 31.798 | 3495.698 |

Paired B−A median costs were +0.354 and +1.5485 ms. This candidate offers no FPS gain and shows a meaningful regression in this route. The measurements establish Linux behavior only; they do not prove Windows performance.

## Frozen graphical checks

The same cap32 fixture and engine pair captured four static views with building occlusion off/on/restored at night and daylight. Draw counts matched in each corresponding view. All eight daylight off/on images were pixel identical. Night off image differences (RGB pixels) were: townhouses 35,425, square 1,927, waterfront 40, depot 1,224; night on differences: 35,428 / 2,018 / 74 / 1,224. I inspected the townhouse pair: the candidate visibly brightens ground in front of the gate. This is a material visual change versus existing cap32 lighting, though it repairs the safe/separate discrepancy.

## Decision and next step

Reject this full-sort global candidate because it slows the tested route and changes night lighting broadly. Preserve the light-ID trace as diagnosis. Any future attempt should reduce selection cost and define an explicit visual policy before changing default behavior; benchmark and inspect it again. The engine pin and game default remain unchanged. No Windows claim, release, branch, PR, issue or push follows from this experiment.

Evidence directories: `input-{safe,separate}`, `ranked-{safe,separate}`, `hidden-{safe,separate}`, `dry-{a1,b1,b2,a2}`, `frozen-{base,rank}-{night,day}` under this report's directory.
