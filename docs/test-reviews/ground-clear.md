# Clear ground shader experiment

Rejected against dc051de3. The [earlier footprint trial](ground-noise-footprint-rejected-20261221.md) targeted noise evaluation. This trial retained both noise scales and tested a uniform branch after wet darkening. With snow_cover <= 0 and is_grass false, the work lookup already yields zero and the smoothstep forces zero snow contribution. The candidate kept the wet roughness mix and bypassed the remaining snow, roof and grit work. The original source was restored.

## Paused scenes

Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers at 960 × 600. Switch the shader on 49 unique ground finishes in the west clinic drive. Two cycles per checkpoint, original, shortcut, plain, plain, shortcut, original. Six settling and ten measured frames per block. The plain diagnostic additionally set broad and grain to 0.5. Median block means in ms follow.

| Step | Original | Shortcut | Plain diagnostic | Pixels changed by plain |
| --- | ---: | ---: | ---: | ---: |
| 40 | 72.30 | 68.77 | 74.05 | 202921 |
| 80 | 111.19 | 105.68 | 94.22 | 205693 |
| 120 | 82.52 | 81.56 | 83.08 | 232880 |
| 150 | 76.49 | 76.10 | 73.78 | 222160 |

Original and shortcut RGB matched exactly at every checkpoint. Draw and primitive counts matched across all three variants within each checkpoint. Removing grain changed a large part of each frame without a consistent benefit.

A separate 960 × 760 scene combined road paint, grass, paving, ordinary ground, a sloping roof and triplanar grain. All 16 full images matched byte for byte with snow cover 0, 0.01, 0.22 and 0.85 crossed with wetness 0 and 0.7 and the work map off or on. The map used green and red ramps and a repeated blue gradient.

## Continuous drives

[150 samples per drive](ground-clear.csv) using the [clinic route and cache protocol](clinic-markers.md). Player checksum 4250739209 and traffic checksum 2178687816 matched in all four drives, as did endpoint RGB. All runs had 4,412 median draws.

| Run | Mean ms | Median ms | p95 ms | Median game update ms | Mean draw running ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Original A1 | 111.46 | 105.82 | 141.39 | 6.80 | 84.06 |
| Shortcut B1 | 74.57 | 75.61 | 84.88 | 4.88 | 55.62 |
| Shortcut B2 | 73.00 | 74.21 | 82.53 | 4.75 | 54.91 |
| Original A2 | 71.80 | 74.35 | 83.21 | 4.73 | 53.86 |

A1 had elevated game update time alongside other host activity and differed in draw count on 54 frames from each subsequent drive. Its apparent advantage for B1 is unreliable. A2 had a lower mean frame time than either candidate. No repeatable driving gain was established. Keep the existing shader and avoid repeating this branch on the same renderer without new evidence.
