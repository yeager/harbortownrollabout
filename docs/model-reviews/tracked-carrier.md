# Tracked rescue carrier

Open Sickla Udde and press **6** to replay the steering demonstration. Drag to orbit and scroll to zoom. Both cabins now wear [matte olive green](#olive-green). Earlier comparisons below show the original red livery. The model uses the [BV 206 rescue exercise photographs](https://www.hasicovo.cz/cs/zpravy/hasici-cvicili-se-specialnim-pasovym-vozidlem) for the twin cabin layout and [published dimensions](https://hagglunds.bv206.co.uk/hagglunds-bv206-specifications/) for approximate scale. The mirrors and roof light extend beyond the nominal body envelope.

[Four Godot views](../verification/tracked-carrier.jpg) show the split windscreen, four belts, rear access and articulated chassis. Bob 1.3.1 generated the roof with `bob eval --out vehicles/tracked_roof.obj tools/tracked_carrier.pipe`. Blender 5.3.1 measured 1.84 × 2.92 × 0.16 m with no non-manifold edges. Godot assembles and caches two independent meshes with distance LODs. Two telescoping cylinders follow the rear unit. The viewer loads the model on demand. The first version had no driving or moving belts.

Pinned Godot NG 26443087b on Linux llvmpipe recorded 93, 93, 93 and 158 draw calls including the district and interface. The district menu test passed twice, checking ground height, cylinder continuity at −18°, 0° and +18°, reuse and visibility. Six localization catalogs passed.

Initial 55/100. Shape 65, detail 65, color 70, material 55, likeness 60 and integration 55. The glazing is opaque and the suspension and cabin profiles are simplified.

## Cabin glazing

[Before and after](../verification/carrier-glass.jpg). The split windscreen and dark frames follow the [rescue exercise reference](https://www.hasicovo.cz/cs/zpravy/hasici-cvicili-se-specialnim-pasovym-vozidlem). Each cabin now has ten single-sheet tinted panes in open frames. The dashboard, wheel, twelve seats and headrests are visible through them. Seating is illustrative. Detail rises to 70 and materials to 60. Integration stayed at 55 in the stationary version.

Across four matched district cameras on pinned Linux llvmpipe the extra upholstery finish added two draws. Four blocks of eight timed frames per version per view gave means of 58.64 → 61.89 ms at the windscreen, 67.37 → 64.91 ms from the side, 52.77 → 50.56 ms behind and 61.65 → 57.94 ms overhead. Mixed timing, especially at close range. The menu test checks both cabins for twenty transparent quads over two visits.

## District driving

Select **6** in Sickla Udde. Use W/S or up/down for forward and reverse, A/D or left/right to steer. Release the controls to brake. Selecting **6** again resets the vehicle. The first driving input interrupts the steering demonstration. The chase camera stays behind the carrier when reversing. The motor reuses the fleet's Firing Order tractor diesel through the Engines bus.

[Keyboard replay](../verification/carrier-drive.jpg) on pinned Linux Godot NG with llvmpipe. Over 310 fixed 60 Hz input steps the carrier accelerated to 5.2 m/s, turned right, stopped at the street edge and reversed at 2.4 m/s. The district menu test checks straight travel, differential belt travel, the blocked stop, reversing more than a metre and engine shutdown on switching vehicles. The road uses a rectangular footprint per section. This is a level district drive with no traffic or rescue mission.

Four belts each have 48 moving cleats with 32 phase steps per pitch. Each cabin uses one MultiMesh. Graphical readback of all 32 phases found 2.8 mm penetration at tilted corners before correcting their height. The lowest tread then stayed within 0.001 mm of local ground for all four belts. The road wheels are rotationally symmetric and remain static. No FPS gain is claimed.

Integration rises to 65 for driving, steering and track motion. The weakest axes are now material and reference likeness at 60. The operator seat remains empty and the cabin layout is approximate.

## Track update cost

The four belts now submit up to two complete buffers per tick. The two cabins share 64 precomputed strips (144 KiB of float data). Stationary phases skip submission. This trades startup work and memory for fewer calls while moving.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe. Each of five alternating blocks per version updated both cabins 4,096 times using a sinusoidal travel and turn sequence with reversals. Median block means fell from 28.56 to 2.03 microseconds per update and from 31.78 to 2.27 on repeat. These are CPU submission timings. Whole-game FPS was not measured.

Run `godot-4.8 --rendering-method gl_compatibility --script res://tests/rescue_belt.gd` with a graphical display. All 1,024 phase pairs matched individual transforms. RGB frames 0, 90, 145, 219 and 309 in the [district drive](#district-driving) matched the previous implementation exactly. Both menu round trips passed. Immediate shutdown of the standalone replay sometimes reported a pending tractor diesel playback resource. Exiting 750 ms after parking was clean. Audio code was unchanged.

## District shutdown

Escape in the standalone district used to quit while the audio server still held the engine playback. With the engine running and simulation time frozen, all three headless runs per vehicle reported a retained WAV. Closing the carrier before loading the cart also left physics running and attempted to move an absent walker.

The district now disables physics before parking either vehicle. Standalone exit uses the main game's real-time drain interval (at least 400 ms). The embedded view returns to the menu immediately. Arbitrary external scripts calling SceneTree.quit directly bypass this handler.

Run `godot-4.8 --headless --verbose --script res://tests/sickla_audio_close.gd` and repeat with `-- --cart`. On pinned Linux Godot NG all six headless repeats and one graphical run per vehicle using llvmpipe and Dummy audio released playback before shutdown. The menu test also closed a moving carrier before opening the cart or walker and completed two full district visits. Physical audio devices and Windows remain untested.

## Olive green

[Four current district views](../verification/carrier-olive.jpg) show the olive finish on both bodies, roofs and rear hatch. The [BV 206 personnel carrier photographs](https://www.modsurplus.com/index.php/search-by-description/50392-hagglund-bv206-personnel-carrier) informed the subdued paint and contrast with black tracks and seals. The chosen sRGB shade #697343 and roughness 0.76 approximate the finish under district lighting. The white stripes were removed. The headlamps, tail lights and amber beacon retain their original colors.

## Pressed road wheels

The [BV 206 wheel photographs](https://www.retrade.eu/en/aitem/437287/5x_Road_wheels_for_H%C3%A4gglunds_BV206) show recessed olive rims surrounded by black rubber. Each of the 24 wheels now has a pressed dish and steel axle cap. Rebuild with `bob eval --full --out vehicles/tracked_rim.obj tools/tracked_rim.pipe` using Bob 1.3.1. The imported dish has 160 triangles. The two shells together grew from 22,404 to 22,596 triangles. Object-space grain and roughness cover the painted panels, rubber and steel. Only steel receives a metallic map.

[Before on the left and after on the right](../verification/tracked-rim.jpg). Reviewed nine fixed 960 × 760 Linux Compatibility views with llvmpipe, including two articulated views. Draw counts matched in every pair. The distant front three-quarter view submitted 3,312 extra primitives and the other eight added 384 each. The material and likeness estimates rise from 60 to 65. The rims still lack the perforations in the reference, the suspension is simplified and the cab lacks an operator. The tracks move but the symmetric wheel faces remain fixed.

The carrier now skips unchanged pivot and hydraulic transforms and avoids querying the same blocked footprint twice. Against e9546ab0, all 1,143 steps matched exactly for movement result, both poses, speed, bend, four ram transforms, belt distances and phases and motor playback state. The district menu test completed two visits and the graphical belt test passed all 1,024 phase pairs.

Linux headless NG 26443087b on CPU 4, 60 Hz simulation. Each tuple gives ticks, throttle and steering. Times are median microseconds per step including one reset and park per replay. Each block contains ten replays. The first run used ABBA BAAB twice and the second reversed A and B. A is the original. The harness yielded for 50 ms outside each timed block so audio could drain. Earlier uninterrupted runs stalled at teardown and were excluded.

| Inputs | A → B | Reversed order, A → B |
|---|---:|---:|
| (90,1,0) (45,1,1) (240,1,0) (90,-1,0) | 7.14 → 5.64 | 6.23 → 5.65 |
| (48,1,0) (145,1,-1) (50,1,1) (90,-1,0.3) (30,0,0) | 6.78 → 5.57 | 6.50 → 5.66 |
| (80,1,0) (85,1,0.1) (90,0,0) (60,-1,-1) | 7.30 → 5.27 | 6.69 → 5.53 |

These measurements cover local driving CPU time only. GPU cost, whole-game frame rate and Windows performance remain unmeasured for this change.
