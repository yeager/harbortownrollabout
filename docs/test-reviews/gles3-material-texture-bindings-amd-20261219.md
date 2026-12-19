# GLES3 material texture bindings on AMD · 19 December 2026

An isolated diagnostic in the local Godot NG GLES3 renderer counted texture binds made by `bind_uniforms_generic`. After activating each texture unit, it queried that unit's actual OpenGL binding for the relevant target before the existing `glBindTexture` call. It left the bind, texture filter and repeat updates, and render-target frame marking intact. The diagnostic was removed and the ordinary editor rebuilt; the engine worktree is clean.

The pinned game's X3D bakery route ran with Linux X11, OpenGL Compatibility, safe render thread, 960 × 600, 100 m camera range, 75% 3D scale, evening rain, warm equipment and 120 focused frames. Player, traffic and tram checksums were recorded, and the run exited without errors. Across startup, warmup and the route, **859,288 of 942,641** material texture binds (**91.16%**) found the same texture already bound to that unit and target. This is not a per-frame count. The diagnostic's `glGetIntegerv` queries affected its 18.39 ms frame median, which is not an FPS comparison.

Skipping those calls safely needs knowledge of all changes to OpenGL texture state. The GLES3 renderer has 236 direct texture-bind or active-unit call sites; scene, sky, canvas and storage paths share texture units. Context changes also occur in platform display managers. A cache local to material binding would therefore be incorrect. No optimization or engine default was changed. A future candidate needs a central, context-aware GL state layer and matched control–candidate route and image tests before any FPS claim. Linux measurements do not establish Windows performance.

Private evidence: `~/.cache/harbortown-bind-diagnostic/run/run.log` and `frames.csv`.
