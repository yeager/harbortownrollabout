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

The controller validates the destination without committing it and validates each subsequent movement before rolling the tyres. When the player approaches on foot within 4 m, the driver stops. A failed placement keeps the driver in place and retries after a quarter second. A persistent obstruction now triggers the retreat check below. Direct takeover cancels the trip. The controller restores the cabin and straightens the front wheels when finished.

On Linux Godot NG 26443087b, tests/fleet_automatic.gd exercised the occupied destination, pause, walker proximity and pedestrian hold. The six trips completed in 499, 489, 601, 601, 489 and 499 updates of 50 ms including holds. Six 1280 × 720 Compatibility captures showed the vacancy moving along the row and back. The test positions the player ambulance on the grass to observe the lot. The final parked snapshot was empty. The home registry and fleet parking tests passed. A separate --save-turn --partial run followed by --resume-turn --automatic recovered at step 80 and reached the correct bay via normal process updates. The angled player takeover also passed. No other parking lots are enabled.

## Parking validation cost

Every 5 cm movement previously rebuilt vehicle keys from 77 paths and searched the same two constant membership lists for every home. The game now keeps the keys and independent expected eligibility flags. It still validates each mutable home record and checks moving obstacles on every attempted placement.

For a paired local CPU check, a temporary subclass of the current main script also exposed the unchanged validation and restore methods from 9e57f9af under distinct names. Godot NG 26443087b ran headless on AMD Linux logical CPUs 4, 5, 20 and 21 with the city held after starting play. Both implementations validated each of 1,354 outbound poses against the initial parked fleet without committing moves. All decisions agreed, including 786 accepted and 568 blocked positions. Each timed block repeated the same list three times.

| Order | Original µs per call | Cached µs per call |
| --- | --- | --- |
| ABBA | 105.34, 105.40 | 81.24, 80.65 |
| BAAB | 106.33, 105.90 | 81.56, 81.68 |

Mean validation time fell from 105.74 to 81.28 µs, a 23.1% reduction in this isolated check. No whole-frame timing or Windows result is implied.

Fleet home registry, automatic parking, north parking restoration and checkpoint vehicle ID tests passed. The registry test now flips each of the two flags independently for all 77 homes and requires rejection. Six 1280 × 720 Compatibility captures showed the same positions and trip lengths as the baseline. The live views were not pixel-identical, with 7,516–12,888 pixels per view differing by more than ten channel levels.

## Temporary driver distance limits

On 1663f6a5, attaching a driver after the parked estate was already hidden left 31 geometry nodes on visible layers at 91 m. At 40 m, 31 parts still cast shadows. Returning to 10 m, going back out of range and removing the driver left 31 stale entries in each respective snapshot.

Driver attachment and removal now share the parked cargo render-state transfer. Run tests/fleet_driver_distance.gd headless and graphically. The Linux AMD Compatibility run at 1280 × 720 with pinned Godot NG showed zero unmasked parts or retained entries at 91, 40 and 10 m. Seven views were reviewed, including identical PNGs of the unobstructed empty bay at 91 m before and after driver attachment. The driver's face regained its layer and shadow at 10 m. Parked cargo and all six automatic trips passed.

## Blocked bay retreat

After five accumulated seconds of retry delays, a driver whose next placement still fails checks whether the starting bay is available. If it is, the driver retraces the accepted steps with reversed tyre rotation and the curvature of each previously traversed segment. If no step has succeeded, the trip ends in place. Every movement still requires clearance. A blocked starting bay or obstructed retreat path can keep the car waiting. The optional retracing flag defaults to false for older checkpoints.

On Linux Godot NG 26443087b, tests/fleet_retrace.gd positioned the player ambulance in the destination after departure. The estate stopped at step 98 in both directions. The original bay was also blocked for 160 updates. Both runs held for 239 updates of 50 ms before committing to retreat, stopped for another pedestrian and reached the exact original transform. Six 1280 × 720 Compatibility images showed the stop, return and final parking positions. Running --save followed by --resume in separate processes with the same isolated profile verified retreat recovery. The six ordinary trips and partial forward checkpoint arrival also passed.
