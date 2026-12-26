# Galvanized mooring-eye bake · AMD Linux, 2026-12-26

Visual references: [Aqua-Dock pontoon mooring ring](https://dev.aqua-dock.co.uk/product/mooring-ring/) for the ring, stem, washer and nut assembly; [A-Laiturit galvanized marine ring](https://www.nauticexpo.fr/prod/a-laiturit/product-50152-465977.html) for the mottled zinc finish. The textures are procedural output from `tools/bake_mooring_zinc.py`; no reference pixels were copied.

The trial replaces only the east-quay mooring eye's custom zinc shader with UV-mapped albedo and roughness textures on a metallic `StandardMaterial3D`. The washer, nut and stem use smooth stock metal and retain their original cylinder geometry. Shell and rope shaders, buoy silhouettes, interaction and save identifiers remain unchanged. The two 1024² texture imports generate 10 mip levels each under pinned Godot NG `26443087b`.

The isolated candidate was applied to clean game main `3fcb1ce1`, which includes the lifebuoy change. Pinned imports passed. Graphical `tests/equipment_warmup.gd` passed after its obsolete custom-zinc sample was replaced by the live eye material and its expectation was updated. The accepted fresh-profile Bakery control `combined-3fcb1ce1/route/control` and candidate `combined-3fcb1ce1/route-focus2/candidate` both exited 0 with 240/240 focus. Every non-time CSV field matched frame by frame, including route, traffic, draw calls, primitives and graphics settings. Full endpoint PNGs were byte-identical. Earlier candidate runs lost focus and are excluded.

A separate exact-pin diagnostic engine logged a 95.294 ms first-use bind of the original zinc `cell_jitter` shader at frame 152 on the older base fixture. In the accepted combined control, one zinc slow bind remained; the combined candidate logged none. Combined diagnostic frame 152 was 309.740 ms control versus 217.275 ms candidate. These instrumented wall times are shader attribution, **not an overall FPS measurement**.

Matched combined close day, night, wet rolled and macro captures all exited without script errors. Changed full-image pixels were 1,887, 1,430, 1,401 and 10,200 respectively, located on the center fitting and a second buoy at the right image edge. HUD label and pedal crops matched exactly. The new eye is visibly more mottled than the original shader; the visual review accepted it as a more plausible galvanized finish with the same silhouette. This is not a verified 99/100 model score. Other camera angles and native Windows/macOS visuals remain unmeasured.

![Original zinc fitting, daylight](../verification/mooring-zinc-control-day-20261226.png)
![Baked zinc fitting, daylight](../verification/mooring-zinc-baked-day-20261226.png)
![Original zinc fitting, close view](../verification/mooring-zinc-control-macro-20261226.png)
![Baked zinc fitting, close view](../verification/mooring-zinc-baked-macro-20261226.png)

The promoted active tree also passed a fresh-profile pinned import and graphical warmup test. Its own 240-frame product-engine Bakery route had 240/240 focus, exact non-timing CSV parity with the accepted isolated candidate and the same full endpoint PNG SHA-256. These active results are under `/home/yeager/.cache/ht-zinc-active-3fcb1ce1/`. Isolated controls, logs, close views and rejected focus runs remain under `/home/yeager/.cache/ht-zinc-bake-875ea758/`. A guarded warm-cache A/B/B/A and separate Windows measurement are required before claiming a game FPS gain.
