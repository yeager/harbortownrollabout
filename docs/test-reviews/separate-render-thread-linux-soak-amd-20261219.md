# Separate render-thread Linux stability soak

An isolated editor built from exact Godot NG `490fb26fa3127d410965fcfd077d84f1aca2ade1` ran on a clean `git archive` game snapshot `2b97b472`. The active engine and the game's pinned `a1e61e917` editor/templates remained unchanged.

A cache-only extension of `tests/render_thread_atlas.gd` exercised 1,200 text-atlas steps and 1,862 drawn frames in X11/OpenGL Compatibility separate-thread mode. It exited 0 with no unfocused frames, script/runtime errors or visible atlas corruption in the final glyph image. The only warning was the engine's existing separate-thread experimental warning. Evidence: `~/.cache/harbortown-rt-sync-490/atlas-soak-1200.{log,png}`.

A separate actual bakery-to-bridge city route ran 600 frames in evening rain with all 11 traffic actors moving. It exited 0 with 600 CSV records, 0 unfocused frames and no script/runtime errors; the final 960×600 image shows intact wet road, bridge, traffic and HUD. The experimental warning remained. Player checksum was `3378601536` and traffic trajectory checksum `3741569840`. Median frame time was 24.84 ms, P95 47.01 ms and maximum 285.38 ms over this longer route. These timings are not paired with a safe-thread control and therefore do not demonstrate an FPS gain. The slower part of the longer route also limits generalization from earlier 120-frame ABBA runs. Evidence: `~/.cache/harbortown-rt-sync-490/city-soak/{run.log,frames.csv,end.png}`.

Both checks are Linux stability evidence for this isolated engine revision. They do not verify Windows/macOS behavior, full platform packaging or rain-particle parity, and do not justify changing the game engine pin.
