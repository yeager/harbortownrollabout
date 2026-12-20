# GLES3 sky texture leak ownership · AMD · 20 December 2026

An isolated archive of pinned Godot NG `a1e61e917` was built locally with `dev_build=yes`. The unchanged clean-main bus-route fixture ran on AMD X11/OpenGL with fresh XDG paths and exited after the second direct day/night transition. The developer leak report named the two 349,524-byte allocations: `Sky radiance texture` and `Sky raw radiance texture`. Their GL IDs in that run were 131 and 132. This identifies the allocation class, not the lifetime fault.

Two isolated cleanup probes failed: setting `game.city_env.sky = null` before exit and freeing the sky owner's remaining RIDs in a disposable engine destructor. A GDScript `RenderingServer.sync()` probe was invalid because that method is unavailable; a draw probe was invalid because a pending callback dereferenced the nulled sky. No product change, FPS claim or leak fix follows. The next investigation needs to trace the sky RID free path and pending render callbacks with allocation IDs rather than relying on texture size alone.

Local evidence: `~/.cache/harbortown-gles-owner-dev-a1e61/{build3,leak-names,sky-null,leak-fixed,sky-sync,sky-draw}.log` and `diagnostic.md`. Both active repositories remained untouched by the experiments.
