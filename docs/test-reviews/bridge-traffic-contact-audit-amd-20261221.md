# Bridge traffic contact audit — committed c7574263

Source: exact committed game main `c7574263`, extracted with `git archive` to this isolated directory. Engine: locked Godot NG `a1e61e917` (`~/.cache/pinned-lto-a1/none/bin/godot.linuxbsd.editor.x86_64`). Fresh absolute XDG profile. No active project files changed.

## Cars and trucks

`tests/bridge_traffic_contact_audit.gd` sampled the actual ambient traffic models at 121 positions between x=51.5 and x=98 on both bridges (z=2.35 and z=-45.65) and in both headings. For 16,456 nonscooter wheel contacts, the largest absolute vertical gap between tyre contact and `_surface_height` was 0.0000017 m. The bridge mesh follows `_bridge_rise(x,z)-0.02` in short sections; `_place_traffic` sets the actor to `_surface_height`, then calls `_align_model_to_bridge`, which pitches the visual model and fits the wheels.

OpenGL Compatibility captures from the AMD machine: [north bridge](../verification/bridge-traffic-north-20261221.png), [south bridge](../verification/bridge-traffic-south-20261221.png). Three traffic models were placed on each bridge ramp for close visual review in daytime. Their wheels look grounded in these views. This does not reproduce every possible dynamic traffic pose or prove Windows rendering.

## Separate scooter finding

The scooter traffic item uses `Scooter.DECK_HEIGHT` and skips `_align_model_to_bridge` in `_place_traffic`. My direct probe with the same offset measured up to 0.334 m wheel penetration into a bridge ramp across both headings. This is a separate two-wheel bridge contact defect. A naive call to `_align_model_to_bridge` and increased suspension travel did not pass the contact probe; I reverted that experiment. No production patch is proposed from this audit.

The user may have seen a different bridge, specific vehicle, or older build. The current committed road car/truck contact data and stills do not confirm flying cars. A video or vehicle/location would narrow any remaining dynamic case.

## Scooter repair experiments (isolated; rejected)

A scooter-only model pitch and vertical fit achieved at most 0.000165 m wheel gap over 17,424 total wheel samples, without changing car/truck placement. However, the standing rider's arms and feet detached from the tilted scooter on the north ramp ([model-only screenshot](../verification/bridge-scooter-model-fail-20261221.png)). Reaching the hands to the new grips removed the north grip gap ([IK screenshot](../verification/bridge-scooter-ik-fail-20261221.png)), but the rider's feet still hovered above the deck. On the south sample, the reachable arm span left 0.068 m hand-to-grip gap. This does not meet the visual requirement.

Pitching the whole rider/actor instead retained body, hand, foot, and scooter alignment and the same numerical wheel contact ([whole-actor screenshot](../verification/bridge-scooter-actor-rejected-20261221.png)), but `scripts/main.gd` traffic clearance, junction, rail, and collision queries use `actor.basis.z` as a horizontal heading. Pitch would therefore alter traffic behavior. That candidate was rejected.

The scooter's current closed traffic route does not traverse either canal bridge (its rectangle is x=-55..0). The bridge fixture is an intentionally forced pose. `tests/scooter_traffic_route.gd` and `tests/kick_scooter.gd` passed for the model-only experiment, but no production bridge fix was retained because the full visual and traffic contract was not satisfied. `scripts/main.gd` in this archive has been restored to committed c7574263.
