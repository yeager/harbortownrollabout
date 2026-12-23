# Current-main Bakery stall, AMD Linux

Pinned Godot NG build2 `26443087b` ran the current `main` game at commit `dd5b87b9` on this AMD desktop. Two focused 240-frame Bakery drives used the existing no-warning-lights route, OpenGL Compatibility, Separate rendering, Performance settings, 100 m view, 24 m sun-shadow range, 75% 3D scale and fixed 60 Hz simulation. The runs used fresh absolute XDG profiles and `tools/benchmark_memory_guard.py`. Memory pressure stayed at zero; CPU pressure was zero before the first run and 0.23% after the second. X11 focus was confirmed and all 240 frames in each run recorded `window_focused=1`.

The exact command, substituting `2` or `3` for `N`, was:

```sh
mkdir -p /home/yeager/.cache/ht-current-baseline-20261224/{dataN,configN,cacheN}
python3 tools/benchmark_memory_guard.py -- env \
  XDG_DATA_HOME=/home/yeager/.cache/ht-current-baseline-20261224/dataN \
  XDG_CONFIG_HOME=/home/yeager/.cache/ht-current-baseline-20261224/configN \
  XDG_CACHE_HOME=/home/yeager/.cache/ht-current-baseline-20261224/cacheN \
  godot-4.8 --rendering-method gl_compatibility --render-thread separate \
  --fixed-fps 60 --path . --script res://tools/station_frame_times.gd -- \
  --bakery --drive --dry-night --performance-settings --no-adaptive-graphics \
  --view-100 --short-sun-shadows --scale-3d-75 --frames=240 \
  --min-drive-progress=20 --require-focus --no-radio \
  --csv=/home/yeager/.cache/ht-current-baseline-20261224/baselineN.csv
```

For the first accepted run, `xwininfo -root -tree` identified the Godot X11 window; `XSetInputFocus` selected it before sampling and `xprop -root _NET_ACTIVE_WINDOW` confirmed that selection. The second run inherited focus. The `--require-focus` gate rejected the earlier unfocused run.

Both CSVs have byte-equal non-timing rows, including player route, traffic, draw calls, primitives, graphics settings and focus. Both reached 29.000 m displacement and ended at world x/z `-6.884 / 2.716`, with median 6,956 draws. The medians were 20.094 and 20.0065 ms, and the 95th order statistics were 55.228 and 54.746 ms. Frame 152 took **326.814 and 343.505 ms** despite game-update time near 6 ms. These are repeatable stalls, not a measured improvement. The first attempted baseline had no focused frames and is excluded.

## Boat visibility control

A private copy of the benchmark under `/home/yeager/.cache/ht-bakery-current-drive-20261223/` hid the imported `motorboat` root before warmup, keeping the original process-frame clock. Unlike the two baseline runs above, this A1/B/A2 series used `--render-times` throughout, which enables viewport timing samples and can perturb frame timing. Its three guarded runs each completed 240 focused frames with the same route, graphics settings and traffic checksums. The B view changed frame-152 draws from 6,546 to 6,662 and primitives from 958,898 to 994,866; hiding the root therefore affected the rendered scene, with other geometry likely exposed by occlusion. Frame-152 times were **334.682 / 334.238 / 333.282 ms**, within this series' control drift. The motorboat root is not the sole cause of the stall under this protocol. The B image differs, and the series cannot be compared directly with the no-`--render-times` baseline for an FPS claim.

An initial private attempt hid `game.launch`, but it produced no draw or primitive change, so it was rejected as an isolation. `game.parked_launch` was empty on this route. No canonical game or engine runtime source changed. The private control scripts, CSVs and logs remain in the local cache; the current engine pin and graphics defaults remain unchanged. Next attribution needs a per-frame render-thread/driver trace that preserves this timing pattern, followed by a targeted change and matched route/image comparisons. Linux measurements do not establish Windows performance.

## Product-binary visual profiler capture

A later private remote-debugger A1/B/A2 series under `/home/yeager/.cache/ht-current-visual-20261223/series-20261223T185438Z/` used the pinned product binary and the same 240-frame drive without `--render-times`. Each CSV has 240 focused rows and matching route/graphics settings; frame 152 remained slow at 317.185 / 320.899 / 320.822 ms. Profiling perturbed the B run's render counts on every row (frame 152: 6,546/958,898 draws/primitives in each control versus 6,662/994,866 in B), so this is not a graphics-parity FPS comparison. The B client received 30 per-frame visual profiles while profiling was enabled between route markers 135 and 165. One engine render frame, 219, took 319.919 ms CPU and 323.708 ms GPU; the cumulative CPU timestamps span 305.297 ms between `Render Opaque Pass` and `Render Sky`, whereas nearby frames span about 3–5 ms there. The stall therefore appears in the opaque-pass interval under this diagnostic protocol. The trace does not yet prove exact route-frame-to-render-frame alignment or which opaque draw, GL call, driver wait or GPU operation owns that interval. A first client packet format was rejected and captured no frames; only the corrected three-field debugger packet series is used here. No targeted runtime change follows yet.
