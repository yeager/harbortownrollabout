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
