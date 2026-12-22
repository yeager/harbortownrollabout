# Independent drive-through wash

The old petrol forecourt at (-132, 14.8) retains its entrances, pumps, workshop lane and charging stop. The wash now has its own 10 m wide apron and through lane centred at (-111.6, -24). The two 7 m dropped crossings connect the northern and central avenues. The route uses the near street, a turn from the appropriate lane based on wheelbase, steering lock, street routing radius and front overhang and a straight final approach. Both directions work. The wash is a private destination and is excluded from public through routing. Its map pin follows the previous destinations. Its labels use the seven game languages. The background aerial image is unchanged.

## Visual sources

Five user-supplied photographs informed the fascia, glazed side walls, light boxes, textile rollers and gantry. They remain outside the project. The [Swedish wash operator gallery](https://www.mjukbiltvatt.se/om-oss/) informed the freestanding premises and the [Favagrossa brush demonstration](https://www.youtube.com/watch?v=PCL-O4fNjx8) informed the side and roof brush arrangement. The original [nozzle references](wash-tower-20261220.md) still apply to the two relocated cabinets. The new meshes and game signs are original.

## Construction and checks

Run `blender -b -t 3 --python-exit-code 1 -P tools/build_wash_hall.py` with Bob installed and the shared specialist_parts and ice_geometry helpers available. Bob supplies the extruded entrance frame, inner gantry and revolved cloth profiles. The builder checks closed positive-volume shells. Blender fits guides, panes, drains, sign faces and three brush pivots. Both side brushes share one mesh.

Blender 5.3.1 game-profile QA passed with no errors or warnings. The random-colour and wireframe sheets were inspected from four directions. Recessing the glazing ends, separating floor and trim heights, and joining the roller guide accents removed coincident faces and detached fittings. Full-detail triangle counts are 4,364 for the shell and rails, 24 for glazing, 3,508 for each vertical brush, and 4,084 for the overhead brush. The five GLB surfaces total 15,488 triangles. The two signal and arrow batches add 384 triangles. Two existing spray cabinets, six particle emitters and the two translated labels are separate. A single mist batch is shown only during a wash. The building has no per-frame processing callback.

The stepped camera review used a private Weston compositor and software OpenGL. The petrol canopy, bare parcel, new apron, both entrances, active rollers and normal driving camera were checked. No source photographs or review captures ship in the runtime package.

## Operation

Stop a dirty road vehicle between the yellow lines. The existing speed threshold is 0.5 m/s and the wash removes 0.22 of full dirt per second. A checkpoint stores the remaining soil on the current vehicle. Resuming at the bay restarts service from the saved amount. Older checkpoints keep their actual physical positions. The optional dirt field rejects non-finite and out-of-range values. Audio originates at the two middle spray outlets. Moving off, pausing and switching vehicles release active equipment.

The clearance check uses the assembled model bounds collected on selection. A red signal, localized size warning and collision guard protect vehicles above 4.65 m or extending more than 2.07 m either side of the centre. Route guidance ends outside for those vehicles. Compatible long or wide loads keep the spray wash with the moving brushes retracted. The lateral brush motion accounts for vehicle width, angle and centre offset. The roof brush uses the measured model height. Clearance is based on the travel configuration and does not model separately deploying attachments inside the bay.

## Pinned Godot checks

- `wash_hall` verified both map approaches and arrivals, 1,323 lane-height and foot-clearance samples, normal-loop drives in both directions, a stop 0.28 m from centre using throttle and brake, pause, mid-wash checkpoint resume and completed cleaning. Synthetic over-height and over-width profiles stopped before the portal and reversed out. The former petrol site, moving car and outside positions did not trigger a wash.
- `wash_hall` also follows both street turns with throttle and steering through the normal game loop. The concrete mixer used a 7.24 m curve, the recovery truck 6.46 m and the heavy recovery truck 9.59 m. The final straight begins before the front bumper reaches the portal. The test also checks that the bus warning is visible and translated in each language.
- `city_perimeter` verified the three existing petrol driveway connections and both independent wash crossings against actual street meshes.
- `bumper_contact` verified a loaded recovery truck crosses the wash and its original route. Both solid cabinet contacts were measured.
- An assembly survey of all 66 road models on the base revision flagged the city bus and monster truck for the width guard. The normal-loop bus test stopped outside the portal, clear of the street, then reversed. The concrete mixer passed through.
- `pump_prices` verified all six nozzle positions and directions, all seven languages and stationary cleaning. `car_wash_audio` verified moving, stopped, paused, resumed and departed states, both outlet positions, and measured a peak near −18 dBFS.

## Runtime cost

Godot NG build 2 measured 15,872 triangles and seven geometry surfaces before activating the spray. The active mist adds 96 triangles and one surface. These figures exclude the existing nozzle assemblies, particle drops, world labels and paving. The wash adds one apron, two dropped crossings and splits two sidewalk meshes. The six existing particle systems retain 32 droplets each. In eleven batches of 1,000 calls to the dirt update, the median elapsed times were 278 µs with a clean car outside and 1,511 µs with a dirty stopped car washing. These are isolated headless function timings on cores 24–27. They do not predict rendered frame rate.

## Independent local review

The canonical source was imported and reviewed on the AMD workstation using pinned Godot NG build 2 and X11/OpenGL. Six 3840 × 1080 captures cover the petrol station, standalone hall, entrance, active wash, normal driving camera and exit. The former wash equipment no longer occupies the petrol forecourt. These Linux visual checks do not establish Windows performance. The source photographs remain outside the repository.

Final canonical runs of `wash_hall`, `pump_prices`, `car_wash_audio`, `city_perimeter` and `bumper_contact` all exited successfully with fresh isolated profiles. All six translated catalogs contain 1,135 messages. The Blender source contains no image datablocks or packed reference photographs. The workflow now includes both wash scenarios.

`profile_resume` also passed on the canonical source. Fourteen private-display graphical checks verified the oversized-bus warning in all seven languages at 960 × 600 and 1280 × 720, with no clipped warning text or overlap with the controls. The review used software OpenGL; it establishes layout rather than hardware frame rate.
