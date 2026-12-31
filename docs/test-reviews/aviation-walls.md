# Aviation museum visibility

The opaque walls, entrance wings, header, fascia, two clerestory backings and roof register ten boxes with the existing building occlusion system. The door remains open. No aircraft, glass, sign, pedestrian or parking surface serves as an occluder. The building test checks the panel count, materials, entrance clearance, empty hall volume and every corner of the inset occluders. The museum scenario covers ten exhibits and walking access.

## Frontage sweep

Pinned Linux Godot NG 26443087b, Compatibility, 960 × 760 Xvfb, Mesa llvmpipe with eight workers on CPUs 0–7 and 16–23. Pause the daylight city, hide the UI and alternate only the ten museum occluders. Use a 55 degree vertical field of view and 95 m far plane. Settle 24 frames at local (-30, 3, -22), then advance x by 1.25 m across 49 frames ending at 30 m. Aim at (x + 5, 1.8, -8).

The first enabled block hit a 231 ms stall. Including cold frames the trial averaged 26.74 FPS enabled and 32.36 disabled. Repeat in a fresh process with one complete pass per state before measurement. A is disabled and B enabled.

| Order | A FPS | B FPS |
| --- | ---: | ---: |
| BAAB | 27.40 | 30.70 |
| ABBA | 25.42 | 28.86 |

Across 196 warm frames per state, average submissions fell from 754 to 573 and throughput rose from 26.37 to 29.75 FPS. Twelve of 18 paired captures were RGB identical. Six differed only in a narrow strip of distant water, also changing between repetitions in the same state. Ten additional pairs looking through the entrance, around the hall and toward exterior walls and roof were RGB identical.

## Driving camera

Use seed 74 and road ID 29, daylight, adaptive resolution off, held throttle and a fixed 60 Hz simulation. At each of 64 positions, alternate draw order AB, BA, BA, AB. Allow one settling frame per state and time the next rendered frame. The simulation does not advance between A and B. These timings isolate rendering and exclude simulation time.

An eastbound approach from (-414, 37.35) at five ticks per sample entered the tram reservation and stopped at x = -391.72. The museum was peripheral. The render rates were effectively unchanged at 16.73 and 16.69 FPS. All ten image pairs matched.

At x = −365.5, heading south from z = 39.5 into visitor parking, the same protocol at two ticks per sample gave 18.78 and 18.72 FPS with identical average draw counts. **Discard both rapid-toggle timings for attribution.** The occlusion structure rebuilds asynchronously and a single settling frame did not demonstrate that the requested state was active. The paired views still check visual stability. The parking images differed by one channel level over distant water.

For a settled comparison, record the vehicle transform, camera transform and field of view at each of 49 successive positions on the visitor approach, two simulation ticks per position. Replay these poses with the city held fixed, the same 80 m far plane and 24 settling frames per block. Warm both states over the route and then record BAAB.

The [parking approach](../verification/aviation-parking.jpg) covered z = 39.51 to 43.68. Settled draw counts fell from 1,956 to 1,750 and primitives from 244,540 to 209,539. Across 98 frames per state, rendering went from 18.22 to 18.54 FPS. The small timing difference is within run variation. Only the distant water strip varied in the 18 paired captures. The stronger result is specific to the [side-facing frontage sweep](../verification/aviation-frontage.jpg). Neither route measures hardware GPU or Windows performance.

## Exhibit clearance

