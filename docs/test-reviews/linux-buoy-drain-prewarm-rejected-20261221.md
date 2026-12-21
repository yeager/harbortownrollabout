# Buoy/drain live-material prewarm prototype — rejected

Game main `387aa510` and pinned Godot NG build2 `26443087b` were used only in isolated copies. The candidate added two samples to the existing offscreen equipment warmup: the live `Mooring buoy` shell material and `work_vehicle_yard.drain_iron_finish`. No active repository or installed engine changed.

A fresh-profile candidate and fresh-profile control ran the same instrumented 600-frame graphical bakery route on AMD Linux, separate render thread, X11/OpenGL Compatibility, 960 × 600, fixed 60 Hz simulation, evening rain, Performance preset, 100 m view, 0.75 3D scale, 24 m sun shadows, equipment warmup, and VSync off. All 600 frames retained focus; player positions, draw calls, primitives, player checksum `3378601536`, and traffic trajectory checksum `1327399636` matched.

The acceptance condition failed: exact shader cache keys `ed5894951eddeb77033bc9c3fd82ec40e3740321` (buoy shell) and `d6b4ba827723336a767f4c619b1f8fe14b4147eb` (drain casting) occurred **zero** times before route frame 1 in both runs. Both still initialized during the route. Control versus candidate frames 160/219/409 were 225.23/255.93/222.51 ms versus 235.42/255.29/227.24 ms; each had 20 frames over 100 ms. Medians were 23.48 and 24.04 ms, which do not support a gain. The candidate final PNG SHA-256 `4cb86101d896d070362f6d42d57dc39565e1d55e76d25d43579984b98c405a98` matches the previous exact-route control PNG; the instrumented control run did not save its own image.

The added samples did not precompile the implicated programs despite using live material instances. The likely next diagnostic is to inspect offscreen sample visibility and update timing, but this prototype should not be published or extended without evidence that the exact keys move before the route. Linux results do not establish Windows behavior.

Evidence: `/home/yeager/.cache/harbortown-shader-spec-600/{run.log,frames.csv}` (control), `/home/yeager/.cache/harbortown-shader-prewarm-600/{run.log,frames.csv,end.png}` (candidate), and isolated candidate code at `/home/yeager/.cache/driver-roof-audit-387/game/scripts/equipment_warmup.gd`.
