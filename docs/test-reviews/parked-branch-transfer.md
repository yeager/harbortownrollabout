# Background parking setup cost

At 4f099380 the main thread copied each wheel from its parked host into a temporary fitting rig. Parking then copied the drawable parts again, along with the decoded shell and any roof bar, immediately before freeing the rig. The new path transfers those branches to the parked exterior. It computes the local pose before detaching each branch. The host retains its own wheels and parking from a live driving rig still makes independent copies. The vacuum truck has a dedicated path.

## Repeated builds

Godot NG 26443087b on AMD Linux, isolated profiles, seed 74 and the published vehicle directory. Load the city, stop automatic updates, stop the background decoder and compare both script versions with the same selected keys. Decode each four-wheel body once outside the timed interval. For each car, show the bay and alternate 34 calls to `_build_bay` on the same packed scene. Use ABBA BAAB repeatedly with A for copies and B for transfers, then repeat in a fresh launch with the order inverted. Exclude the first two builds for each body. Replacement of the previous exterior is inside the timer.

Across 20 bodies, the [sum of individual median setup times](parked-branch-transfer.csv) fell from 18.474 to 14.670 ms and from 19.637 to 15.126 ms. Each car normally loads separately. The pickup took 2.369 → 1.490 and 2.849 → 1.762 ms. The rally coupe took 3.914 → 2.305 and 4.015 → 2.441 ms. The SUV regressed by 0.115 ms in the first run and improved by 0.101 ms in the second.

Both launches matched 486 descendant records by path, local transform and visibility, including applicable layers, shadow settings, LOD bias, surface and vertex counts, material classes and names, and instance counts.

## Visual and gameplay checks

Linux Compatibility with llvmpipe, daylight, adaptive resolution disabled, 960 × 760, 48° vertical field of view. Place each car at road height at XZ (−130, 2.35), yaw −90°. Compare the same camera from the front quarter and beside the first wheel after three draw frames. OpenCV found zero differing RGB pixels in all 40 pairs. The [gallery scenario](../../tests/vehicle_gallery_drive.gd) checked branch identity, 21 parked bodies and 44 driving choices including parking from exterior and cockpit views for eligible vehicles.

## Driving stress test

For the second comparison, clear each previous exterior outside the timer, disable automatic bay scans, hold the accelerator and run ten warmup updates. Time one build and one game update at a fixed 1/60 s step. Use the same orders and exclusions as above. This deliberately forces a build every update, well above the usual frequency. Each order has 320 measured updates per variant.

| Order | Mean build ms A → B | Mean build plus update ms A → B | Reduction including update |
| --- | ---: | ---: | ---: |
| Normal | 1.957 → 1.684 | 9.346 → 9.126 | 2.36% |
| Inverted | 1.689 → 1.450 | 7.841 → 7.504 | 4.29% |

Both orders travelled 71.88 m with the same player, road traffic and tram road car trace. Host load varied between launches, so compare within rows. These headless runs measure CPU cost during setup. Ordinary rendered FPS, GPU time and Windows performance remain unmeasured.
