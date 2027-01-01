# Pedestrian update attribution — 2026-12-27

An isolated AMD Linux instrumentation run used the **older `/home/yeager/Dokument/ChatGPT/Axel spel` checkout** at `038beba7` with pinned Godot NG `26443087b`. The authoritative game checkout is `/home/yeager/Dokument/ChatGPT/Harbortown Rollabout/source`; this run does not establish current-main operation counts. Neither worktree was edited. A 130-update-frame headless drive produced identical player displacement, road and tram traces in clean and instrumented copies, with no script errors.

`_near_parked_vehicle` ran 2,765 times but entered only 357 parked-slot candidates; the existing broad phase rejected all of them. `_foot_height` ran 3,285 times (all road branch), while `_animate_steps` ran 2,860 times (1,950 full poses, 910 offscreen, 260 pushing poses). This route does not justify another parked-footprint scan optimization. The other call counts do not identify a safe, dominant subpath.

Instrumentation and concurrent host load prevent a frame-rate conclusion. No code change was made. The patch, exact traces and logs remain in `/home/yeager/.cache/ht-pedestrian-attribution-20261227/RESULT.md`. Reprofile a focused subpath before making a pedestrian performance edit. Linux counts do not establish Windows performance.

## Direct head tilt

On the active Harbortown Rollabout checkout at 7c671efe, walking actors restored each head part to upright before applying the next tilt. Keep the original basis until the lean ends, the pose is skipped or the delta is zero. Restore the jacket separately before computing shoulder yaw.

Linux headless Godot NG 26443087b, CPUs 0–7 and 16–23, fresh XDG paths per launch. Use tools/update_phase_profile.gd with --drive --samples=960. Extend the drive hash with each walker_data actor's local transform followed by each gait upper_body key's local transform in iteration order, after the update timer. All four runs matched over 98.54 m with 16 vehicles and ten warmup steps included (hash a9199e147e64164bcf2058d5ec58699108633b9d1fda181fecfc07dd80a99ef6).

The separate baseline and candidate processes measured 726 and 754 µs median for pedestrians. To control for changes in host speed, temporarily keep the original advance function alongside the candidate and switch all actors together by frame number modulo four. Reverse the order on a second launch. Each implementation covers 480 samples per run.

| Order (A original, B direct) | Median A/B µs | p95 A/B µs | Total A/B ms |
| --- | --- | --- | --- |
| ABBA | 735 / 726 | 810 / 789 | 357.345 / 352.022 |
| BAAB | 735 / 725 | 796 / 789 | 356.681 / 351.850 |

The paired results support a small CPU saving within the pedestrian update. Separate runs did not establish an end-to-end speedup. No hardware FPS or Windows conclusion follows.

After 300 fixed driving steps, the driving image, four close pedestrian views and traffic trace matched byte for byte in software OpenGL. The gait grip, player gait and quay walker tests passed, including repeated tilt followed by offscreen or zero-delta restoration.

## Combined head transforms

Baseline 273801d1. While leaning, set each head part's basis and position through one local transform. Keep the existing jacket rotation, shoulder swing, pelvis and upright restoration paths. Two preliminary benchmark launches failed to select the comparison function and were discarded. The working harness preloaded the gait script and switched a static flag before each process step.

Pinned Godot NG 26443087b on AMD Linux, isolated profiles, CPUs 0–7 and 16–23. The seeded drive used 10 warmup steps and 960 measured steps at 1/60 s. Each implementation handled 480 calls per run. Time covers the entire pedestrian phase. A is the original, B the combined transform.

| Order | Median A/B µs | p95 A/B µs | Total A/B ms |
| --- | --- | --- | --- |
| ABBA | 734 / 726 | 926 / 907 | 364.496 / 359.829 |
| BAAB | 736.5 / 730 | 834 / 804 | 359.647 / 354.874 |

Both drives covered 98.54 m with matching simulation traces. Separate uninstrumented llvmpipe runs after 300 steps matched the driving view, four pedestrian close-ups and the vehicle trace byte for byte. This is a small Linux CPU saving. Hardware frame rate and Windows performance remain unverified.
Gait grip equivalence, player gait, quay walkers and fitted local portraits passed, including 270 grip states and off-camera recovery.

## Shared portrait motion

Baseline 2a91b0cc. The earlier combined transform change still applied the same tilt, translation and scale to three separate nodes. Selected fixed-hair pedestrians now attach the facial details and hair to Face at identity. Their neutral lips are already in the portrait, so these walkers also skip the invisible smile anchor used by player avatars. This reduces the number of upper-body nodes moved by the gait from 11 to 8. Drivers, avatars, Santa, wheelchair and rollator users keep independent hair and the old hierarchy.

