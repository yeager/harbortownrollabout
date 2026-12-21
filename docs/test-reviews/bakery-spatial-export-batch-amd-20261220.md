# Bakery export batching trial (AMD Linux, 2026-12-20)

Exact game main archive `2e6a945a` and pinned Godot NG `a1e61e917` were used. Active game and engine trees were not edited. Candidate source and GLB remain under `candidate/` here; baseline is under `base/`. The isolated candidate modifies `tools/build_environment.py` to join bakery-only, single-material fixed meshes in 4 m world-AABB-center cells; named awning, glazed door, and sign remain separate. This differs from the previously rejected live `facade_batch.gd` trim trial, which selected zero bakery meshes.

The bakery GLB changed from 169 to 80 primitives and 161 to 72 meshes. Both exports contain 38,080 triangles and 28 materials with matching semantic material triangle totals. A source polygon count remained 20,096; nearest world-space vertex discrepancy after joining was at most 0.0001002 m with coordinates quantized to 4 decimal places. Long 12.36 m siding and 12.24 m roof trim batches have the same maximum span as their individual original meshes; the other joined groups have shorter spans. Building collision is an explicit 13 × 8 × 11.6 m box in `scripts/main.gd`, and the separately created entrance geometry is outside this GLB.

Pinned GLES3 model-only 1280 × 800 front/side/high/far views with sun shadows gave 572→273, 456→214, 531→258 and 512→245 draws. Candidate pixel differences were 1,331, 1,144, 1,404 and 469 of 1,024,000. All four difference images were inspected: changes were sparse edges/trim, without missing facade or broad shadow. Raw images are `render-{base,candidate}/view{0..3}.png` and `render-diff-{0..3}.png`.

Full-game Bakery route used X11/OpenGL Compatibility, safe render thread, fixed 60 Hz, 100 m camera, 75% 3D scale, 24 m sun shadows, no adaptive graphics/radio. Both dry daylight and evening rain used 120 frames in A/B/B/A order, each from separate fresh absolute XDG profiles seeded from the same union Mesa cache. All runs had 120/120 focus, identical per-frame player positions and weather-specific traffic trajectory checksums, and byte-identical final PNGs across A/B within each weather. Dry median draws fell 6,530→6,495; rain 12,364→12,183.5. Candidate primitive medians rose slightly: dry 1,613,091.5→1,613,947 and rain 2,195,786.5→2,197,423.5.

| Weather | A1 median | B1 median | B2 median | A2 median | Paired savings A1−B1 / A2−B2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dry | 13.104 ms | 14.988 ms | 12.722 ms | 13.215 ms | −1.5625 / +0.6125 ms |
| Rain | 19.4515 ms | 19.5635 ms | 21.119 ms | 20.925 ms | +0.1625 / +0.0305 ms |

Union-seeded profiles added 0–6 Mesa cache files but changed existing cache contents/indexes. Frame p95 remained ~113–134 ms. The dry timing reversed between pairs; rainy savings were negligible. This does not establish a repeatable frame-rate gain. **Reject the candidate; do not promote the exporter change or GLB.** The cold-cache first run is retained as route/draw evidence only. No Windows FPS claim follows from Linux measurements.

## Reproduction and artifacts

The exact archive pair is `~/.cache/bakery-export-next/{base,candidate}`. The candidate builder was run as `blender -t 2 -b --factory-startup --python-exit-code 1 -P tools/build_bakery_candidate.py` in `candidate/`; that cache-only wrapper calls the changed `tools/build_environment.py` for just `bageri.glb`. The original game exporter builds the complete asset set. The model-only Godot project and script are `mini-{base,candidate}/review.gd`; use the pinned editor with `--rendering-method gl_compatibility --path mini-<variant> --script res://review.gd -- <absolute-output-dir>` after `--headless --editor --import --quit` import. Fresh absolute `XDG_DATA_HOME`, `XDG_CONFIG_HOME`, and `XDG_CACHE_HOME` were used for each import and render.

The full-game command, invoked sequentially by `~/.cache/bakery-export-next/run_warm_abba.sh`, was:

```sh
 taskset -c 0-7,16-23 env XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" "$bin" --rendering-method gl_compatibility --render-thread safe --fixed-fps 60 --path "$root/$variant" --script res://tools/station_frame_times.gd -- --bakery --frames=120 --view-100 --scale-3d-75 --short-sun-shadows --no-adaptive-graphics --no-radio --engine-times [--daylight] --csv="$root/warm-$weather-$run.csv" --image="$root/warm-$weather-$run.png"
```

`[--daylight]` was present for dry runs only; `profile` was a separate fresh absolute directory for each run, `bin` the pinned `~/.cache/pinned-lto-a1/none/bin/godot.linuxbsd.editor.x86_64`, and `root` `~/.cache/bakery-export-next`. Each profile received an identical copy of `mesa-union/`, assembled from the earlier cold-run profiles. Warm runs added 0–6 files to that 2,757-file seed and changed cache contents/indexes. Logs, CSVs, PNGs, profiles and import logs remain at that cache root. Only the isolated candidate archive contains the exporter/asset changes; no files were moved into the active game.
