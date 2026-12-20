# Isolated draw/swap callback counters, AMD, 2026-12-20

A cache-only Godot NG `bb1eea463c` build counted render `_draw` entry/exit, X11 `glXSwapBuffers` returns, and deferred `frame_post_draw` callbacks with atomic counters. The active engine and game trees were not edited. This probe uses no viewport readback or per-frame logging. The established archived reliability fixture at `/home/yeager/.cache/thread-main-037/game/tools/station_draw_reliability_cache.gd` ran dry-night Station driving in X11/OpenGL Compatibility, 960×600, fixed 60 Hz simulation, 120 frames, Performance settings, 100 m view, 0.75 scale, no adaptive graphics or radio, CPU 0–15, and fresh absolute XDG profiles. All five runs exited zero, retained focus 120/120, and matched trajectory checksum `1298381367`.

| Mode/run | At callback 120: draw begin/end | X11 swaps | After bounded callback drain |
|---|---:|---:|---|
| Safe | 120/120 | 121 | Not sampled |
| Separate 1 | 121/120 | 121 | Not sampled |
| Separate 2–4 | 121/120 each | 121 each | 180 callbacks, 180 draw begins/ends, 181 swaps each |

The extra swap is a startup swap outside the counted route draws. Separate mode had one render draw in flight when callback 120 ran, then caught up. This proves that callback timing can lag successful draw/swap calls in this fixture. It does **not** reproduce the older rejected frame-1/frame-66 checks, prove scene-content identity or physical monitor presentation, or justify enabling separate rendering. The X11 compositor may present differently from the calls observed here. Shader caches were not frozen or byte-compared, so frame times are not an FPS A/B. The rain phase gate is unchanged. Logs and CSVs are in `/home/yeager/.cache/harbortown-swap-probe/{safe,separate,repeat1,repeat2,repeat3}/`.
