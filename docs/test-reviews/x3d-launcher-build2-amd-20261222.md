# X3D launcher with the project's Linux render-thread setting

The project's Linux default is Separate in project.godot. The optional source-checkout launcher tools/run_local_x3d.sh overrides it to Safe. The launcher change removes that one override. The pinned-engine revision check, automatic L3 cluster selection, renderer and passthrough arguments remain intact. Users can request Safe explicitly with tools/run_local_x3d.sh --render-thread safe. This applies only to the development launcher on this Linux workstation and does not change installed games or export defaults.

On the archive of 802f98f4ff11b3e4f8f4e3c3a3af35eebf117125, S runs invoke the exact tracked launcher. X runs invoke a sibling with the one-line candidate applied. Both launch the installed pinned editor 4.8.stable_harbortown2.harbortown.26443087b and use the 96 MiB L3 cluster (logical CPUs 0–7 and 16–23). The C++ cache candidate is absent in this comparison. The monitor records two-second snapshots in load-S1.log. Run scripts are rerun-x3d.sh and bench-x3d.sh in /home/yeager/.cache/hb-astra-perf-802f98f4.

The Bakery drive uses fresh, absolute XDG data/config/cache directories per run, Weston 16 headless GL kiosk with Xwayland, AMD Mesa 26.2.4, X11 OpenGL Compatibility, 960 × 600, VSync disabled, fixed 60 Hz simulation, evening rain, 100 m view, 0.75 scale, 24 m sun shadows, no adaptive graphics, no radio and equipment warmup. The same X11 input method warning and ALSA initialization failure followed by dummy audio appear in both modes. Godot flags Separate as experimental.

| Run | Median ms | P95 ms | Max ms | Over 16.67 ms | FPS over sample | Game update median ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| S1 | 16.440 | 18.185 | 21.237 | 49/120 | 59.98 | 3.131 |
| X1 | 12.243 | 13.756 | 15.941 | 0/120 | 80.71 | 3.118 |
| X2 | 11.883 | 13.893 | 15.533 | 0/120 | 82.67 | 3.046 |
| S2 | 16.514 | 18.844 | 22.190 | 50/120 | 59.58 | 3.139 |

S1 minus X1 was 4.197 ms comparing run medians and 4.226 ms taking the median of matched frame differences. X1 was faster on 120/120 frames.
S2 minus X2 was 4.631 ms comparing run medians and 4.561 ms taking the median of matched frame differences. X2 was faster on 120/120 frames.

The log reports separate false in both S runs and separate true in both X runs. All 480 frames retained focus and every run exited successfully. The same player checksum 2959828472, traffic trajectory 3535524723 and positions were observed. End PNGs matched byte for byte (SHA-256 59de09fb23cf1c55372507618a3529d9a6936bb80bc420cebb9f1f52dd48fa84). The ambulance, road, traffic, rain streaks, lighting and HUD are intact. The frame CSVs disagree across render-thread modes on 119/120 draw counts and 120/120 primitive counts. Safe medians were 9,553.5 calls and 1,326,984.5 primitives, Separate medians 9,549.5 and 1,326,334. Offsetting Separate counters by one row reduces the largest differences substantially but does not explain all differences. No full-route pixel or geometry equivalence is inferred.

CPU pressure (10-second average) was 0.00% in every in-route monitor sample. CPU tests and compilation on the other cluster were active. The rows use nearest-rank P95 and FPS calculated over the entire 120-frame sample. Over both orders, 99/240 Safe intervals and 0/240 Separate intervals exceeded 16.67 ms. The two short local runs cannot establish 60 FPS across the game or on other platforms. Godot retains its Separate instability warning.

Reproduce with one fresh absolute XDG profile per run and the same Weston/X11 setup. For an explicit Safe control, insert --render-thread safe before --script.

```sh
tools/run_local_x3d.sh --display-driver x11 --rendering-driver opengl3 --fixed-fps 60 --script res://tools/station_frame_times.gd -- --bakery --drive --frames=120 --performance-settings --view-100 --scale-3d-75 --short-sun-shadows --no-adaptive-graphics --warm-equipment --no-radio --require-focus --csv="$OUT/frames.csv" --image="$OUT/end.png"
```
