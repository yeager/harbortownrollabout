# Steering wheel grip and stationary arm updates

The [earlier cache experiment](driver-arm-cache-ceiling-amd-20261222.md) found that the carrier updated every child even when stopped. Commit 58a438b56 removed the unconditional position assignment. Retested against 73083a92 on Linux with Godot NG 26443087b and fresh XDG paths. The current change keeps no cached transforms. During driving, skip the sleeve solve only when the palm target and orientation exactly match the existing local hand pose. Vehicle setup and UI refresh still force a fit.

## Measurements

After starting the ambulance, observe a child with transform notifications enabled on each hand, upper sleeve and forearm. Run 130 calls to `_drive(1.0 / 60.0)` per phase with a process frame after each. Discard ten warmup steps for counts. Start stopped, then set steering to sin(frame × 0.12) each step, then hold throttle. All six observers went from 120 notifications each to zero when stopped. They retained 120 each when turning or moving. The vehicle, rim and six local arm transforms hashed identically per phase across both revisions.

On CPUs 0–7 and 16–23, alternate 12 pairs of 2,000 calls to the current forced and conditional paths. With a fixed ambulance rim, median time per call fell from 3.84 to 1.59 µs. With the rim rotating by a sine wave each call, including rotation assignment, medians were 4.06 and 4.13 µs. This measures a small CPU tradeoff. No frame rate claim follows.

## Coverage

Run tests/driver_grip_motion.gd with stock and fitted profiles. Both passed with maximum palm drift of 0.011 mm rounded up. Each profile tested ten vehicles in neutral, repeated left and right turns and return to neutral. The test compares palm contacts to the initial wheel-local points and verifies all six arm transforms against a forced fit. This checks tracking and does not establish anatomically correct fingers on every rim.

Mouse steering and simulated wheel driving passed. No physical wheel was connected for these checks. Software OpenGL captures compared conditional and forced poses in the ambulance and street sweeper for both fitted players at three steering positions. Ten of twelve shoulder views and nine of twelve overhead views matched exactly. The other five pairs differed at 2–26 pixels each by at most two channel values out of 255. Overhead inspection confirmed the palms follow both sides of the wheel. The shoulder views alone obscured some contacts. The working tree retained an existing local street sweeper script change throughout testing.

## Sharing wheel calculations

Baseline 06960fde. Read the wheel transform once for both hands and compute its normalized axis once for grips that follow the rim. Invert each shoulder basis once. The hand position checked during driving now goes directly into the sleeve solve, saving a second node lookup and world-to-local conversion. Other equipment still passes a world grip through the existing helper.

Temporarily included the original solver alongside the revised one in the same process, both with the driving check enabled. Repeated the 12 alternating pairs of 2,000 calls above. The revised solver was faster in every pair for both conditions.

| Ambulance control | Original median µs | Revised median µs |
| --- | ---: | ---: |
| Fixed rim | 1.565 | 1.441 |
| Continuous steering including rim assignment | 4.061 | 3.752 |

The held, turning and moving transform hashes and callback counts matched 06960fde. The ten-vehicle grip test passed with both stock and fitted profiles, with the same maximum measured drift of 0.01042 mm. The street sweeper job also passed with the pre-existing local sweeper script change. These measurements isolate the arm solver and do not establish an FPS change.

Separate launches showed broad colour differences, so the final comparison used both solvers within the same seeded daylight scene. Force each pose and wait seven draws before capture. All 12 overhead pairs at 960 × 600 matched byte for byte in software OpenGL across both fitted drivers, ambulance and sweeper, straight and both turns.