[Hangar and display pads](../verification/aviation-exhibits.jpg). The DC-3 stands on the west apron. The Viggen and Draken share the east apron. The Mustang, Mosquito, Thunderbolt and Hurricane stand on the hangar floor. The Spitfire, Tempest and SK 60 hang above them. The [RAF Museum Midlands photograph on page 18](https://assets.rafmuseum.org.uk/app/uploads/2025/09/05100346/Cold_War_Answers_2025.pdf#page=18) shows the separation of the two display levels beneath exposed roof framing.

The Tempest wing reached local Z 17.412 m through a wall spanning 16.98 to 17.32 m. Moving it 1.20 m toward the entrance leaves 0.768 m inside. The suspended models now top out at 9.049 m or lower, below the lamps at 9.425 m and beams at 9.51 m. The closest part of a suspended aircraft to the walking surface has 6.05 m of clearance.

The Linux Godot NG 26443087b museum scenario checks that each aircraft type appears exactly once, tests indoor mesh vertices against the hangar envelope and verifies the outdoor footprints and tyre contacts. All three routes from the entrance and parking area passed, along with suspension and exhibit separation checks.

[Fixed camera pairs and difference maps](../verification/aviation-clearance.jpg) show the rear wall, the Tempest wing, the trainer tail and the view from the main aisle. Linux Compatibility at 960 × 760 with llvmpipe.

## DC-3 passenger windows

The [New England Air Museum side view](https://www.williammaloney.com/Aviation/NewEnglandAirMuseum/DouglasDC3/pages/04DouglasDC3.htm) shows low-profile passenger windows. The previous box surrounds projected beyond the taper and cast block-shaped shadows. One mesh now carries both rows of rounded frames and glazing on two surfaces. The museum scenario checks each pane vertex against the actual hull triangles and covers eight positions per side. All ten exhibits, walking routes and clearances passed.

On Linux with Godot NG 26443087b, Radeon integrated graphics and Compatibility at 960 × 760, five fixed cameras compared both versions in the same paused scene. OpenCV differences showed the changed window outlines and shadows. The two grazing views include one partly obscured by a propeller. The clearest close-up shows the frames following the skin. Draw calls fell by 54–62 in the first run. Each run timed four 24-frame batches per version per view after six warm-up frames per batch. Mean frame time fell from 15.19 to 13.99 ms in the first run and stayed at 13.77 ms for both versions in reverse order. The draw reduction is clear. A repeatable frame-rate gain remains unproven.

## Twin-engine exhibit

The [Smithsonian collection record](https://www.si.edu/object/nasm_A19640023000) gives a span of 16.51 m, length of 12.55 m and height of 3.81 m. The [photograph at European Airshows](https://www.europeanairshows.co.uk/aviation-anniversaries/november/de-havilland-mosquito-first-flight) informed the streamlined spinners and tapered, pitched blades. The two static propellers use one shared mesh in both configurations.

The optional local museum_twin.glb replaces the diagonal exhibit in a straight bay with separate walking outlines. The mounted model has three tyre contacts. With and without the local file, the pinned Linux museum scenario passed exhibit separation, hangar limits, the central route, doorway and outdoor access. The fitted version also passed measured bounds and tyre checks. No new player vehicle was added.

A paused AMD Linux Compatibility run on Godot NG 26443087b compared five locked 960 × 760 views in one scene, four 25-frame samples per view and variant after five warm-up frames. Reducing the corrected airframe from 111,624 triangles and 4K textures to 40,302 triangles and 2K textures reduced mean time from 13.50 to 11.49 ms. The procedural model measured 10.19 ms. The five OpenCV comparisons showed 0.40–0.71% of pixels changing by over 28 channel levels between the two fitted versions. The local replacement still costs more than the procedural display. These close views cannot establish city driving or Windows performance. Airframe markings and non-manifold edge cleanup remain open.

### Tyre contact review

The fitted wheels touched the floor within 4 mm but looked suspended under the diffuse hangar lighting. Three soft static patches share a six-triangle surface just above the floor. The [visual score](../model-reviews/local-bodies.md#twin-engine-exhibit) still reflects the cloudy glazing and uneven panel finish.

The [comparison sheet](../verification/museum-twin-contacts.jpg) shows the original, revised view and OpenCV absolute difference from left to right. Five locked 960 × 760 views with two sun directions each ran on Linux Godot NG 26443087b in Compatibility mode with software rendering. In the eight oblique pairs, 0.23–1.58% of pixels changed by more than five channel levels, around the wheel contacts. Neither overhead pair exceeded that threshold. These checks cover appearance only.