Pinned Godot NG 26443087b on AMD Linux, isolated profiles. The paired headless test on CPUs 8–15 and 24–31 constructed two groups of 12 walkers using the same labels, coordinates and initial phases. Before timing, 400 frames of walking, running, stopping and reversing with intermittent off-camera updates matched the world transforms of each face, hair, eyelid, facial feature, jacket and trouser seat. Each block below timed 300 updates of 12 walkers at 0.021 m per step and 1/60 s. Results are medians of four block means per version in microseconds per group update.

| Order | Independent | Shared | Reduction |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 141.47 | 131.46 | 7.1% |
| BAAB ABBA | 153.04 | 133.98 | 12.5% |

In separate headless processes on CPUs 0–7 and 16–23, the seeded drive used 10 warmup and 960 measured steps. The pedestrian phase median went from 1.736 to 1.536 ms and p95 from 2.426 to 2.351 ms. The two processes experienced different background load, so use the paired test to estimate animation cost. The drive covered 98.54 m with 16 vehicles. The traffic and walker trace included face, hair, eyelid and facial feature world transforms and matched exactly (`5645ed8722902b7d6d8eb07670a63fd10f5fb16d0b1e46acc7004782398a71cf`). The four-car tram trace also matched.

After 300 fixed driving steps, Linux Compatibility with llvmpipe produced identical RGB pixels in the driving view and seven close-ups of the child, parent, jogger, walking neighbour, park visitor, pushchair user and first quay resident. The permanent grip test checks 240 paired portrait poses, including off-camera recovery. These measurements establish CPU savings in the walking solver. They do not measure hardware FPS or Windows performance.

## Ear alignment

Baseline 516f70a9, pinned Godot NG 26443087b on AMD Linux. The torso rotated the ear positions through its full lean but the face tilted by only part of that angle. For pedestrians with shared portrait motion, both ears now inherit the face transform. Converting the original fit into face coordinates preserves each mirrored basis and the individual face proportions. This removes two separately updated parts from each affected gait. Avatar and Tripo rigs are unchanged.

[Paired side views](../verification/pedestrian-ear-fit.jpg) show the original on the left of each pair. The child, jogger, neighbour with pushchair, parent, park visitor, first quay resident and walking neighbour use the same camera offsets after 300 steps. The last pair shows the driving view, identical across the full 960 × 760 RGB images on Linux Compatibility with llvmpipe. A separate trial removing ears under the bob left visible skin patches and was discarded. The abrupt hair edges remain a modelling issue. No quality rating change.

The gait regression checks the fitted transforms through 240 poses including skipped updates. The 270 grip comparisons, quay walkers and local portrait fitting also passed. Two separate 960-step headless drives with ten warmup steps matched traffic, tram and portrait traces over 98.54 m. The median pedestrian phase changed from 1.496 to 1.389 ms and p95 from 2.006 to 1.722 ms. Background load varied between processes. These are CPU measurements only and establish neither rendered FPS nor Windows performance.

For the paired comparison, two groups of 12 walkers used the original and revised construction blocks in one headless process on CPUs 8–15 and 24–31. During 400 steps of walking, running, stopping and reversing with intermittent off-camera updates, maximum displacement from the resting face-relative anchor fell from 3.397 mm to 0.004 mm across 24 ears. Face, hair, eyelids, features, jacket and pelvis transforms matched. Each timed block averaged 300 walking steps across all 12 actors. Median block times for ABBA BAAB changed from 137.24 to 128.95 µs per step and for BAAB ABBA from 135.19 to 126.19 µs.

## Typed limb references

Baseline 3257d2cb on AMD Linux with Godot NG 26443087b. A fresh seed 74 driving profile attributed 239 ms across 490 updates to the ordinary pedestrian loop's _animate_steps calls. A second instrumented run measured 241 ms there and 7.6 ms in the moving traffic loop of _on_foot_clear. Timers add overhead. Use these samples for prioritisation only.

The gait receives untyped arrays from character metadata. Resolve each leg or arm once as a Node3D before reading and conditionally writing its pose. The same transform and rotation comparisons remain in place. A separate trial also bypassed comparisons for moving joints. It produced a smaller total saving in one order and can send redundant notifications, so it was discarded.

### Paired pedestrian updates

