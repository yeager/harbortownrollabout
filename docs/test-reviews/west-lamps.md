# Streetlamp geometry on the western approach

The earlier draw breakdown at frame 120 counted 45,752 primitives from world spheres. The 137 breakable streetlamps use two shared spheres for their metal housings and illuminated diffusers. The old pair used 528 and 432 triangles, including collapsed triangles at the poles. The experimental pair retains those original near meshes and switches to 144 and 96 triangles at distance. The second index buffer uses every second meridian and keeps both latitude rows nearest the equator. Materials, lamp positions, shadows and light range are unchanged.

## Paused route checks

Linux Godot NG 26443087b, Compatibility, llvmpipe with eight workers, Xvfb 960 × 600. A restored the previous two SphereMesh resources on the same 274 parts. B used the new shared meshes. Each checkpoint used three ABBA cycles. Each block settled for six frames and timed ten. Times are medians of six block means per variant. Pixel counts compare saved RGB values, with the last column counting pixels where any channel changed by more than 30 levels.

| Frame | A ms | B ms | Draws both | Primitives saved | Changed pixels | Above 30 |
|---|---:|---:|---:|---:|---:|---:|
| 40 | 98.90 | 95.51 | 3532 | 10080 | 41 | 0 |
| 80 | 124.49 | 120.16 | 4745 | 12960 | 56 | 7 |
| 120 | 120.81 | 115.88 | 4497 | 11520 | 187 | 12 |
| 150 | 113.52 | 109.46 | 5134 | 9360 | 34 | 3 |

The brightest differences are at small silhouette edges. The lit strips are still visible. Each crop is centred on the largest channel change and enlarged four times.

![Frames 40, 80, 120 and 150 from top to bottom, original left and revised right](../verification/west-lamps.png)

## Continuous drives

Each run used fresh XDG paths with an identical initial Mesa cache and CPU affinity 0–7,16–23. The control restored the original shared meshes after game start, before warmup. The candidate used a temporary game patch with the unchanged station benchmark. The route flags were

```
--vehicle=45 --west-clinic --view-130 --no-adaptive-graphics --daylight --no-radio --fixed-traffic-paint --drive --frames=150 --expect-trajectory=2178687816 --warm-equipment --engine-times --draw-scheduler --update-scheduler --min-drive-progress=15
```

| Run | Mean ms | Median ms | p95 ms | FPS | Mean primitives | Mean draw running ms |
|---|---:|---:|---:|---:|---:|---:|
| A1 | 133.77 | 137.28 | 165.34 | 7.48 | 707370 | 101.00 |
| B1 | 171.82 | 177.31 | 228.23 | 5.82 | 696152 | 124.93 |
| B2 | 181.84 | 174.78 | 227.13 | 5.50 | 696193 | 128.95 |
| A2 | 183.10 | 179.28 | 231.88 | 5.46 | 707496 | 136.29 |

[Frame samples](west-lamps.csv) cover 600 frames. Traffic checksum 2178687816 and player checksum 4250739209 matched throughout. The candidate saved about 11,260 primitives per frame. The first pair slowed down and the second improved by only 1.26 ms. Concurrent CPU work varied and the control means differed by 49.33 ms. The real-time benefit is inconclusive. The temporary patch passed 285,600 streetlight state comparisons including a separate diffuser outage and repair check.

The game retains the original spheres. For a quiet-host retest, use the same flags above with the pinned engine and add `--experimental-lamp-lod` to the candidate runs only. The benchmark substitutes both meshes after startup. Check for 274 parts and two shared meshes. Confirm close and night views before considering a gameplay change.

A separate 150-frame validation of the benchmark flag matched both trajectory checksums and produced a byte-identical final PNG to B1.

## Night silhouettes

The [night comparison](../verification/west-lamps-night.png) uses two groups of three columns. Each group shows the original spheres, the .025 experiment and the delayed .05 experiment. Rows use longitudinal offsets of 1, 3, 6, 9, 12, 16, 24 and 32 m. These are native 150 × 100 centre crops from 960 × 760 Linux Compatibility frames on llvmpipe. The first row looks directly into the illuminated diffuser.

With seed 74 and time mode 1, freeze the city, hide the UI and parked cars and aim at the diffuser at (-500, 4.324, -43.08). Set vertical FOV to 39 degrees and far distance to 50 m. For offset d, place the camera relative to the diffuser at (-.52d, -min(.51d, 2.7), d) on the left and (.05d, -min(.51d, 2.7), -d) on the right. Refresh streetlight distance and allow six rendered frames per view.

Against the original, 19 pixels across the 16 crops changed by more than 30 levels in any RGB channel at .025. At .05 only one did, in the oblique 24 m crop. A separate .0125 trial changed 16 such pixels at each of 6 and 9 m in the oblique view. Avoid that early transition. Static captures cannot rule out shimmer in motion.

For the delayed trial, add `--experimental-lamp-lod-late` to the drive flags above. One delayed run followed by one control covered 150 frames each with the same player and traffic checksums as above. The delayed run substituted 274 parts using two shared meshes. Mean primitives fell from 706,143 to 695,287. Median draws stayed at 4,404, with differences on 26 individual frames. The final images differed at 34 pixels, three by more than 30 levels.

Control versus delayed mean frame time was 77.19 versus 75.58 ms, median 76.39 versus 76.90 ms and p95 101.26 versus 85.73 ms. CPU pressure varied and the median moved in the opposite direction to the mean. This single pair supports a geometry reduction only. Gameplay still uses the original spheres.
