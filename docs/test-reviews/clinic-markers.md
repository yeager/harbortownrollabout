# Clinic safety markings

The west approach profile attributed 287 draws to the clinic import at frame 120. Inspection after window installation found 20 identical opaque markers at two depths per entrance. Keep the four transparent doors and panes separate. Reuse the same marker mesh and material with all 20 local transforms in one MultiMesh per clinic. The roof strainer bars have different lengths and are excluded.

## Continuous drive

[Frame samples](clinic-markers.csv) against e3dd6308 on AMD Linux, pinned Godot NG 26443087b, Compatibility, eight llvmpipe workers at 960 × 600. Each process used fresh XDG paths and a copy of the same shader cache. The candidate probe applied the existing grouping function to the 140 markers immediately after starting the city. Both player and traffic paths matched (4250739209 and 2178687816). All four final screenshots were RGB-identical.

| Run | Mean ms | Median ms | p95 ms | FPS | Median draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Original A1 | 74.17 | 75.60 | 83.22 | 13.48 | 4464 |
| Grouped B1 | 73.28 | 75.71 | 83.57 | 13.65 | 4412 |
| Grouped B2 | 73.52 | 74.73 | 84.40 | 13.60 | 4412 |
| Original A2 | 72.45 | 73.78 | 81.15 | 13.80 | 4464 |

The paired draws fell in all 300 comparisons, by 10–67 per frame. The mean across the two runs was 73.31 ms originally and 73.40 ms grouped. Frame timing varied with run order and the tail was slightly slower in both grouped runs. This supports a submission count reduction only.

Run the production script with these route options.

```
godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility --resolution 640x400 --windowed --script res://tools/station_frame_times.gd -- --vehicle=45 --west-clinic --view-130 --no-adaptive-graphics --daylight --no-radio --fixed-traffic-paint --drive --frames=150 --expect-trajectory=2178687816 --warm-equipment --engine-times --draw-scheduler --update-scheduler --min-drive-progress=15
```

## Installed version

A fifth drive with grouping in clinic installation and the unmodified station script reproduced 4,412 median draws with both checksums and the same final RGB image. Mean frame time was 73.46 ms and p95 was 89.48 ms. Check tail latency on hardware before inferring any FPS benefit.

The clinic window test passed headless and graphical checks for mesh faces, material identity and bounds. Graphical readback also verified the complete transform set. In a separate paused city process the test harness restored individual markers from fresh GLBs under the same immediate parents, then alternated originals and grouped strips. Moving the original nodes produced scene owner warnings in this temporary harness. All 140 markers were present. Three views of all seven entrances by day and night matched exactly in RGB at 960 × 760 after five settling frames each. [Example views](../verification/clinic-markers.jpg).
