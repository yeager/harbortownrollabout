# Cache-only full-resolution paver batch at construction site

Clean game main `5c79a571`, pinned Godot NG `a1e61e917` on AMD X3D, X11/OpenGL Compatibility safe thread. An isolated copy added `--batch-paver-full`: the existing 45/50 m parked-representation switch, original source triangles rather than merged LODs, and exclusions for augers, conveyors, track rollers, steering, canopy lamps and screed consoles. The active game and engine were unchanged. The existing parked-batch structural scenario passed. The candidate reported one runtime parked batch.

The first 150-frame construction avenue A/B kept focus and matched all route positions. The paver entered the view late. End-frame draws fell 8,277→7,824, but primitives rose 658,550→712,536 (+53,986). The final image differed in 829 pixels, 823 around the paver (x700–799,y100–199). This route barely exposes the candidate. A nearer short fixture was blocked by the ambulance's collision at x−289 and is not suitable for a long driving median.

A cache-only scripted 48 m camera/vehicle sweep from x−304 to −256 at z49 then held the paver in view for most of 600 samples. It sets the same pose each frame while still calling the full game update. This is a repeatable visual/render workload, **not normal driving**. Settings: 960×600, fixed 60 Hz simulation, Performance preset, 100 m view, 75% 3D scale, 24 m sun shadow, no adaptive graphics, no radio. Four fresh profiles copied the warmed shader cache. All four runs retained focus 600/600 and matched every route coordinate. Final images were byte-identical within each mode, with 17 changed pixels between modes.

| Run | Setting | Median frame | P95 frame | Median draws | Median primitives |
| --- | --- | ---: | ---: | ---: | ---: |
| A1 | original | 14.108 ms | 17.403 ms | 8,659.5 | 654,458 |
| B1 | full batch | 13.898 ms | 16.765 ms | 8,206.5 | 706,627 |
| B2 | full batch | 12.910 ms | 16.810 ms | 8,206.5 | 706,627 |
| A2 | original | 12.9885 ms | 15.160 ms | 8,659.5 | 654,458 |

Paired per-frame median savings were +0.295 and −0.1765 ms. The two original medians drifted by 1.1195 ms. The reliable 453-draw saving comes with 52,169 more median primitives and **no reliable frame-time improvement**.

A representative day/night still sweep sampled camera distances 71, 63, 56, 48, 41 and 35 m in both modes. Candidate images differed from controls by 279/487/803/1201/0/9 daylight pixels and 288/490/789/1206/0/8 night pixels. The 48 m still retains the far batch under hysteresis and shows a real detail difference; the 41 m near representation matches pixel for pixel in both lights. The tiny 35 m residual is outside the paver. The batch is not visually identical at distance, even with full source geometry, and increases rendering cost from a larger culling box. No product change or Windows claim.

Private candidate files, import logs, CSV, full images and stills: `~/.cache/harbortown-paver-full/` (`base/`, `trial/`, `out/`, `day_a/data/`, `day_b/data/`, `night_a/data/`, `night_b/data/`). The initial trial `out/b/` had no batch because the option was not connected to the older main source and is excluded; `out/b2/` is the valid original-route candidate.