Run tools/update_phase_profile.gd with --drive --samples=1200, local bodies disabled, fresh profile directories and CPUs 0–7 and 16–23. A temporary copy of the gait class selected the original or candidate advance method for all actors together. Time the entire pedestrian update for 600 steps per version after ten warmups. Hash the walker and upper body transforms, legs, shoes, palms and knee and elbow skeleton poses outside the timer alongside the player and moving traffic.

| Candidate | First eight measured calls | Median µs old / new | p95 µs old / new | Total ms old / new |
| --- | --- | ---: | ---: | ---: |
| Typed limbs | ABBA BAAB | 1442 / 1409 | 1745 / 1743 | 844.620 / 834.835 |
| Typed limbs | BAAB ABBA | 1391.5 / 1374 | 1804 / 1709 | 825.174 / 813.620 |
| Also bypass comparisons | BAAB ABBA | 1197 / 1176.5 | 1622 / 1588 | 687.282 / 673.287 |
| Also bypass comparisons | ABBA BAAB | 1412 / 1408 | 1815 / 1743 | 818.009 / 817.282 |

All four runs matched both hashes across 128.81 m, 16 city vehicles and four avenue vehicles. Total pedestrian CPU time fell 1.16–1.40% with typed limbs. This does not establish a rendered FPS gain or Windows performance.

### Pose verification

Two groups of twelve walkers matched exactly across 600 steps each, covering walking, running, stopping, reversing, pushing and intermittent skipped poses. Compared upper bodies, legs, shoes, palms and all knee and elbow skeleton poses. The player_gait, gait_grip_equivalence, quay_walkers and pedestrian_aid_wheels scenarios passed, including 270 grip comparisons and both quay pivot directions.

Separate stock and revised Linux Compatibility runs with llvmpipe advanced 300 updates at 60 Hz. The camera, player, traffic, walkers, limb and joint trace matched. OpenCV found zero differing RGB values across [eight views](../verification/typed-limbs.jpg) at 960 × 760. The 24 m camera limit isolates nearby characters. The parent is partly occluded and the drive view excludes the distant city, so these checks cover visible changes only.

### Isolated animation cost

A short four-block sample varied with order. Repeated with 40 blocks per version per order after 200 warmup steps. Each block averaged 300 calls across the same group of twelve walkers. Median group times in µs for the two orders were 112.23 → 112.91 and 110.91 → 109.93 while walking, 47.43 → 47.88 and 47.91 → 47.25 at rest. Copying metadata to typed arrays at construction instead gave 116.09 → 116.29 and 113.26 → 113.58 while walking. Retain the local references and the original metadata arrays. The isolated test showed no consistent improvement, so the small savings above apply only to the measured drive.

## Indexed upright poses

On e1d29fa2, the walking solver looked up each leaning head part in a dictionary and removed and reinserted the jacket on each posed step. Keep the saved orientations in upper-body registration order. During a lean, append newly registered attachments without recapturing tilted heads. Restore the jacket before calculating yaw and refresh its upright basis before applying the next lean. The arms and pelvis still use their own solvers.

### Walking cost

AMD Linux, pinned Godot NG 26443087b headless, CPUs 0–7 and 16–23. Start the game, disable regular updates and make two sets of twelve pedestrians with seed 74 and initial phases i/12. Use shared heads except at indices divisible by three. Compare the old and revised scripts on their own sets. After the pose checks below, warm each set for 200 updates. Each timed block averaged 200 group updates walking 0.021 m per step at 60 Hz. Repeat each eight-block order eight times. A is the original and B the indexed version.

| Block order | Median µs per group A → B | Mean µs per group A → B |
|---|---:|---:|
| ABBA BAAB | 195.08 → 168.79 | 201.74 → 174.56 |
| BAAB ABBA | 186.55 → 161.04 | 188.72 → 165.19 |

Median time for twelve walking poses fell by 13.5% and 13.7%. These are isolated animation measurements. Whole-frame and Windows performance remain unverified. An initial detached fixture leaked resources at shutdown and is excluded. The measurements above used normal scene startup and shutdown.

### Pose and route checks

All 7,200 paired updates matched exactly for upper-body, leg, shoe, arm and palm transforms and every knee and elbow bone pose. The 600-step sequence used 120 updates each at 0.024, 0.083, 0, −0.02 and 0 m per step. It included turning, paused and skipped poses, a walker pushing, repeated hip hinges and a new attachment at step nine. The grip regression also exercises fitting a portrait mid-lean and restoring both portrait and face.

