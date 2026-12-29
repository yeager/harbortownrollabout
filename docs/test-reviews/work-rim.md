# Work truck steering rim

The retained change shares the original TorusMesh between work truck cockpits. Each wheel retains its own steering pivot and material override. Six paired 960 × 760 Sickla Udde views matched pixel for pixel in RGB. The steering test checked shared mesh identity and both grip radii on the parked and driven road marking, vacuum, timber and pump trucks. Rake checks passed for 32 road vehicles, nine imports and additional town equipment. Carrier clearance passed 184 poses. Bucket and container fixed-part tests passed.

A pinned Godot NG 26443087b headless microbenchmark built twelve rims and requested each rendering RID per block. In ABBA BAAB order separate construction took 2393, 1107, 901 and 903 microseconds. Sharing took 221, 6, 18 and 28 microseconds including first use. This only measures setup. No overall FPS or Windows claim.

## Rejected distance simplification

The following measurements and images describe an unshipped alternative. The steering test also checked index counts, face winding and close geometry during that trial. Two isolated moving-camera runs used 36 frames per block after ten settling frames. Average primitive count fell from 231,322 to 223,457 but throughput fell from 13.87 to 13.59 FPS in BAAB ABBA and from 14.60 to 14.40 FPS in ABBA BAAB. B used the coarser grids.

[Paired Sickla Udde views](../verification/work-rim.jpg) compare the old torus on the left with shared native mesh LODs on the right. The [cab reference](https://www.kleyntrucks.com/en/vehicle/details/308906/SCANIAG450) informed the check of roundness and grip thickness. This pass retains the existing proportions, plain spoke and material. Scores stay unchanged.

The old 64 × 32 torus submitted 4,096 triangles at every distance. The trial mesh keeps all close vertices and indices. Lower levels sample the same grid at 64 × 8, 32 × 8 and 16 × 4, including seam vertices. Thresholds are 0.0015, 0.006 and 0.024.

## District comparison

Pinned Godot NG 26443087b on Linux Compatibility, llvmpipe with eight workers, 960 × 760. For each pose, ABBA BAAB with three warm-up frames and four timed frames per block. The close view had eight pixels differing by one RGB level. At most eight exterior pixels per view changed by over 15 levels. The last camera clips the opposite verge, leaving the cab visible. Total submitted primitives include shadow passes.

| View | Original primitives | Revised primitives | Original mean ms | Revised mean ms |
| --- | ---: | ---: | ---: | ---: |
| Cockpit | 360280 | 360280 | 92.38 | 97.02 |
| Window | 575226 | 569082 | 155.82 | 159.85 |
| Front | 574338 | 568194 | 163.63 | 185.39 |
| Front quarter | 550658 | 543490 | 146.78 | 145.22 |
| Side | 569178 | 562010 | 137.86 | 138.36 |
| Far side | 579062 | 571894 | 125.89 | 123.98 |
