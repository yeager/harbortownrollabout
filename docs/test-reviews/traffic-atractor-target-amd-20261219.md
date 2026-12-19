# Targeted moving A-tractor body batch on AMD — 2026-12-19

Earlier all-traffic native batching removed roughly 124 bakery-route draw calls without a reliable frame-time win. A cache-only copy of the active route benchmark selected individual models for the same `parked_vehicle_batch.gd` native-LOD helper; no gameplay source or defaults changed. The 60-frame bakery inventory found 11 traffic actors, including 1,104 fire-engine, 669 ambulance and 562 A-tractor model surfaces. Targeted fire-engine, ambulance and blue-SUV runs changed no draws on this route. Group isolation then showed the full 124-call reduction came from batching the A-tractor alone. Its candidate combined 138 source mesh instances into 14 material surfaces while leaving wheels and occupants separate. The first corrected probe was used; an earlier local filter mistake reached a script error before sampling and was discarded.

Four independent bakery runs then compared only the A-tractor with original geometry in control–candidate–candidate–control order. Pinned Godot NG `a1e61e917`, AMD Radeon, X11 Compatibility, safe render thread, fixed 60 FPS simulation, dry night, 100 m view, 0.75 3D scale, performance settings and adaptive graphics off were held. All 480 samples retained focus. Player positions, traffic and tram checksums, and reported graphics settings matched. Data and images are under `~/.cache/harbortown-traffic-target-amd/atractor-abba/`.

| Run | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Original 1 | 27.660 ms | 31.759 ms | 9,119.5 | 1,241,503 |
| A-tractor native LOD 1 | 27.319 ms | 30.919 ms | 8,995.5 | 1,241,635 |
| A-tractor native LOD 2 | 26.408 ms | 28.882 ms | 8,995.5 | 1,241,635 |
| Original 2 | 26.216 ms | 29.117 ms | 9,119.5 | 1,241,503 |

The candidate was 0.341 ms faster and 0.192 ms slower in adjacent median comparisons, smaller than the control-to-control variation. It saved exactly 124 calls in each measured frame and submitted 132 more median primitives. Both matching end-image pairs differed at only two pixels on the distant A-tractor near `(483,154)` plus unrelated HUD pixels. The candidate scene was visually inspected; this is not a close model, night-light or transition approval.

The same single-model selector was also tried once with the older generated-LOD merge. Compared with a fresh control it submitted 142 fewer median draws but 6,734 more median primitives, and the final image differed widely, including scene pixels. A single timing run was insufficient to isolate a frame-time effect; that path was stopped. The native-LOD candidate has no verified FPS gain and remains cache-only. Windows RTX 4060 performance is unmeasured.
