# Focused taxi batching follow-up — 2026-12-19

The new Linux development workstation completed four native X11/Radeon runs in control–candidate–candidate–control order. Each retained focus in all 120 sampled frames and completed through the strict scenario launcher. All per-frame route positions, effective graphics settings and darkness values matched; traffic path checksums matched as well.

Godot NG was the pinned a1e61e917 runtime, using Compatibility and safe rendering on Mesa 26.2.4. The adapter reported AMD Ryzen 9 9950X3D 16-Core Processor. The migrated game working tree was based on 6702d463 and includes preserved local model/runtime changes. This is not a clean-commit or release performance result, nor a controlled comparison with the previous workstation.

The bakery driving route used an actual 960 × 600 viewport, 100 m view, 0.75 3D scale, 12 m sun shadows, no MSAA, evening rain, 11 moving traffic vehicles and no radio. Distant parked vehicles were hidden beyond 80 m in all four runs. The clean profiler came from HEAD; the candidate applied the existing opaque-geometry merger only to the parked taxi after startup, combining 249 source mesh instances into 20 material surfaces. Game assets and defaults were untouched.

| Run | Median ms | p95 ms | Maximum ms | Median draw calls | Median primitives |
| --- | ---: | ---: | ---: | ---: | ---: |
| Control A1 | 22.98 | 24.89 | 28.88 | 5,731 | 1,257,784 |
| Candidate B1 | 22.58 | 24.26 | 29.55 | 5,573 | 1,266,407 |
| Candidate B2 | 22.55 | 24.41 | 27.41 | 5,573 | 1,266,407 |
| Control A2 | 22.45 | 24.15 | 37.73 | 5,731 | 1,257,784 |

The mean of the two control medians was 22.715 ms, versus 22.565 ms for the candidate, about 0.66 percent lower. That 0.15 ms difference is smaller than the 0.53 ms variation between control medians. The last control was faster than either candidate by this measure. Draw calls decreased, but primitives increased. There is no demonstrated useful frame-time improvement, so the candidate remains a diagnostic only.

Final control/candidate images were inspected and showed consistent road, building, ambulance and HUD geometry with different rain and animation phases. They do not constitute a close taxi geometry or interaction review. Most sampled frames still exceeded the 60 FPS budget; the final control had one frame over the 30 FPS budget. These short runs establish no general city, Windows or RTX 4060 performance guarantee.

Raw logs, CSVs, images and the two temporary profiler variants are retained in the private migration review directory on the development workstation. The current starting point for the next optimization is this focused X11 route, with the archived migrated source state retained for comparison.
