# Eastern apartments on the clinic road

The [warehouse sightline](warehouse-standby.md#west-clinic-sightline) established a benefit for one western apartment. A four-position screen of the remaining three sites found a large drop near x = -407 when all three were active. The northern home at x = -468 showed no repeatable individual benefit there. Keep it optional. Use both x = -378 apartment cores when building occlusion is enabled. The registered boxes stop 18 cm inside the solid plaster. The camera guard covers each site.

## Drive comparison

Compare 1fa7708d with the two additional cores on Linux Godot NG 26443087b, Compatibility, Xvfb 960 × 600, Mesa llvmpipe with eight workers. Use fresh profile directories and identical warmed shader cache seeds. The four measured launches used the same station_frame_times script with the west clinic midpoint moved from -475 to -392. The permanent route selects this midpoint separately. Pass these options after the engine separator and supply a distinct CSV and screenshot path per run.

```
--vehicle=45 --clinic-east --view-130 --no-adaptive-graphics --daylight --no-radio --fixed-traffic-paint --drive --frames=150 --warm-equipment --engine-times --draw-scheduler --update-scheduler --min-drive-progress=15
```

| Run | Mean ms | p95 ms | Peak ms | Mean draws | Mean primitives |
|---|---:|---:|---:|---:|---:|
| Original A1 | 109.55 | 140.31 | 425.40 | 4444 | 641852 |
| Two more cores B1 | 91.04 | 109.77 | 400.44 | 2684 | 469822 |
| Two more cores B2 | 91.66 | 109.72 | 389.27 | 2684 | 469822 |
| Original A2 | 102.44 | 133.52 | 409.28 | 4444 | 641854 |

[Frame samples](clinic-east.csv) show 39.6% fewer draws, 26.8% fewer primitives and 13.8% lower mean frame time. Five of 300 candidate frames exceeded 250 ms, down from ten. No run sustained 30 FPS. Hardware GPU and Windows performance remain unmeasured.

The four drives matched at every sampled player position and in the final RGB image. Player path checksum 317379155 and traffic trajectory checksum 1527589459 matched across all runs.

## Verification

The permanent --clinic-east replay matched both checksums and the original PNG byte for byte. Pairing it with --west-clinic was rejected. The building_occlusion scenario checked 126 occluders and all three default apartment sites. The stockholm_occlusion_core scenario checked four variants at three rotations.

In tests/building_occlusion.gd the --east-north-views and --east-south-views passes each compared 42 images with the respective core off, on and off again. All pixels matched. Draw totals were 65,835 / 37,214 / 65,847 for the north and 65,072 / 41,173 / 64,662 for the south.
