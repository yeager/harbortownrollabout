# Lotten walkable decks and boarding

## Behavior

Lotten opens the gate at the docked end and deploys a short moving ramp to a new end-on jetty. The existing quay stairs and side landing connect to both jetties. Walking through the opening boards the ferry without an interaction key; walking back through it steps ashore. Departure waits for a person crossing the transfer zone, and gates close before the empty ferry leaves. The existing F shortcut and next-stop request remain available.

The full-size player can walk along the saloon aisle, climb the companionway, explore the upper promenade and enter the wheelhouse. The reversible helm keeps to starboard to leave a usable port entrance in both directions. Footsteps, relative walking animation, camera and the audio listener follow the moving deck. Checkpoints retain the local position, heading and exit request; older or invalid local records migrate onto supported lower-deck space. Keyboard, controller and touch hints use the existing translation catalogs.

See the [model review and independent visual references](../model-reviews/lotten-access.md). Astra 6.3 used Bob and Blender for the gates, companionway, headroom and upper-deck clearance changes. The white tubular jetty rails are combined into one visible mesh per rail region with conservative walking colliders.

![Normal day/night boarding and deck cameras, plus labeled exterior inspection views](../verification/lotten-ingame-access-20261222.jpg)

The 14 in-game views use pinned Godot NG with Safe/X11 Compatibility on this AMD GPU at 1280×720. The normal camera views include both landings by day and night, both avatar heights in the saloon/on the promenade, the stairs and the wheelhouse with either helm orientation. The three explicitly labeled inspection views use a wider diagnostic camera. Root reviewed the contact sheet and the boarding/interior views. The trip clock was stopped for these captures.

## Verification

The integration uses the pinned Godot NG build 2 on this AMD Linux workstation, with fresh absolute XDG directories per scenario. The source composes with main dc3762db, including the tower-office shader warmup. No player profile was used.

- `ferry_boarding_walk`: actual production walking from the quay, onto and off both ends without F; full lower-deck, stairs, promenade and wheelhouse routes in both directions with the two original avatar scales.
- `ferry_walk_resume`: real checkpoint resume in the same scene and a newly instantiated scene, both avatars on four deck/stair locations, heading and pending exit preservation, legacy/malformed local record recovery. Resume calls explicitly enter menu mode so the real restore path executes.
- `ferry_passenger`: both crossings, gate-aware F shortcut, waves and bridge clearance, sounds/listener velocity, pause and checkpoint behavior. The audio fixture resets the accumulated departure delay and moves its test walker away from the previous jetty when rewinding the clock.
- `water_exit`: motorboat/police-boat helm views, bridge exits, shore recovery and ferry yield regression.
- `ferry_motion_replay`: three deterministic route replays and the dirty-history negative control.

The private collision space contains the visible boat geometry, conservative individually posed boxes for high-detail passenger limbs, and dynamically transformed gate/helm bodies. Floor samples cover the player footprint, and capsule tests reject walls and low ceilings. The space is queried directly and is not simulated independently. Its geometry is built during loading to avoid a roughly 114 ms first-boarding build on this machine. Native triangle-array transformation preserved every collision face in a separate matched audit; the measured build-time difference was small and is not an FPS result.

All Linux checks describe functional behavior or local rendering. They do not establish Windows or macOS frame rate. The new model adds geometry; no general frame-rate improvement is claimed for this gameplay change.

The north jetty lies beneath the road bridge. A focused regression checks upper-road walking and actual car exits retain road height while lower-jetty walkers retain their own level. Bridge deck/beam oriented bounds are cached during construction and only opted into the ferry/landing camera queries; no scene traversal is added per frame. The regression also checks the camera sight line clears the bridge and ordinary camera calls keep their existing behavior. Both ferry end exterior views face outward rather than through the vessel.

Final local gate: 18 scenario invocations passed, including the boarding route with keyboard actions and again with the touch/controller pad actions, both original avatar scales at both landings. The touch variant verifies walking/steering controls stay available aboard while driving pedals and the scooter action stay hidden. The fixture observes a neutral frame after releasing the generated pad input, matching the existing recenter requirement after alighting. One initial tablet invocation omitted its required `--tablet-controls` argument; that invocation is excluded and the correctly invoked test passes.

The remaining checks cover collision geometry, full route and rotating-helm recovery, supported transfer, 488 swept-hull approach cases, 29/58-second departure steps, profile resume, menu, tablet controls, camera height, AX40 bridge traversal, wakes and the existing ferry/water scenarios. All six catalogs pass with 1,101 translated messages each. The new scenarios are registered in the non-release package workflow.

Live profile changes also refresh the attached avatar scale, sole offset and capsule height before applying the deck pose. The real profile selector passes in both directions. An Alma-only under-stair position safely relocates 16 cm when selecting taller Axel, preserves heading and remains clear; selecting smaller Alma again keeps that valid position.
