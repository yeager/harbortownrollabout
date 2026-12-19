# Traffic model cost on the AMD workstation — 2026-12-19

The new Ryzen 9 9950X3D / Radeon OpenGL machine warrants a fresh normal-driving check of the earlier traffic model attribution and rigid-body merge prototype. This is Linux evidence only. The pinned Godot NG `a1e61e917` ran the bakery route in X11 Compatibility, safe render thread, fixed 60 FPS simulation, dry night, 100 m view, 0.75 3D scale and adaptive graphics off. Each run captured 120 focused frames after shader-cache warmup. Route position and traffic/tram checksums matched within each comparison. Logs, CSVs and end images are under `~/.cache/harbortown-traffic-{hide,merge}-amd/`.

## Diagnostic visibility, control–hidden–hidden–control

| Run | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Visible 1 | 26.021 ms | 27.624 ms | 9,019.5 | 1,252,629 |
| Hidden 1 | 23.170 ms | 25.130 ms | 8,250.5 | 1,221,949 |
| Hidden 2 | 22.865 ms | 25.100 ms | 8,250.5 | 1,221,949 |
| Visible 2 | 28.152 ms | 30.573 ms | 9,019.5 | 1,252,629 |

Hiding only the traffic models saved 2.85 and 5.29 ms in paired run medians, with 116/120 and 113/120 individual frames faster. All 11 traffic actors still moved. This isolates a useful render-cost target; hidden traffic is not a game candidate.

## Rigid opaque body merge plus generated LOD, control–candidate–candidate–control

The existing benchmark-only `--batch-traffic --traffic-lod` leaves wheels and occupants separate, excludes transparent and local-triplanar surfaces, and retains animated wheels. The candidate reported 20 rotating wheels and all 11 traffic actors moved.

| Run | Median frame | p95 | Median draws | Median primitives |
| --- | ---: | ---: | ---: | ---: |
| Original 1 | 27.201 ms | 29.569 ms | 9,022.5 | 1,252,761 |
| Merged 1 | 25.713 ms | 28.907 ms | 8,882.5 | 1,250,347 |
| Merged 2 | 25.422 ms | 27.107 ms | 8,882.5 | 1,250,347 |
| Original 2 | 26.302 ms | 29.246 ms | 9,019.5 | 1,252,629 |

The candidate was 1.49 and 0.88 ms faster in the adjacent pairs, and faster in 92/120 and 97/120 paired frames. It removed about 137–140 median draws and roughly 2,300 primitives. Candidate end images matched each other byte for byte. The second original/candidate end pair differed in 165 pixels (95 with RGB difference above 10), confined to `(437,150)–(485,162)` around distant traffic. The first original end image also had a changing message, so it is unsuitable as a pure model-fidelity comparison. Earlier closer-view tests also found LOD pixels different. Keep this as a test-only prototype until close vehicle, night-light and animation views establish acceptable fidelity and a no-LOD comparison separates merge savings from LOD savings. Do not infer Windows performance from these runs.

Blender 5.3.1, the pinned Godot NG editor, local Linux templates and gitleaks were already installed; no additional package was needed for these runs. The newer locally built atlas-fix engine remains separate from the pinned game engine pending a complete version-locked package and platform verification.
