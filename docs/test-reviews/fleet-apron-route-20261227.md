# Western parking route recovery

The three surveyed cars use the rear axle, wheelbase and 4 m bay pitch to reconstruct each turn. The route stores only leg boundaries and starting poses. Each new position is sampled from its leg start, avoiding accumulation of small errors. The test increments the cursor only after placement succeeds.

An active manoeuvre can add an optional fleet_apron_v1 record to the road checkpoint. Its stable vehicle key must match a parked snapshot entry. The plan helper rejects a wrong key, direction, out-of-range or malformed step, a mismatched heading, or a reconstructed position more than 1 mm away. A missing route leaves the parked snapshot usable. The original geometry test requests recovery explicitly. The automatic controller now uses the same validated plan during normal play.

## Local verification

Use Godot NG 26443087b on Linux with fresh absolute XDG data, cache and configuration directories. Run tests/fleet_apron_turns.gd with --headless --script and pass the following user arguments after --. For each save pair, reuse its isolated directories across two separate processes.

| Arguments | Result |
| --- | --- |
| --live | 2,708 positions, 20 moving pedestrians, 30 grid rebuilds |
| --save-turn --partial then --resume-turn | Step 80 recovered within the curve, 1,782 positions remaining |
| --save-turn then --resume-turn | Step 104 recovered at the leg boundary, 1,758 positions remaining |
| --save-turn then --takeover | Entered the angled car, steered, saved without route data, reloaded, exited and drove |

The recovery checks exercise invalid progress and direction without overwriting the valid cursor. This is a functional test. No frame rate claim is made.

Six wide and six cabin views at 1280 × 720 showed the same bay order and seated drivers as before. They were not pixel-identical. Between 215 and 3,073 pixels per view changed by over ten channel levels, including varying shirt colours.

## Automatic western row

Normal play checks for a departure after 45 seconds and retries an unavailable start after 10 seconds. New trips start with the player 10–100 m from the row centre. One estate, fastback or electric sedan at a time moves into the adjacent vacancy. The controller tries the other direction when no car can continue. Cars outside their expected starting positions are skipped.

The controller validates the destination without committing it and validates each subsequent movement before rolling the tyres. When the player approaches on foot within 4 m, the driver stops. A failed placement keeps the driver in place and retries after a quarter second. A persistent obstruction can hold the row indefinitely. Direct takeover cancels the trip. The controller restores the cabin and straightens the front wheels when finished.

On Linux Godot NG 26443087b, tests/fleet_automatic.gd exercised the occupied destination, pause, walker proximity and pedestrian hold. The six trips completed in 499, 489, 601, 601, 489 and 499 updates of 50 ms including holds. Six 1280 × 720 Compatibility captures showed the vacancy moving along the row and back. The test positions the player ambulance on the grass to observe the lot. The final parked snapshot was empty. The home registry and fleet parking tests passed. A separate --save-turn --partial run followed by --resume-turn --automatic recovered at step 80 and reached the correct bay via normal process updates. The angled player takeover also passed. No other parking lots are enabled.
