# Local X3D cache-cluster affinity — AMD workstation, 2026-12-19

This workstation's Ryzen 9 9950X3D exposes two L3 domains in Linux sysfs: CPUs `0-7,16-23` share 96 MiB (`98304K`) and CPUs `8-15,24-31` share 32 MiB (`32768K`). The ordinary process affinity allows CPUs `0-31`. A local `taskset` comparison kept the pinned Godot NG `a1e61e917` game and its Mesa worker threads on either all CPUs or the 96 MiB domain. No game code, assets, quality setting, Godot render-thread mode or engine pin changed.

The existing bakery and station 120-frame drives used X11/OpenGL Compatibility on the Radeon iGPU, 960 × 600, fixed 60 Hz simulation, evening rain, Performance preset, 100 m view, 75% 3D scale, adaptive graphics off and no radio. Every run used fresh game data and the same shader-cache directory. `mesa_glthread` was unset, as in normal use. Two control–candidate–candidate–control series completed with focus in all 960 measured frames, matching player paths, traffic/tram checksums and per-frame draw/primitive counts. The final images were byte-identical within each route and inspected in game view.

| Route / run | Affinity | Median frame | P95 frame | Median game update |
| --- | --- | ---: | ---: | ---: |
| Bakery 1 | all CPUs | 26.36 ms | 28.85 ms | 4.71 ms |
| Bakery 2 | 96 MiB cluster | 15.56 ms | 20.02 ms | 2.92 ms |
| Bakery 3 | 96 MiB cluster | 16.24 ms | 21.47 ms | 3.04 ms |
| Bakery 4 | all CPUs | 25.87 ms | 30.09 ms | 4.65 ms |
| Station 9 | all CPUs | 22.42 ms | 24.66 ms | 4.90 ms |
| Station 10 | 96 MiB cluster | 12.81 ms | 14.86 ms | 2.81 ms |
| Station 11 | 96 MiB cluster | 13.93 ms | 21.23 ms | 2.96 ms |
| Station 12 | all CPUs | 23.43 ms | 25.84 ms | 5.02 ms |

For the adjacent bakery pairs, the median of per-frame control minus candidate time was 10.67 and 9.43 ms; all 120 paired frames were faster in both comparisons. For the station pairs it was 9.74 and 9.27 ms, with 119/120 and 118/120 candidate frames faster. Bakery counts stayed at 9,058.5 median draws and 1,279,899.5 primitives, station at 7,186.5 draws and 629,900 primitives. A separate 32 MiB-cluster bakery diagnostic measured 26.34 ms median with 120/120 focus, the same view/checksums/image, which supports selecting the larger cache domain on this machine. An earlier station series lost window focus during a user message and is excluded from all comparative claims.

`tools/run_local_x3d.sh` selects the largest L3 domain from Linux sysfs, rejects a `godot-4.8` command whose version does not contain the manifest's pinned revision, then runs the game on that domain with Compatibility rendering and Godot's safe render thread. A 120-frame bakery drive through this exact launcher measured 15.39 ms median with 120/120 focus and the matching final image. Graphical SandCat drive, SandCat yard exit and the 300-frame atlas scenario passed using it, with exit 0 and no error or warning lines. The graphical AX40 playable scenario reached its gameplay end but logged two 349,524-byte texture leaks at shutdown; a fresh ordinary no-affinity control logged the same two errors, so neither is counted as a clean AX40 pass.

The affinity gain is local to this CPU/driver/session and does not prove a stable 60 FPS floor: bakery P95 still exceeded 16.67 ms. The precise cause may involve cache locality, scheduling and frequency; the data do not isolate one mechanism. Windows, macOS and RTX 4060 performance are unmeasured. The launcher is for this local Linux development checkout and changes no export package or default player setting. Private logs, CSVs, images and the sysfs inventory are under `~/.cache/harbortown-ccd-amd/` and the machine's `/sys/devices/system/cpu/`.
