# Night-render candidate screen — 2026-12-27

An isolated static inventory used archived local `main` at `038beba7`, pinned Godot NG `26443087b`, and fresh XDG paths. The active game and engine were untouched. This is a candidate screen, not an FPS benchmark.

The established dry-night Station profile attributes about 9.94 ms median to renderer setup versus 5.46 ms game update and 7.57 ms root viewport GPU time; these timers overlap. A prior held view counted about 5,212 visible and 870 shadow draws, with about 1,473 draws from four imported buildings. Earlier traffic merge, fire/bakery batching, mall instancing and shadow-proxy trials did not establish a useful repeatable frame gain.

The fresh inventory found 16,879 eligible tree-visible `BoxMesh` details in 6,438 groups by parent, bounds and material. The largest repeated groups include 84 course reflectors, 72 warehouse aisle markings and shopping-centre facade groups of 66/60/60. These are scene-tree counts, not submitted draw calls. Prior held Station views measured zero draw delta for the shopping centre, warehouse and construction site; mall instancing saved only six median driving draws. Their high object counts are therefore weak leads for this route.

No product change or guarded A/B was launched. A new optimization should first identify current-route drawn passes by root at several views, then test exact geometry and appearance. Scratch logs and instrumentation: `/home/yeager/.cache/ht-pedestrian-attribution-20261227/NIGHT_RENDER_SCREEN.md`. No Linux or Windows FPS gain is claimed.
