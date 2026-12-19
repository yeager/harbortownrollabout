# Live-rain parity screen for the separate render thread

This Linux-only check used a clean `git archive` of pushed game main `9878e0aa` in `~/.cache/harbortown-rain-live-987/game` and the isolated Godot NG `490fb26fa3127d410965fcfd077d84f1aca2ade1` editor (binary SHA-256 `f5912af0dfcf8c6d0424c3d7d983e6cb7f6cf6f01c0c5f3191ad9f13066cf302`). The active engine, game and pin were untouched. Cache-only changes assigned the rain/snow `GPUParticles3D` emitters a fixed seed (`1234567`) before their first emission and replaced the two foliage-wind `TIME` terms with zero. A minimal profiler change captured 960×600 images every 15th frame of the 120-frame evening-rain bakery drive. Safe and separate modes used the same route/settings, CPUs `0-7,16-23`, X11/OpenGL Compatibility and separate fresh XDG profiles seeded with the same shader cache.

The first live pair exited 0 with matching player and traffic checksums, but the clean-main profiler did not implement the older worktree's `--route-stills` option; it produced only final images and is excluded from the intermediate-image comparison. After adding only capture to the cache profiler, a second pair completed 120/120 focused frames in both modes, matching player path checksum `2959828472`, traffic trajectory checksum `3535524723` and endpoint. Rain was emitting and visible in both. The fixed seed alone did **not** make its continuously moving frames pixel-identical:

| Route frame | Visible-rain safe/separate changed pixels | Rain-hidden safe/separate changed pixels |
| ---: | ---: | ---: |
| 15 | 2,052 | 0 |
| 30 | 3,639 | 0 |
| 45 | 5,050 | 0 |
| 60 | 19,543 | 16,851 |
| 75 | 2,308 | 0 |
| 90 | 2,916 | 0 |
| 105 | 2,757 | 0 |
| 120 | 2,336 | 0 |

The rain-hidden comparison was a third matched focused pair with the same seed and frozen foliage shader, but `--hide-rain-particles` from scene setup. Seven of eight hidden-rain images were pixel-identical across render modes. Thus their visible-rain differences are attributable to differing live particle phase or scheduling at those samples, despite the identical random seed and gameplay checksums. The seed fixes the particle sequence, not the exact renderer/simulation phase under different threading. The frame-60 hidden-rain difference is a separate transient: 16,851 pixels in a left-side station/sidewalk area (X 10–310, Y 231–384), apparently involving a lit scene object or spotlight. This check does not establish its cause or whether it is a one-frame capture/occlusion effect. The full images remained visually intact.

The earlier [restarted-and-frozen endpoint check](separate-render-thread-rain-phase-amd-20261220.md) showed an identical 2,375-pixel rain contribution in both modes at one controlled phase. These results are consistent: deterministic restart plus freeze can align one rain state, while continuous rendering does not maintain pixel-exact parity under the current capture method. The separate mode still prints the explicit experimental warning. Capturing PNGs during the route perturbs frame times, so none of these runs is an FPS comparison. This Linux screen does not clear Windows/macOS platform, rain parity or motor-pin gates; no product change followed.

Private evidence: `~/.cache/harbortown-rain-live-987/{import.log,run_live.py,run_live2.py,run_live3.py,safe2,separate2,safe3,separate3}/`. Each accepted run has `run.log`, `frames.csv`, `end-route-015.png` through `end-route-120.png` and `end.png`. `frame60-hidden-diff.png` amplifies the transient hidden-rain difference. The first pair's `safe/` and `separate/` final images are retained only as an excluded, endpoint-only screen.
