# Excavator clearance

Turning and driving each call `_crawler_clear`. Use the crawler's projected world AABB to select nearby building and roadside slots. Keep exact 3D intersections, the excavator's own wall exclusion and all dynamic checks.

On Linux Godot NG 26443087b, compare the original f8d48d9b function and the indexed function in one headless scene with seed 74 and processing paused. Sample a 40 by 40 grid around the starting position with offsets from -20 through 19 metres on each axis and yaw increasing by 0.157 radians per sample. All 1,214 clear and 386 blocked results agreed.

Restore the starting transform and sweep heading in 0.031 radian steps. Alternate old/new/new/old batches of ten checks, discarding 40 warmup headings before measuring 400. Median cost per query fell from 127.4 to 26.6 microseconds and p95 from 128.9 to 27.6. This measures collision CPU cost only. Whole-frame and Windows performance remain unmeasured.

Both excavator_gravel_job and excavator_resume passed. Paired 960×760 Compatibility captures on llvmpipe showed matching initial vehicle placement and yard framing with pixel differences.
