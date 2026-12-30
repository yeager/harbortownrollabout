# Villa occlusion

Baseline 92b3baec. Each painted timber wall is a closed BoxMesh with decorative windows on its exterior. Four box occluders sit 18 cm inside those solids and exclude the porches, attics and projecting bay. The shared camera guard disables occlusion when a camera approaches or enters a core. The existing graphics setting controls the feature.

The earlier [far-plane regression](godot-occlusion-far-plane-fixed-20261212.md) concerned a roof near the clipping plane. This change uses no roof geometry. The checks below cover nearby houses and distant scenery with the current pinned build.

## Visual regression

Run tests/building_occlusion.gd with `-- --villa-views` in a fresh desktop Compatibility profile. The camera looks at each wall center from four positions, with 55° vertical FOV and a 95 m far plane. The run verifies camera entry for each building and compares the full pixel buffer with the four occluders disabled, enabled and disabled again. [One side view per lot](../verification/villa-coverage.jpg) from the preliminary test shows the enabled result.

Godot NG 26443087b on AMD Linux with llvmpipe and eight workers reproduced the preliminary results in the integrated test. All 16 positions matched byte for byte. Draws totaled 35,005 → 21,934 → 35,005, down 37.3% in this set. Front views looking out of town saved at most six draws. The largest saving was 2,144 draws beside Villa 14. The headless building test checked 135 occluders. The camera guard and villa scenarios also passed.

## Moving camera

The camera began 11 m east and 2 m north in local coordinates relative to the second core, aimed at its center. After twelve warmup frames, eight blocks ran in ABBA BAAB order. A disabled just the four villa occluders. Each measured block moved the camera right by 8 cm per frame for four frames and returned over four frames. The simulation was frozen. This measures rendering and excludes ordinary simulation and camera guard update costs.

An initial run with three settling frames averaged 167.84 ms off and 128.41 ms on, but overlapped the visual run. A separate repeat with six settling frames gave the following block means in ms.

| Mode | Block means | Mean |
| --- | --- | ---: |
| Off | 100.27, 131.26, 80.31, 79.76 | 97.90 |
| On | 97.24, 73.00, 69.80, 60.43 | 75.11 |

The repeat averaged 23.3% lower frame time at this selected location. Variance was high. The first three measured frames immediately after enabling still had the baseline draw count. Continuous coverage averaged 1,274 draws versus 3,886 without coverage. The visual test therefore now settles 16 frames at the start of each pass. No citywide, hardware GPU or Windows speedup inferred.

The final 16-frame settling run again matched every pixel across all 16 positions. Totals were 35,047 → 21,385 → 35,058 draws, a 39.0% reduction relative to the first pass.
