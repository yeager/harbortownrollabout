# Police-station static shadow batching on AMD Linux

Isolated archive of main `69cac8c7bac597a8ad6aa35644b64579c974a42c`, pinned Godot NG build 2 `26443087b` via `godot-4.8`. The unversioned probe and patch in this folder are diagnostic only. No active checkout edits.

The earlier station-box trial changed 58,132 rear-view pixels. Here a single shadow-only surface reused the transformed points, normals and indices from 224 eligible opaque, single-sided MeshInstance3D casters below Polisstationen. The candidate kept the original color-rendering nodes and collision. It skipped PoliceVehicleYard, the gate and vehicles, MultiMeshes, hidden layers, transparent, double-sided and nonstandard materials. The source mesh affords a finer silhouette than a rectangular solid. The batch includes 10,716 triangles out to local heights −0.06…3 m, so the upper building is left alone. There is no new modeled artwork. Bob inspected an OBJ dump of the assembled surface (`near/bob.txt`, open components expected for this render-only shadow surface). The ground profile and lower entrance details were the focus, including shadows on the sidewalk. [Lund station photo](https://www.aftonbladet.se/nyheter/a/8wOGaE/romer-registreras-av-polisen-i-hemlig-databas) and [Flemingsberg station photo](https://omni.se/uppgifter-handgranat-hittad-i-bil-pa-polisstation/a/y6evWr) give context for the brick façades, projecting signage and glazing. The in-game geometry is the exact reference for the shadow.

## Graphical check

The cache-only held script `bench.held` paused simulation and hid weather particles, then sampled base twice, candidate and restored state after eight completed draws each. X11 GL Compatibility, separate render thread, X3D cores 0–7 and 16–23, 960 × 600, 75% scale, 130 m view, 24 m sun shadows, no adaptation, performance settings, evening rain, radio off, equipment warmup and 60 Hz simulation. Original counter and image checks passed twice and at restoration in all seven cases. Counts below are net changes in visible draw-call counters when toggling only casting. Visible primitives were unchanged. All near cameras at route frame 150, far drive at 500.

| Held camera | Draws base → batch | Shadow primitive change | RGB pixels changed |
|---|---:|---:|---:|
| Drive, frame 150 | 13,304 → 13,078 | +336 | 0 |
| Front facing entrance | 2,943 → 2,717 | +336 | 0 |
| Rear | 14,812 → 14,586 | +336 | 56 |
| East, obstructed by a neighboring wall | 1,355 → 1,129 | +336 | 0 |
| West, cycle parking | 8,378 → 8,152 | +336 | 0 |
| Entrance walk | 5,356 → 5,128 | +11,016 | 0 |
| Drive, frame 500 | 8,866 → 8,640 | +924 | 0 |

The east camera used in the older review sees a red wall and cannot verify side-detail fidelity. The west view and close entrance walk are additional checks. Rear differences were in X 440–455, Y 377–381, just above the parked van, with a maximum per-channel delta of 6/255. The retained shadow details increase primitive counts, especially close to the entrance where the larger shared bounds can enter a second shadow split. These held checks do not establish parity at other sun angles.

## Live matched route

The unmodified profiler ran each timing drive with rain visible, 240 measured frames, separate absolute XDG profiles and identical warmed shader caches copied from the far probe. `run.sh`, `copy-cache.sh` and `abba.sh` provide exact commands. A used the archived main script and B used `candidate.patch`. The 224-member assembly took 14.145 and 14.865 ms at scene setup for B1 and B2. Godot warned that separate rendering remains experimental in all runs.

| Run | Median ms | p95 ms | Frames above 16.67 ms | Median draw calls |
|---|---:|---:|---:|---:|
| A1 | 14.1080 | 15.868 | 9 | 12,494.5 |
| B1 | 14.4365 | 16.866 | 14 | 12,268.5 |
| B2 | 14.3250 | 16.939 | 15 | 12,268.5 |
| A2 | 14.4285 | 17.273 | 21 | 12,494.5 |

All four runs exited 0 with focus retained and the profiler's one-completed-draw gate intact. Frame-by-frame route coordinates and graphics columns matched. Traffic trajectory checksum 4039697635 and byte-identical final PNGs (SHA-256 prefix e2a67b33eb86) agreed across the four runs. See `timing.py`, `timing-summary.txt` and per-run folders with raw CSV, PNG and log. The historical east camera was obstructed, as noted above.

**Reject.** The batch cut 223–226 draw calls per measured frame but B1 was 0.3285 ms slower than A1 by median and B2 only 0.1035 ms faster than A2. The corresponding p95 shifts also went in opposite directions. No repeatable route improvement was demonstrated. Stopped before additional gameplay tests and full suite. This trial gives no Windows or RTX conclusion. No commit, push or product change.
