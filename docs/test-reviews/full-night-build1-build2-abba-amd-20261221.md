# Full-night build 1/build 2 A/B/B/A — AMD Linux, 2026-12-21

The existing Station `--dry-night` fixture sets `day_phase=.27` (about 18:29) and recorded darkness `0.7273`, leaving a bright sky. Its earlier measurements are a dusk check, not a full-night result. For this isolated comparison, the same fixture in both source copies sets `day_phase=.5` (midnight, darkness `1.0`). The baseline reverses only the six-file rain/scene-clock patch from game commit `2f8c868b` and uses pinned Godot NG build 1; the candidate uses committed build 2. Neither active project was edited.

Four 180-frame Station drives ran A1/B1/B2/A2 on AMD X11/OpenGL Compatibility at 960×600, 130 m view, 75% 3D scale, 24 m sun shadow range, 11 moving actors, fixed 60 Hz simulation, safe render thread, no adaptive graphics or radio, CPU affinity 0–15, and fresh absolute XDG profiles. All runs retained focus for 180/180 frames, the traffic checksum matched at `2653508291`, and median draw calls/primitives matched at 8,145/1,422,865. End images were byte-identical within each configuration; reviewed A2/B2 views show matching night-dark road, lighting, vehicle, people and UI.

| Run | Median frame | p95 frame | Median game update | Median viewport GPU |
| --- | ---: | ---: | ---: | ---: |
| Build 1 A1 | 29.162 ms | 47.688 ms | 5.271 ms | 12.056 ms |
| Build 2 B1 | 28.642 ms | 46.630 ms | 5.212 ms | 12.082 ms |
| Build 2 B2 | 29.742 ms | 47.677 ms | 5.450 ms | 12.241 ms |
| Build 1 A2 | 28.704 ms | 47.788 ms | 5.276 ms | 11.960 ms |

Paired median differences were a 0.520 ms saving and a 1.038 ms cost for build 2. The pairs disagree within run variation, so there is no repeatable full-night FPS gain or regression established by this sample. The rain-route benefit is separately documented; this test does not claim Windows/macOS FPS. Logs, CSVs and images are under `/home/yeager/.cache/build2-dark-abba/{a1,b1,b2,a2}/`.
