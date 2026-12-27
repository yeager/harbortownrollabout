# Station roof sign occlusion

The [root screen](current-main-station-root-screen-20261227.md) attributed 494 draws to a parked ice-cream van. At frame 90 removing all its visible mesh children cut draws from 6,916 to 6,422 with identical pixels. At 71.23 m from the camera, all eight corners of the van's world bounds projected through a solid roof sign. No van detail or viewing range needed to change.

The candidate adds four box occluders inside the four opaque roof signs when building occlusion is active. Each 5.25 × 0.93 × 0.14 m panel contains a 5.15 × 0.83 × 0.07 m box. The default 18 cm perimeter inset saved only 390 draws at frame 90. The 5 cm inset is specific to these square-edged panels. The building_occlusion test checked all eight corners against every face, the material opacity and shape sizes, with 30 baseline and 34 candidate occluders.

## Station drive

Use separate fresh absolute XDG directories per run with Linux AMD Godot NG 26443087b. Add --station-sign-occluders after the separator for the candidate and write separate CSV files.

```sh
godot-4.8 --rendering-method gl_compatibility --resolution 960x600 --windowed \
  --script res://tools/station_frame_times.gd --fixed-fps 60 --render-thread safe -- \
  --drive --performance-settings --no-adaptive-graphics --view-130 --short-sun-shadows \
  --scale-3d-75 --frames=180 --no-radio --fixed-traffic-paint --dry-night --require-focus \
  --csv=/absolute/path/drive.csv
```

All 180 focused frame pairs matched in position and graphics settings. Player checksum 4016279594 and traffic trajectory 3530437085 matched. Draw calls fell on 154 frames and increased on none. Paired savings were 204 median, 279.14 mean and 777 maximum. Primitive savings were 8,057 median and 10,523 mean. Background activity excludes these drives from timing comparisons.

A separate local probe toggled only the four occluders at three stops. After twelve settling frames, six consecutive renders had stable counts. Disabling the boxes restored the original counters. Original, enabled and restored images matched byte for byte at each stop.

| Frame | Original draws | With signs | Original primitives | With signs |
| --- | ---: | ---: | ---: | ---: |
| 45 | 7,964 | 7,883 | 596,189 | 591,195 |
| 90 | 6,916 | 6,245 | 519,542 | 501,736 |
| 180 | 5,140 | 5,140 | 503,131 | 503,131 |

## Timing decision

Keep the option disabled by default. A separate local comparison held frame 90 and switched the same four occluders off and on. Both states warmed once before ABBA, with 20 settling and 90 focused post-draw intervals per block. The 30-second preflight and 40-second PID-aware CPU and memory checks passed on logical CPUs 6, 7, 22 and 23. All four images matched, as did their respective frame 90 counters.

Individual blocks measured 127.19, 141.42, 106.13 and 137.05 FPS. With the slow third block retained, original and candidate averaged 131.94 and 121.26 FPS. Median intervals improved from 7.310 to 7.158 ms but p99 worsened from 12.02 to 17.43 ms. Three reverse-order preflights rejected host pressure. The result supports a diagnostic option only. A future production decision requires a quiet paired moving-route comparison that accounts for the variation in frame times.

## Comparing Station draw counts

Run the following command against standard Station CSV files and their corresponding single-run logs.

```sh
python3 tools/compare_station_draws.py original.csv original.log signs.csv signs.log
```

The check requires matching player and traffic checksums, focused sequential samples, matching recorded positions and graphics settings, and equal column names. It cannot verify that a supplied log belongs to the corresponding CSV. Keep each pair together. Positive savings mean the second run submitted less work. This tool deliberately excludes timing conclusions, which require separate CPU and memory checks.

## Moving-route timing follow-up at df8f3545

Four fresh Linux AMD runs used the settings above and the same locked engine. The local timing wrapper added synchronization before and after the drive to check pressure on CPUs 6, 7, 22 and 23 for 30 seconds before launch and 40 seconds with the game PID. Failed preflights were excluded before launch. The four measured drives passed both checks. All 720 frames retained focus. Position, recorded graphics settings, path and traffic checksums and the final PNG matched.

| Run | FPS | p95 ms | Frames over 33.33 ms |
| --- | ---: | ---: | ---: |
| Original | 56.57 | 21.164 | 2 |
| Signs | 62.00 | 19.574 | 2 |
| Signs | 48.53 | 32.084 | 7 |
| Original | 61.03 | 19.425 | 1 |

The paired median savings reversed from +1.393 to −2.042 ms despite median draw savings of 242.5 and 234.5 respectively. Across 360 frames per state, reciprocal mean frame times yielded 58.72 FPS original and 54.44 with signs. Pooled p95 increased from 20.983 to 30.065 ms. Leave sign occlusion disabled. These runs do not establish a consistent speedup or a Windows result.
