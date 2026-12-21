# Linux default separate render thread: isolated verification

Source: game `d91768445e4bb4ff6b81ce973f6f5efce7bf991f` (`git archive HEAD`), both copies identical except candidate `[rendering]` adds `driver/threads/thread_model=1` and `driver/threads/thread_model.linux=2` (plus explanatory comment). Engine: locked local `godot-4.8`, build2 `26443087b`. Linux AMD, X11 OpenGL compatibility. No `--render-thread` argument. Dedicated absolute XDG profiles and warmed per-variant shader caches. Route: `tools/station_frame_times.gd --bakery --drive --frames=120 --performance-settings --view-100 --scale-3d-75 --short-sun-shadows --no-adaptive-graphics --warm-equipment --no-radio --require-focus`; fixed FPS 60. CPU affinity 0-7,16-23. Initial A0 and B0 runs warmed the caches and were excluded.

| Order | Variant | Median frame ms | p95 frame ms | Render thread | End PNG SHA256 prefix |
|---|---|---:|---:|---|---|
| A1 | current safe default | 19.926 | 24.895 | separate false | 42b4f2deb8c2 |
| B1 | Linux override | 13.884 | 16.649 | separate true | 42b4f2deb8c2 |
| B2 | Linux override | 16.650 | 20.299 | separate true | 42b4f2deb8c2 |
| A2 | current safe default | 21.716 | 27.073 | separate false | 42b4f2deb8c2 |

Both paired median gains were 6.042 and 5.066 ms (mean 5.554 ms). Every run retained focus for all 120 frames and ended at (-19.560, 2.672). End captures are byte-identical across variants; visual inspection found no rendering difference. Linux only; this does not verify Windows or macOS FPS.

A separate 120-frame no-CLI candidate `--dry-night --drive` smoke run logged `separate true`, kept focus, had median/p95 frame time 10.522/14.018 ms, and produced a visually normal nighttime capture. No `ERROR` or `SCRIPT ERROR` in its log. This is a safety smoke test, not a nighttime performance comparison.

Logs, CSVs, and captures: `/home/yeager/.cache/thread-default-check/runs/`.
