# Traffic steering on straight roads

On b72cbb63, every moving everyday car set both front joints on each step. Godot NG 26443087b propagates transform changes to child nodes on every Node3D rotation assignment. The new path skips the trigonometry when the two headings are identical. It compares each target at the joint's stored Vector3 precision before writing. There is no tolerance, so small turns and the return to center still apply. The actual pose remains authoritative if a joint has been reset. Wheel spin, steering limits, traffic decisions and the player controls are unchanged.

The [reverse steering scenario](../../tests/traffic_reverse_steering.gd) counts local transform notifications with nonzero pitch and roll. It exercises straight travel, partial steering, both limits and recentering in forward and reverse. Repeated commands must produce no extra writes. The real reverse path also passed ten bend and 186 straight samples.

## CPU replay

A private headless subclass recorded the actor heading, prior heading and signed travel at each moving front axle call, including tram street cars. Seed 74, traffic color offset zero, daylight, adaptive resolution off, held throttle, 1,210 fixed steps at 60 Hz. Of 11,345 calls, 7,798 had identical headings. Replaying the sequence on those rigs gave 14,020 redundant writes out of 22,690. All resulting joint angles matched the previous calculation at stored precision.

Each timed block replayed the recorded sequence five times, including restoring the actor heading and reading both wheel bases for a checksum. The two functions were called from the same probe. A trial replacing the script on an already instantiated main scene leaked its original resources at exit and was discarded. The final probe instantiated the subclass directly with isolated XDG paths. CPUs 0–7 and 16–23, Linux Godot NG 26443087b.

Median time per 56,725-call block was 109.70 → 107.43 ms with ABBA BAAB BAAB ABBA ordering, then 113.39 → 112.54 ms reversing the order in a fresh process. The first run overlapped the graphical replay on a separate CPU set. Both checksums matched across all blocks. The measured reductions of 2.1% and 0.8% are small relative to block variation. A separate dictionary cache trial produced mixed timings and would have relied on stale state after an external pose change. It was left out.

## Game checks

The [six camera captures](../verification/traffic-steering-route.jpg) in Linux Compatibility on llvmpipe at 960 × 760 matched every pixel at steps 125, 350, 600, 779, 930 and 1209. Draw and primitive counts matched. The digest of player transforms and speed, camera transforms, traffic, tram street cars and walkers over all steps matched at c84ffa8c7eb09d00e75ad14f843358faa79291ed9a463b70121d6b6414ce1b2d.

Eight stationary render frames after four settling frames at each checkpoint gave 554 → 471, 471 → 412, 359 → 315, 361 → 316, 364 → 229 and 362 → 300 ms per frame. Simulation stopped for these captures, so the steering path was inactive and cannot explain the timing differences. No sustained FPS or Windows claim follows.

The wheel roll test passed 6,720 checks. The everyday traffic test exercised all ten car types over 2,400 steps with zero moving and parked overlap. It checked 16,000 bridge contacts with a maximum gap of 0.014 mm rounded up.
