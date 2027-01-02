# Fixed ambulance fittings on the station approach

The [earlier grouping](ambulance-trim-grouping-20261213.md) predates the current vehicle fleet. A fresh run of `tools/start_draw_inventory.gd -- --day --drive-steps=360` on f4c2a934 attributed 944 of 12,996 draws to the player, including shadows. Hiding and restoring the player restored the counts exactly.

## Comparison

Linux AMD Radeon integrated graphics, Godot NG 26443087b, Compatibility, private Weston window at 960 × 760, VSync off. Seed 74, 60 warm-up ticks followed by 360 throttle ticks at 60 Hz. Hold the city at that point, disable the HUD and adaptive resolution. Retain the source parts for measurement. Construct the previous exterior batch from the same parts with the f4c2a934 helper and alternate it plus the individual additions against the candidate using layer masks. Keep traffic unchanged within each run. Discard eight frames after each switch, measure the next twelve, and repeat in ABBA BAAB order. Rates use total frames divided by elapsed time. Only compare within each run. These are frozen rendering samples under shared system load. They do not measure live driving or Windows performance.

Adding 35 parts including the chrome reflectors reduced median city draws from 12,867 to 12,801 but increased submitted primitives by 1,280. The driving image matched exactly. Only seven of sixteen pairs improved in elapsed time, with aggregate throughput falling from 15.56 to 14.68 FPS. Reject that combination. Preserving each imported detail level still lets the combined bounds change when the renderer selects it.

## Handles, surrounds and door reflectors

Keep the chrome separate. Add six handle components, six fixed lamp surrounds and four door reflectors to the existing black and green surfaces. The stock player and traffic ambulances now group 182 exterior parts and 16 interior fittings each. This does not change the separate fitted ambulance van.

| View | Median draws | Median primitives | Mean GPU ms | FPS | Faster frame-time pairs |
| --- | --- | --- | --- | --- | --- |
| Driving | 12,867 → 12,837 | 1,788,339 → 1,788,723 | 37.00 → 37.58 | 22.40 → 22.52 | 8/12 |
| Front, camera offset (7, 2.4, 3) m | 4,241 → 4,212 | 721,961 → 723,845 | 12.05 → 11.30 | 66.10 → 67.57 | 6/12 |

Keep this for the draw and moving-node reduction. The small mean FPS differences are inconclusive. In a separate headless comparison of two moving bodies with the previous and current helpers, using the motion profiler's 40 blocks of 300 frames on CPU 6, mean microseconds fell from 54.74 to 52.11 and from 54.48 to 53.14 with reversed order. Medians were mixed at 51.20 → 53.10 and 53.88 → 52.85.

The 960 × 760 driving images matched pixel for pixel. The front and opposite side views had 17 and 4 pixels respectively with any channel changing by more than eight levels. No visible trim loss in the paired images. The fittings test compares 99,228 exterior triangle corners, material assignments and imported detail levels against the individual meshes. Wheel bolts and calipers passed on both ambulances.
