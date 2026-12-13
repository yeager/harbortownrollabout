# GLES submission probes — 2026-12-13

These cache-only engine probes change no rendering decisions. The resulting game change disables the existing depth-prepass setting; no shadow/light batching or engine optimization was adopted. Nothing was published. Raw scripts, source backups, logs and JSON summaries are under `/home/yeager/.cache/harbortown-tests/ng-focus-hv2nqkth/pairedmodels`.

## Shadow submissions

The bounded probe completed a 480-frame, fully focused drive covering 52.632528 m with fixed 130 m range and 0.75 render scale, no adaptive changes. Fourteen retained reporting windows cover 896 shadow passes and 1,350,635 submissions. Strictly eligible submissions: 1,324,479. Reordering only inside uninterrupted eligible runs, groups of at least four could theoretically remove 205,407 submissions (15.21% of shadow submissions). Unrestricted grouping overstates this opportunity. No actual grouping, reordered rendering or GPU instancing was implemented.

The existing shadow draw loop accumulated 877,688 CPU microseconds across those passes, excluding the diagnostic scan and outer pass setup. Instrumentation and driver waits prevent treating this as pristine baseline cost or an FPS forecast. A focus-helper startup assertion occurred, but the actual scenario passed all 480 focus checks. Summary: `shadow-submission-bounded-20261213-summary.json`.

## Light uniform requests

A separate 480-frame focused drive passed the same route/settings checks. Thirty-four retained windows contain 2,228,224 light-state blocks. 6,079,996 of 6,684,672 count-uniform requests repeated the preceding state; however, only 459,427 count locations were active. The compiler eliminates most of these uniforms. Index-array requests: 459,728; repeated active requests: 348,842.

The original count/index upload block accumulated 211,927 CPU microseconds, approximately 0.095 microseconds per block. Timing resolution, diagnostic overhead and asynchronous driver execution limit interpretation. No uploads were skipped. High request redundancy alone does not demonstrate a worthwhile frame-time improvement. Summary: `light-uniform-20261213-summary.json`.

## Depth prepass investigation

The existing GLES setting defaults to enabled. Three frozen city views with the setting enabled/disabled produced byte-identical RGBA images. Reported draw counts also matched, but source inspection confirms that Godot deliberately excludes depth-pass draw commands from these counters. Those equal counters do not prove equal rendering work.

An opt-in cache-only logger now confirms effective state: configured=1/stencil=0/effective=1, versus configured=0/stencil=0/effective=0. The logger times the actual depth draw loop; it changes no rendering behavior. The diagnostic build completed successfully. Initial isolated-display runs failed because the current user's `/tmp` quota prevented Xwayland lock writes; those attempts are invalid. The replacement uses the existing display and isolated scenario user profiles. Both native graphical scenarios completed successfully (session 56817, exit 0); all three additional on/off RGBA pairs match exactly. The on case logged depth draw work, while the off case logged no depth passes. These instrumented timings are not a performance comparison. The first uninstrumented drive attempt on the desktop display failed its baseline window/lighting guard before collecting samples; it is excluded. The completed uninstrumented comparison below used the restored isolated Xwayland display and preserved baseline binary. Windows/RTX4060 performance remains unverified.


### Completed Compatibility drive and broader images

Session 48995 exited 0. All four 1,200-frame runs passed their scenario checks: 4,800 focused samples, 102.257859 m and 1,074 moving frames per run, identical frame/X/camera-X sequence, fixed 130 m range/0.75 scale, no adaptive changes, saved preferences preserved. Order: on, off, off, on. Preserved baseline engine, all diagnostic probes off.

| Run | Depth prepass | Median frame ms | P95 frame ms | Median render CPU ms | Median GPU ms |
| --- | --- | ---: | ---: | ---: | ---: |
| A1 | on | 56.149 | 72.356 | 20.229 | 26.0535 |
| B1 | off | 50.350 | 63.543 | 14.534 | 20.7165 |
| B2 | off | 45.1495 | 61.822 | 12.9055 | 17.516 |
| A2 | on | 52.097 | 66.934 | 18.840 | 22.3825 |

Both off runs have lower median frame time and renderer CPU/GPU timing than either on run. The balanced mean of run medians improves from 54.123 to 47.74975 ms (11.77% shorter). This is local Linux/AMD debug-template evidence, not a Windows/RTX4060 performance guarantee. Other host build jobs and 15–22% sampled I/O wait were present, so the exact percentage remains provisional. Renderer measurements overlap and must not be added. Summary: `depth-prepass-drive-isolated-20261213-summary.json`.

Session 77701 exited 0. Eight additional frozen day/night pairs (city, mobile crane, boats/water, ambulance/windows) match exactly in all RGBA bytes; all 16 inventory files/images were generated successfully. The boat night view was inspected visually. Together with the original three views and diagnostic repeat, the tested Compatibility views preserve the image while avoiding real depth submissions.

Forward+ also reads this setting. Session 90579 exited 0 and all eight Forward+ day/night RGBA pairs match exactly, recorded in `depth-prepass-forward-20261213-summary.json`. This verifies the tested pictures, not Forward+ performance.

The project now sets `rendering/driver/depth_prepass/enable=false` in both working copies. README documents the measured scope and how to restore the prepass through an existing `override.cfg` without discarding other settings. Installed Godot 4.8 graphics-quality scenario passed (97425, exit 0), covering renderer filtering, persistence, reset and graphics controls. Direct graphical integration of the real updated project (no project wrapper) completed all eight views (28397, exit 0); the script asserts the effective setting is false and all eight RGBA images match the original prepass-on baseline exactly. Diagnostic engine source was archived and restored exactly; the installed engine was not changed. Windows validation remains outstanding.
