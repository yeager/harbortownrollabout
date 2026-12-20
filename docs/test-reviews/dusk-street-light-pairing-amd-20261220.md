# Dusk frame 18 residual attribution, AMD, 2026-12-20

All edits and probes were confined to this cache directory. Active game/engine files were untouched. Product engine pin: Godot NG a1e61e917. Diagnostic engine e3d2808d90 had cache-only cull timers and cannot itself establish product performance. The route used the existing focused 120-frame X3D sunset fixture, gl_compatibility, fixed 60 fps, view 100 m, scale 75%, warm shader cache, and identical traffic trajectory 1298381367. These Linux results make no Windows claim.

## Cause

The game crosses darkness .05 at route frame 18, making 222 street SpotLight3D instances visible before its 70 m cull pass. In the diagnostic renderer, `update_dirty_instances()` expanded from about 4.1 ms in frame 17 to 17.822 ms in frame 18, with 8,734 dirty instances. Of those, 222 lights consumed 13.499 ms of instance update work; 8,463 meshes consumed 4.106 ms. The frame-18 cost is in light/mesh update and pairing before `_render_scene`, not shader-file I/O (zero draw-thread cache writes in the warm route). Exact game path: `scripts/main.gd` first-night loop and later `_update_street_light_render_distance`.

## Cache-only prototypes

- First-threshold prefilter kept >70 m lights hidden before activation: 222 dirty lights became 81, yet light time stayed 13.761 ms; frame 18 only moved 42.478→40.121 ms in diagnostic engine. End image byte-identical.
- Gradual zero-energy activation over frames 9–17 moved pinned frame 18 from 40.633/38.908 to 20.934/21.326 ms. But frames 9–18 total rose from 175.491/167.639 to 184.684/200.226 ms; route median result had opposite signs in two ABBA pairs. Day/dusk stills changed only 6–9 HUD pixels at x393, y579–587; all 3D pixels matched. Rejected as redistribution.
- Splash prearm kept nearby zero-energy street lights visible from loading to dusk. Pinned controls frame 18: 40.633, 38.908, 42.195 ms; splash prearm: 22.846, 20.822 ms. Frames 9–18 sums controls 175.49, 167.64, 175.42 ms; candidate 154.14, 154.15 ms. Final image SHA256 was identical across runs; frame18 draw calls 8,953 in all runs. But frames 1–8 daylight median rose from 13.13/13.49/13.42 to 15.55/14.96 ms, a persistent ~1.5–2 ms regression. Frames 30–120 median was mixed: 17.30 control versus 17.17/17.96 candidate. Real splash ran 600 frames, exited 0 with no errors; benchmark final image matched. Startup time mode may be night and camera location may differ from later route. Rejected as default due daytime overhead and limited coverage.
- Hiding zero-energy lights after prearm yielded frame18 29.527 ms, so hiding loses part of the warm pairing benefit. Day frames1–8 median was still 16.03 ms in that trial.

Evidence: `route4.log`, `frames4.csv`, `frames_prearm.csv`, `pinned_a1/frames.csv`, `pinned_b1/frames.csv`, `pinned_b2/frames.csv`, `pinned_a2/frames.csv`, `profile_splasharm2/frames.csv`, `profile_splash_b3/frames.csv`, `profile_splash_a4/frames.csv`, `profile_splash_hide/frames.csv`, `profile_splash_startup/startup.log`, and corresponding `end.png` files under this directory. No candidate was copied into active game or engine files.
