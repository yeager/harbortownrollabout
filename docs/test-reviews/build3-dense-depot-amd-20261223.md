# Build3 dense-depot comparison — AMD Linux, 23 December 2026

The current game at `7e55f81e` was copied to an isolated `/dev/shm` workspace. The pinned Godot NG build2 `26443087b` (A) was compared with private build3 `549a22bec` (B) on a direct AMD/Xwayland OpenGL Compatibility display. The depot route used full parking, driving, 600 focused frames, Separate render thread, 960 × 600, 75% scale, 100 m view, Performance settings and disabled adaptive graphics. Each engine's shader cache was learned until a complete run stopped changing it; the measured profiles then started from frozen, identical per-engine seeds. No active project file or engine pin changed.

All eight measured runs completed 600 focused drawn frames, with matching non-timing CSV fields, player checksum `4007675489`, traffic checksum `2930995771`, and median 11,852 draw calls. Shader caches remained unchanged during each measured run. Private evidence is in `/dev/shm/ht-build3-dense-main/series-stable-20261223T003010Z-2274572`.

| Matched pair | Build2 median (ms) | Build3 median (ms) | Build3 minus build2 (ms) | Build3 minus build2 p95 (ms) |
| --- | ---: | ---: | ---: | ---: |
| A1/B1 | 12.461 | 12.180 | −0.281 | −0.499 |
| B2/A2 | 12.723 | 12.962 | +0.239 | +0.786 |
| B3/A3 | 12.889 | 12.322 | −0.566 | −0.854 |
| A4/B4 | 13.468 | 12.939 | −0.529 | −1.123 |

The strict endpoint-image gate rejected the series. Within build2 alone, A1 and A2 differ by 141 pixels, concentrated in a 15 × 18 pixel area at the left edge of the city view. Between A1 and B1, 441 pixels differ; 139 differ by more than two color values, in the same tiny area. All pixels outside the leftmost 44 × 56 pixel area are identical across the eight endpoints. This is a small dynamic visual region, but it does not satisfy the existing exact-image gate. The median sign also reverses in one pair. This experiment therefore does not prove a reliable frame-rate gain and does not justify changing the pinned build2 engine. It does not measure Windows or macOS performance, nor does draw density alone prove a high volume-query count.

Next: isolate the small dynamic image region with a documented, predeclared visual tolerance or a deterministic scene control; instrument actual volume-query density; then repeat a held-out matched comparison before considering a pin change.
