# Unchanged player position: remove redundant transform propagation

Base game `038beba7dbc496f633c41d71edde696f347a94cb`, pinned Godot NG build 2 `26443087b`, AMD Linux workstation. `_drive` now assigns the carrier position only when its current global position differs from the calculated destination. It still runs contact, terrain, steering, animation, speedometer and jump logic. Moving assignments are unchanged. No engine pin or graphics default changes.

The preceding [arm-cache experiment](driver-arm-cache-ceiling-amd-20261222.md) identified this unconditional parent write as the remaining transform owner. Unlike that rejected multi-input cache, this two-line guard needs no retained state or invalidation policy.

## Mechanism and correctness

Real SceneTree observers on the default ambulance's 698 visible geometry descendants counted the following callbacks across 120 updates after ten warmups. Each pair has identical complete pose, speed, steering and jump traces.

| State | Original callbacks | Guarded callbacks |
| --- | ---: | ---: |
| Held | 83,760 | 960 |
| Moving 5.660301 m | 83,760 | 83,760 |
| Held with steering input | 83,760 | 1,140 |

The steering wheel, hands and changing front-wheel details retain their updates. The guard avoids 690 geometry notifications per stationary update; this count is not an FPS result.

Seven existing fresh-profile scenarios pass: `stationary_drive`, `mouse_steering`, `bumper_contact`, `jumps`, `profile_resume`, `snow_slide` and `low_speed_steering_release`. A seeded 240-step stock route matches player/traffic and tram traces exactly, travelling 20.375740 m with eleven city and four tram road vehicles.

The committed `player_position_callback` regression also passes from the final source. It injects a real touchdown callback that moves the carrier after the destination was calculated. The current-position comparison correctly restores the destination; a deliberately incorrect comparison against the previous pose fails. The test then explicitly enables physics interpolation, moves for six physical ticks and holds for six: carrier, model and driver transforms settle correctly. This covers the last moving update as well as late callback side effects.

## Graphical comparison and limits

The ordinary route fixture writes a route pose every frame even without `--drive`, so it cannot isolate an unchanged player. A dedicated held fixture places and faces the car once, records full-precision actual positions and rejects all subsequent displacement. It advances the live city at fixed 60 Hz with the stock camera, focus and exactly-one-completed-draw interval gates. The moving regression retains the unmodified stock fixture.

Both modes use X11/OpenGL, the local X3D affinity, 960 × 600, Performance preset, 100 m view, 75% 3D scale, 24 m sun shadows, no adaptive graphics/radio and equipment warmup. Actual rendering-thread callbacks confirm Safe versus Separate. Each process receives a fresh absolute XDG profile. Warm samples receive byte-identical complete shader seeds generated solely by this investigation; before/after cache contents must match.

Each accepted ABBA row below contains 600 focused completed-draw samples. Graphics, player and traffic traces match; decoded RGB endpoints are identical within each mode. Root visually inspected the candidate endpoint. Draw/primitives counters match within each mode.

| Mode | A1 median / P95 ms | B1 | B2 | A2 |
| --- | --- | --- | --- | --- |
| Safe | 16.3145 / 18.773 | 16.372 / 18.931 | 15.805 / 18.409 | 16.3045 / 19.555 |
| Separate | 12.556 / 14.387 | 12.454 / 13.959 | 12.3775 / 13.867 | 12.5205 / 14.293 |

Safe has no repeatable median improvement. Separate's initial ABBA improves paired medians by 0.102 and 0.143 ms and P95 by 0.428 and 0.426 ms. A subsequent reverse-order confirmation passed its first B run but rejected the following A run at step 123 because it observed two completed draws. That incomplete sequence is excluded; the wrapper's generic missing-final-renderer-line rejection obscured the underlying draw rejection, which remains explicit in the raw log.

The Safe moving pair preserves focus, graphics, full traces and endpoint RGB, but both warm runs rewrite one existing Godot shader-cache container. Those timings are excluded as fully warm results. There is no completed Separate moving confirmation. Keep this change for demonstrated redundant-work removal and correctness, without claiming a generally repeatable FPS gain. Linux evidence does not prove Windows/macOS performance.

## Provenance

Runtime candidate SHA-256: `5e63e4ca86bee904e9dc2f7de65942788ff93e7fe61835b5283e72f2d3d79fb6` for `scripts/main.gd`. Pinned engine binary SHA-256: `634b19fa0e10c9b5b45c70616bc1f9ac7cb19741391d2479644ec9637dfba252`.

Local CPU observers, positive/negative controls and logs: `/home/yeager/.cache/ht-player-position-038/`. Graphical fixtures, immutable source/engine manifests, actual commands, per-run CSV/PNG/cache manifests and comparisons: `/home/yeager/.cache/ht-player-position-hardware-038/`. Accepted held series: `series/safe-held-ph46mqkh` and `series/separate-held-87pl2eg_`; excluded moving series: `series/safe-moving-vvxn5rh3`; rejected confirmation log: `runs/separate-held-A-6xg9esdy/run.log`.

## Latest-main strict cache follow-up

A new isolated snapshot verifies all 7,242 tracked blobs against `cd991620`; A removes only the position guard, B is exact current main. The repaired cache harness preserves primary errors and checks actual shader-file contents rather than counts. CPU negative controls pass. With all three model/gameplay agents confirmed quiet, Separate held learning A/B completes; the third learning B rejects at step 157 because two draws completed instead of one. Its shader bytes were stable, but it is not a timing sample. The sequence stops immediately, preserving the rejection and accepting no ABBA/FPS conclusion. Do not repeat this series without first resolving the draw-boundary cause.

Evidence: `/home/yeager/.cache/ht-owned-shader-validation-cd991620/`, rejected `runs/separate-held-B-9bwg9icq/result.json`. This follow-up does not strengthen the previous marginal timing claim.