Two fresh Linux Compatibility runs at 960 × 760 with five llvmpipe workers used daylight, seed 74, traffic colour offset zero, adaptive scaling off and full throttle. The player, camera, road traffic, walkers and gait upper-body transform trace matched through 1,210 fixed updates at 60 Hz. OpenCV detected zero differing RGB values at steps 40, 180, 360, 600, 900 and 1209. The player gait, grip equivalence, quay walker and local portrait scenarios passed. The portrait test passed both with an empty profile and with the local heads and walking rigs for Axel and Alma.

## Joint reuse trials

At 0bb3083d, trial A reused the hip rotation basis, knee and shoe references, a wrist damping factor and the solved shoe basis for the cuff. It skipped the second wrist rotation at zero running weight. Trial B also moved both wrist calculations before the off-camera return and reused the pelvis and jacket Euler reads.

Both matched the 7,200 paired updates above. For A, the 1,210-step route trace matched and all six 960 × 760 Linux software-rendered RGB captures were identical. Median group times fell by 3.42% and 6.79% for A and 2.55% and 3.14% for B. Measure the larger pedestrian phase before retaining either change.

Using the pinned Linux engine, the same CPU set and local bodies disabled, run update_phase_profile with driving enabled and 1,920 measured steps after ten warmups. In a private test copy, dispatch the two versions of advance for every actor in an eight-step ABBA BAAB cycle starting at frame zero, then repeat with the order inverted. Extend the traffic trace with walker transforms and upper-body poses. Each comparison has 960 samples per implementation.

| Trial | Order at frame zero | Mean pedestrian µs original → trial | Mean entire process µs original → trial |
|---|---|---:|---:|
| A | Original first | 1532.2 → 1540.1 | 7593 → 7646 |
| A | Trial first | 1572.5 → 1573.0 | 7741 → 7763 |
| B | Original first | 1336.9 → 1343.6 | 6615 → 6703 |
| B | Trial first | 1305.3 → 1309.4 | 6427 → 6435 |

The four 169.91 m runs matched both traffic and tram hashes. Trial A overlapped other checks. B ran sequentially. Neither demonstrated a route saving. Retain the original solver and the new cuff-to-shoe alignment regression for sitting, stepping onto a trike and walking.

## Moving traffic near quay walkers

Baseline c7f08667, Godot NG 26443087b on AMD Linux. A profile of 1,210 updates counted 3,630 quay queries across 16 traffic actors. Of 58,080 candidate checks, 57,780 lay outside a conservative strip through the query. The three walkers used X coordinates from 89.65 to 90.75 m.

Build one list for the first quay step in each pedestrian update. Rebuild if a later query is more than 2 m away along X. Project both expanded local half-extents onto world X, including scale and a 1 cm guard. If local Y projects onto X, always retain the vehicle. The existing visibility, vertical and local-space checks still decide contact. No list survives a traffic update. Player movement keeps the full scan.

The quay scenario matched 1,176 full scans, including 375 denials, with scaled, rotated and banked vehicles at both strip boundaries. It also checked a vehicle arriving from outside the strip and then becoming hidden. The wheelchair meeting and 49,620 crosswalk comparisons passed.

Use the update phase drive, seed 74, colour offset zero, fresh profiles, stock fleet, 60 Hz simulation, throttle held and ten warmups on CPUs 0–7 and 16–23. Switch all three queries together per frame in ABBA BAAB order and then invert the schedule in another process. Over 1,200 measured steps, median traffic time per step including list construction fell from 20 to 14 µs and 21 to 14 µs. Player, walker, traffic and tram hashes matched over 129.235 m.

Two longer runs dispatched complete original and revised pedestrian functions without per-query timers. Each order covered 2,400 measured updates, 1,200 per implementation, with matching motion and tram hashes over 175.908 m. Other checks ran concurrently on the second CPU group.

| Order | Median pedestrian ms | Pedestrian p95 ms | Total pedestrian ms | Total process ms |
| --- | ---: | ---: | ---: | ---: |
| Original first | 1.740 → 1.713 | 2.631 → 2.648 | 2176.532 → 2168.115 | 11405.929 → 11394.026 |
| Revised first | 1.522 → 1.520 | 2.156 → 2.183 | 1893.296 → 1880.726 | 9753.866 → 9744.846 |

Pedestrian totals fell 0.39% and 0.66%, but p95 increased slightly in both runs. The whole update saving was around 0.1%. These Linux CPU measurements establish no rendered FPS or Windows gain.

Separate plain builds on the same Radeon Compatibility renderer under Wayland matched the camera, vehicle, tram and pedestrian motion trace over 1,210 daylight steps. OpenCV found zero differing RGB pixels at steps 40, 180, 360, 600, 900 and 1209 at 960 × 760. The quay scenario separately exercised the residents through both pivots.
