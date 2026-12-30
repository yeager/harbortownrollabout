# Driving support filter

Baseline 68d28050. A 1,210-step seed 74 drive produced 160,254 obstacle candidates but only 859 projected overlaps. Replacing Rect2 intersection with scalar comparisons produced matching results and no useful time saving. Instead, remove breakable supports after selecting overlapping obstacles. Equal AABBs always have the same overlap result, preserving duplicate removal counts and relative order. Keep the original full list filtering for articulated vehicles because the trailer can travel outside the cab sweep.

Linux Godot NG 26443087b headless, CPUs 0–7 and 16–23. Hold mouse throttle from the default spawn at a fixed 1/60 s step. Alternate original and revised code ABBA BAAB and reverse the assignment in a second run. Discard ten warmups and measure 600 updates per variant per run. Median sweep filtering time in microseconds fell from 25 to 11 and 23 to 9. P95 fell from 41 to 18 and 38 to 16. Median script update time changed from 3160 to 3146.5 and 2983.5 to 2966.5 microseconds. This small CPU difference does not establish an FPS gain or Windows performance.

[Linux Compatibility replay](../verification/driving-support-filter.jpg) at steps 40, 180, 360, 600, 900 and 1209. All six 960 × 760 llvmpipe PNG pairs matched byte for byte. Player, traffic, walker and camera trace SHA-256 matched across the drive at e3ce1edab5bf8f1a82e39a88848f6577e48353e695d5fd7afd8f838d0c077bc7. The bumper contact, strike candidates, road damage resume and semitrailer scenarios passed.

## Steering

Baseline 63f6a864. For a changing footprint, reject separated boxes on the world X and Z axes before the breakable support lookup. Preserve the same clearance threshold and append moving traffic separately so traffic cannot be removed as street furniture. The full obstacle list used by trailer and forward sweeps stays intact.

Use the same seed and throttle as above with steering 0.26 × sin(2π × step / 120). Of 1,200 measured updates, 1,145 entered the turn obstacle section in each order. A helper called per obstacle barely changed the median (58 → 58 and 59 → 58 µs). Processing the lists in two calls reduced median time from 59 to 50 µs and p95 from 68 to 55 µs in both orders. These timings include obstacle gathering through oriented overlap handling. Full script median on those steps changed from 3057.5 to 3035 µs and 2981 to 2983.5 µs. No consistent overall gain was measured.

The bumper contact scenario now checks edge separation, repeated hits, ordering and source list size. It passed along with semitrailer, asymmetric shore clearance and practice driving.

[Steering replay](../verification/driving-turn-filter.jpg) at the same six steps. All PNG pairs matched byte for byte and the two traces both hashed to 916ecb6b06ec50e1afac04c4e8fec8a818196643f1caa7d440baf0173b048ae5. The vehicle remained at the crossing for the last two captures in both runs. The earlier straight-drive montage was also expanded to show the last two verified frames.

## Sweep projection

Baseline a8a29cfe, Linux NG 26443087b. Use a single native AABB spanning the city vertically (±10 km) to reject distant obstacles. Pad by 1 cm because AABB intersection excludes touching faces. Keep the inclusive Rect2 test for survivors. The bumper scenario checks corners, different heights, an outside gap of 1 mm, duplicate order and source preservation. It passed alongside semitrailer, asymmetric shore clearance and practice driving.

Replay 1,210 seed 74 fixed 60 Hz throttle steps. Compare ordered arrays for each captured query against the original loop. All matched across 168,958 candidates and 1,855 hits. Measure six passes per batch in ABBA BAAB order. The first two headless runs overlapped graphical testing and showed lower median filter time with substantial timing variation.

The [six camera positions](../verification/driving-support-filter.jpg) were recaptured before and after the change. Every corresponding Linux llvmpipe PNG was byte-identical and both simulation traces matched the straight-drive hash above.

After graphical testing, two more ABBA BAAB rounds gave median batch times of 90,715 and 59,024 µs (12.50 to 8.13 µs per query, about 35% lower). These isolate the filter and exclude scene rendering. Overall FPS and Windows performance remain unmeasured.

## Steering broad phase

Baseline 1018ec8f. Share the sweep column construction with steering and build it once per changed footprint for both static and moving candidates. The original 0.00001 m threshold still decides close calls. The bumper test compares ordered results with the original calculation for 6,144 seeded boxes, including 2,048 within 1 mm of the right boundary. Bumper contact, semitrailer, asymmetric shore clearance and practice driving passed.

Pinned NG 26443087b on Linux, headless seed 74 and the 1,210-step steering replay above. Alternate old and new candidate collection in ABBA BAAB order and invert the order on the second drive. After ten warmup frames, 1,145 updates in each drive performed the measured work. Both runs reduced the median from 22 to 15 µs and p95 from 24 to 17 µs. Total script medians changed from 2,996 to 2,980 µs and 3,008 to 3,010 µs. No consistent whole-update gain or Windows claim.

Fresh Linux Compatibility captures at the six steering steps matched byte for byte. Both simulation traces reproduced the steering hash above.
