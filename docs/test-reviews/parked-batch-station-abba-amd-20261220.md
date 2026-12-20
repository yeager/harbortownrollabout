# Existing parked batch opt-in on corrected Station route, AMD X3D, 2026-12-20

**Correction:** The `@Node3D@15297` fire engine and `@Node3D@15175` ambulance in the RID trace are moving traffic actors, not parked fleet vehicles. The original source attribution motivating this parked-batch test was wrong. The A/B/B/A measurements below remain valid for the seven-model opt-in on this Station route, but they do not test a fix for those dirty RIDs. See [the root correction](rid-root-identity-correction-amd-20261220.md).

Earlier 2026-12-12 parked LOD tests were primarily held views on Radeon Renoir with image differences. The existing seven-model `--experimental-parked-batching` opt-in was measured here on the Station route as a separate diagnostic.

Isolated committed game main `157e50d1`, installed pinned Godot NG `a1e61e917`, OpenGL Compatibility 960×600, dry night, 130m view, 0.75 scale, 24m sun shadows, no adaptive graphics, fixed 60Hz, 180-frame Station drive, taskset 0–15. Four runs used fresh absolute XDG profiles with copied shader cache and an Xlib focus helper; all exited 0, retained 180/180 focus and traffic checksum 2612399225. Order A/B/B/A where B enables the opt-in. Command and profile setup are in `run_parked_abba.py` in the parent cache; the essential Godot options were `--path PROJECT --rendering-method gl_compatibility --rendering-driver opengl3 --fixed-fps 60 --script res://tools/station_frame_times.gd -- --drive --performance-settings --view-130 --scale-3d-75 --no-adaptive-graphics --no-radio --warm-equipment --dry-night --frames=180`, plus B's `--experimental-parked-batching`.

| Run | Runtime parked batches | Frame median ms | Median draws | Median primitives |
|---|---:|---:|---:|---:|
| A1 | 0 | 28.29 | 8,995 | 764,005 |
| B1 | 7 | 27.87 | 8,995 | 764,005 |
| B2 | 7 | 26.20 | 8,995 | 764,005 |
| A2 | 0 | 27.01 | 8,995 | 764,005 |

The identical draw and primitive counts mean the runtime batch did not reduce visible Station-route work. The medians drift downward in run order; they do not prove an FPS gain. End PNGs were pixel-identical within each A pair and each B pair. Across A/B, 177,100 of 576,000 pixels changed, bbox x43–929/y159–599, max per-channel difference 88. Visual inspection found altered road and street lighting near the ambulance. This fails graphical parity, regardless of the precise mechanism. The opt-in remains disabled by default; no product patch is justified.

Evidence: `A1`, `B1`, `B2`, `A2` logs, CSVs and end PNGs; `run_parked_abba.py` in the parent cache. Active game/engine sources were not edited. Linux AMD timing does not establish Windows performance.
