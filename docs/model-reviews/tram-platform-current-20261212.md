# Current full-length tram platform review — 2026-12-12

The main scene installs the newer three-section A35-inspired model with 72 seats, fitted cab controls, glass vestibule screens, seat grips, passengers and weather shelters. The former platform audit instead instantiated the older `full_tram_model.gd` hierarchy. That hierarchy cannot configure the live asset. An isolated restoration experiment proved the older model's doors, eight axles, lighting, 42-seat interior and driving/checkpoint behavior, but would discard the newer interior and weather work. It was rejected; the live GLB and tram service remain unchanged. Candidate files are local cache artifacts, not release content.

`tools/tram_platform_audit.gd` now invokes an independent audit of the actual main-scene trains. The historical imported-model audit is retained as `tools/legacy_tram_platform_audit.gd` for historical GLBs. No node aliases or deleted geometry checks are used to make the newer model impersonate the older one.

The live audit exposed a real tread error: fixed 34 cm travel overlapped the platform by about 8.5 cm. The tread now derives travel from the actual platform lip, retaining 25 mm overlap. Door callbacks additionally require the corresponding saved stop offset within 1 cm, as well as the existing stationary and platform-side conditions.

## Verification

Godot 4.8 RC 2, fresh scenario profiles:

- `tools/tram_platform_audit.gd`: 36 stopped, half-metre displaced, moving, shortened-platform and displaced-platform cases across four main and two return stops. Checks both consists, all 24 leaves, 12 treads, independent full-door-width platform containment, opening/closing and partial extension/retraction. Full extension overlaps by 2–4 cm; intermediate poses cannot penetrate farther. Closed leaf positions are checked within 0.1 mm to allow world/local float conversion.
- `tests/tram_full_length_start.gd`: retained 72-seat layout, grips, fitted passengers/feet, cab controls, lights/indicators, six displays per train, seven-language display widths, platform markings and passenger exchanges. The return placement fixture now also updates the route-distance state rather than leaving it inconsistent with the physical pose.
- `tests/tram_weather_shelter.gd`: both saloons, articulated passages and driver's eye retain shelters while outdoor precipitation remains visible.
- `tests/tram_signals.gd`: all six crossings/eight phases, manual/automatic stopping and restart, pedestrians and junction clearance pass. Also exposed the workshop sign footing on paving; both supports now stand on the eastern grass corner at sign centre (-114.5, 8.4). Rejected west-side placement still intersected an access pavement.

Two close-up game views of the updated main/return treads and a workshop overhead view were inspected using Compatibility/llvmpipe. These are geometry/behavior reviews, not FPS evidence. No 100/100 quality claim or new performance claim is made. Full package CI remains necessary before release.

## Independent references

- [Svenska Spårvägssällskapet, SL A35](https://www.sparvagssallskapet.se/vagnhallen/typ.php?typ_id=1035): 30.8 m length, 2.65 m width, 72 seats, 630/550 mm wheel diameter. Rechecked to avoid restoring an obsolete lower seat count.
- [Bromma Blocks A35 platform photograph, Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Tv%C3%A4rbanan_Bromma_Blocks_May_2021_12.jpg): independent platform/vehicle reference, found online. Reference-only; not bundled into the game.
- [ITDP depot layout guide](https://brtguide.itdp.org/branch/master/guide/depots/design-layout): workshop circulation context retained from the preceding yard review.

## Evidence

- `docs/verification/tram-platform-main-20261212.png`
- `docs/verification/tram-platform-return-20261212.png`
- `docs/verification/workshop-sign-verge-20261212.png`
- Local logs: `tram-live-platform-gate.log`, `tram-live-step-start-aligned.log`, `tram-live-step-weather-regression.log`, `tram-live-step-signals-east-verge.log` under `~/.cache/harbortown-tests/`.
