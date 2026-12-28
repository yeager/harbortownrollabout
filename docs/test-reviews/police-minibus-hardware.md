# Police yard minibus hardware

Decision on b8194d98 — retain the original renderer. The [station approach](station-drive-draws-20261227.md#police-yard-display-vehicles) barely exposed the yard. On the [townhouse route](townhouse-occlusion.md), hiding and restoring just the direct minibus body children changed 4,509 draws to 4,151 and back to 4,509. The patrol car body accounted for another 332 draws in that pose. Counts include shadow passes.

## Experiment

Merging 309 opaque minibus parts into 13 surfaces took 44 ms in one probe. It changed up to 713 RGB pixels in a close rear view. A narrower selection of spokes, step treads, hinges, headrest posts, vent and grille slats merged 120 parts into four surfaces in about 21 ms. It preserved base triangle counts and retained imported detail levels, but their transitions were no longer independent. Close rear views still differed by up to 259 pixels. Leave lights, glazing, retroreflective film, tires and lettering outside this selection.

A temporary distance switch used the original parts inside 25 m and grouped hardware beyond 30 m. The existing parking distance limits retained ownership of layers. Gate access, minibus clearance, patrol jobs, the seven parked models and native index tests passed. The switch and the production changes were removed after measurement.

## Timings

Godot NG 26443087b on Linux, Compatibility, llvmpipe with eight workers, Xvfb 960 × 760. Paused daylight city with a 56 m far plane. Look at (-31.2, 2.7, -38) and move x from -43.2 to -19.2. Elevated y and z are 8.7 and -59. Street y and z are 2.7 and -56. Each block holds the first pose for 12 frames then measures 24 steps. A uses individual parts. B uses the group. Each row has 96 samples per variant. The first run used ABBA BAAB after 40 stationary frames. The switched version ran BAAB ABBA after stationary warm-up and two untimed sweeps. The measured intervals exclude CPU camera setup and explicit switching.

| Path and run | Draws A → B | Mean ms A → B | Median ms A → B | p95 ms A → B |
|---|---:|---:|---:|---:|
| Elevated, initial | 5429 → 5313 | 78.51 → 71.22 | 74.66 → 73.05 | 94.95 → 89.14 |
| Street, initial | 6401 → 6285 | 77.18 → 76.21 | 74.30 → 75.17 | 101.56 → 101.38 |
| Elevated, switched | 5466 → 5350 | 70.63 → 71.30 | 69.57 → 70.18 | 86.05 → 89.28 |
| Street, switched | 6440 → 6324 | 60.67 → 64.04 | 59.82 → 64.74 | 82.17 → 77.19 |

[Day, yard and night captures](../verification/minibus-hardware-views.jpg) show why this is primarily a hidden geometry test. The van is behind the buildings on the timed paths. Forty switched RGB pairs matched exactly across the two timed routes, the rear of the row and both ends of the vehicle by day and night. In a separate nighttime sweep from 23.1 to 32.1 m and back, four of 20 pairs differed by one or two pixels, including one pair with the switch still off. The two visibility changes took 346 and 106 microseconds on the script side.

## Repeat the hardware comparison

Run [the isolated experiment](../../tools/minibus_hardware_cost.gd) in the full city. It groups the same parts after startup only for the test. The gameplay code remains unchanged. Each timed path first runs two untimed blocks, one per representation. Run sequentially, with a fresh XDG tree per invocation and the same shader warm-up policy. The final field on each TRIAL line is the draw array, preceded by the frame intervals in milliseconds. Use a separate launch for RGB comparisons.

```bash
for variant in --forward --reverse --images; do
    run=$(mktemp -d)
    XDG_DATA_HOME="$run/data" XDG_CONFIG_HOME="$run/config" XDG_CACHE_HOME="$run/cache" \
        godot-4.8 --rendering-method gl_compatibility --audio-driver Dummy --windowed \
        --resolution 900x720 --script res://tools/minibus_hardware_cost.gd -- "$variant"
done
```

The checked-in tool matched all 48 RGB pairs on these two paths. Its separate reverse run used the same eight-worker llvmpipe setup with a warmed shader cache. Preparing the group took 22.93 ms. Elevated mean frame time changed from 94.65 to 94.83 ms and street mean from 82.29 to 81.91 ms. Street p95 increased from 99.73 to 105.47 ms. Compare within each launch because absolute timing varied between processes. Saving 116 draws consistently did not produce a repeatable frame time improvement. Revisit only with a cheaper preparation path or evidence from a draw-bound hardware renderer.
