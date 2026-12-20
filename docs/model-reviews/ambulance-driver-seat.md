# Pickup ambulance driver clearance

The [Silverado ambulance cockpit photograph](https://manuals.plus/m/85be97afcd0a5d476845bc3199a5eef7f4731e450ba6bf44ccfcea9d80e44f85.pdf#page=61)
informed the relationship between steering rim, dash and driver. The
[Strobel cab photograph](https://br-rda.de/wp-content/uploads/2019/05/Strobel_RTW_MB_Sprinter_VS30_2018_4.pdf#page=4)
was a secondary reference for controls. Angles and lengths are game choices.

The original rim leaned backwards. Both sleeves intersected the rim and
hub, Axel's hair intersected the roof and Alma's trouser legs crossed
the cushion. The in-game rake correction now leans the top 25° toward
the windshield. The visible steering rotation is limited to ±33° and
the grips start 18° above horizontal. Physical road steering is unchanged.
Axel's seated scale is .745 instead of .78. Alma keeps .6864. Both knees
move forward, with boots on the 852.5 mm floor.

Repeat the [whole cabin check](doctor-driver-seat.md) with
`tests/ambulance_seating.gd` and `ambulance.bin`. The shared test runs
Axel, Alma and Axel again at nine inputs each. Six isolated GLES views
show the wheel and driver. The complete visible mesh check found only
two hand-to-rim contacts and the trouser seat against the cushion in
all 27 samples. This covers the playable driver, not traffic passengers.
The steering rake scenario checks both parked and player instances.

## Isolated current-main integration

The ambulance-only runtime patch was reconstructed on an exact committed-main archive under `~/.cache/ambulance-isolation-20261220/`. It adjusts the playable steering rake and ±33° wheel animation, Axel and Alma stature, leg positions and hand grips. No ambulance mesh or Blender master changed. The `tests/ambulance_seating.gd` scenario is self-contained against the committed doctor seating base; it does not depend on the separate uncommitted patrol test.

Pinned Godot NG `a1e61e917` passed the isolated ambulance headless and X11/OpenGL tests, plus Blender 5.3.1 full-cabin clearance across 27 poses and 1,196 visible meshes. Only the intended hands/rim and trousers/cushion contacts remained. Doctor seating and emergency defaults also passed. [Axel seated](../verification/ambulance-axel-seat-20261220.png) and [Alma at a steering input](../verification/ambulance-alma-steer-20261220.png) show the isolated render. The active game passed the pinned self-contained ambulance scenario after integration. The standalone patrol scenario fails a pre-existing, uncommitted steering expectation and is outside this ambulance change. No FPS or Windows result is claimed.
