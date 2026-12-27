# GLES3 sky dirty-list lifetime fix, AMD Linux

The isolated pinned-source developer trace identified the two 349,524-byte exit leaks after the second direct day/night transition. The sky RID was freed while its `dirty` flag remained true. Its current radiance and raw-radiance GL textures (263/264) were released, but `_update_dirty_skys` then revisited the freed sky through `dirty_sky_list`, allocated textures 131/132, and left both live at renderer destruction. The baseline trace is in `~/.cache/harbortown-gles-owner-dev-a1e61/trace.log`.

[Godot NG main `bb1eea463c`](https://github.com/yeager/godot-ng/commit/bb1eea463c) unlinks a dirty sky before freeing its textures and RID. The matching isolated trace (`unlink.log`) shows 263/264 allocated and released, no later allocation, and no leak warnings. The list insertion path admits one entry per dirty sky; the unlink handles head and interior entries.

The patch compiled against current Godot NG source `e3d2808d90` as both a regular editor and a developer editor. On an exact archive of game main `d77e85ef`, the regular editor passed `weather_transition` and the graphical six-stop `bus_route` scenario. The exact current-source developer editor (SHA-256 `28a5da29016e85774395ec41e01cb61fb812313fa8da0fb1743dd00fad5adb37`) completed the same second-transition fixture with no sky leak warnings; its log is `~/.cache/harbortown-sky-e3-dev-check/run.log`. Baseline and fixed day/night captures from the isolated pinned-source experiment were visually intact but not pixel-identical because the scene and build timing differed. This is a texture-lifetime fix, not an FPS result.

The game remains pinned to Godot NG `a1e61e917` and its matching templates. Thus the published game build does **not** contain this engine fix. A future pin change still needs matching cross-platform builds and native checks; Windows and macOS behavior is untested here. No game release was made.

## Pinned engine replay on 27 December

Game baseline 02e08965 uses Godot NG 26443087b. The engine revision includes bb1eea463c and the unlink still precedes _free_sky_data in drivers/gles3/rasterizer_scene_gles3.cpp.

Use tools/run_godot_scenario.py with fresh XDG paths and a 960×600 Xvfb screen, Mesa 26.2.4 llvmpipe and OpenGL Compatibility. Run tests/warehouse_loading.gd once normally and once with `-- --rapid-light-changes` after the script path. This second case leaves the day/night/day changes and time restoration without intervening force_draw calls, retaining all dock, cargo and delivery assertions. Both runs passed without texture errors. Default graphical runs still submit each light state.

The strict graphical bus_route run also exited cleanly after six stops, three fares and 1.89 m opposing bus clearance. All three logs contained X11 input method and V-Sync warnings. None reported leaked textures or context loss.

### Separate hardware failure

The earlier 15:12:40 local kernel log on 27 December identifies Godot PID 2995608 on the only render device (AMD Granite Ridge) during warehouse_loading. The gfx_0.0.0 ring timed out and reset successfully. The process log records a lost OpenGL context and abort. The device dump had expired at review time. This does not establish a link to sky lifetime or a specific cause. Keep hardware timing open. No repeat of that GPU workload was attempted in this replay.
