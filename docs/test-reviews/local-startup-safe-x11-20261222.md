# Local startup recovery — 2026-12-22

The active AMD checkout failed to start locally. Normal-profile logs showed Vulkan Forward+ with separate rendering and a repeated SelfList add/remove error loop; two logs grew to roughly 3 GB and 5.9 GB. This identifies an observed failure configuration, not a proven engine root cause.

The Linux project override and local X3D launcher now default to Safe rendering. The launcher explicitly selects X11 and OpenGL Compatibility. The existing HARBORTOWN_RENDER_THREAD override remains available for controlled profiling.

Pinned Godot NG build2 was used. A single-instance fresh-profile X11/Safe graphical probe instantiated the actual active main scene, waited for 30 frames and a completed draw, saved /tmp/ht-startup-menu-verified.png, reported STARTUP_MENU_READY mode=menu and exited zero. The menu image was reviewed. Earlier quit-after checks interrupted resource loading and are excluded as startup proof.

The actual local launcher then ran with the normal player profile and --log-city-startup. /tmp/ht-local-x11-fixed.log records Main menu ready at 4765.50 ms of city setup, first view drawn at 8047.30 ms since engine start and menu handoff at 8068.89 ms. No ERROR or SCRIPT ERROR was logged. The running game was left open for the user. Local imports were refreshed during diagnosis; no user saves or original logs were deleted.

This verifies startup of the active local checkout through the desktop launch path. It does not establish Vulkan recovery, Windows performance, an FPS gain, or completion of unrelated dirty changes.
