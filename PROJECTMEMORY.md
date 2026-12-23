# Harbor Town Rollabout project notes

## Game asset modeling

Use Astra 6.3 (`gpt-6.3-astra`) for game asset modeling at the project owner's request.

## Current release, engine and AMD evidence — 2026-12-23

[Harbortown Rollabout v0.3.10](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.10) is public with verified Windows x64, macOS Apple Silicon/Intel and Linux portable/DEB/RPM packages. Exact-tag native packaging, six downloaded checksums, portable/DEB PCK identity, local portable startup and public APT/RPM mirror indexes are in the [release audit](docs/test-reviews/release-0.3.10-package-audit-20261223.md). macOS notarization and native Windows/macOS gameplay FPS remain open. Later main documentation does not change the v0.3.10 runtime. The current game engine pin is Godot NG build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` in `tools/godot_engine.json`; older build1 pin notes below are historical.

The canonical clean development checkout is `/home/yeager/Dokument/ChatGPT/Harbortown Rollabout/source`. Preserve the original dirty `Axel spel` checkout and generated untracked `.uid`/`.import` files. The locally extracted v0.3.10 portable game passed headless startup and menu handoff. Physical visible desktop acceptance remains open from the earlier v0.3.9 Xwayland 0 × 0 output observation. [Local audit](docs/test-reviews/release-0.3.10-package-audit-20261223.md).

Current AMD renderer and model trials remain private unless their own gates pass. Build3 dense-depot medians and the exact-failed-box cache trial do not establish a reliable FPS gain; the latter reversed in a pressure-gated held-out pair. A type-before-AABB pairing candidate passes graphical correctness and could avoid 3.62 million tests per 600-frame Bakery route, but four timing series were rejected by unrelated CPU contention on the benchmark cores. [Build3](docs/test-reviews/build3-dense-depot-amd-20261223.md), [cache](docs/test-reviews/dense-volume-exact-box-amd-20261223.md), [type gate](docs/test-reviews/pair-type-gate-amd-20261223.md). Existing library gable-vent variants have [documented geometry and visual QA](docs/model-reviews/library-gable-vent-trial-20261223.md), but mixed frame times; no active asset changed. The [imported material inventory](docs/test-reviews/imported-material-coverage-20261223.md) covers all 173 delivered older/current GLBs and does not imply scene-wide PBR completion.

## Desktop release 0.3.7 and current AMD performance — 2026-12-20

[Harbortown Rollabout v0.3.7](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.7) is public from tag `f26ab14803deab30d416d34c0aecbfba371f8fcd`, with six verified Windows, macOS Apple Silicon/Intel and Linux packages. The [package audit](docs/test-reviews/release-0.3.7-package-audit-20261220.md) records checksums, native installations/startups, matching resource packs and the final secret scan. Later main commits document QA and experiments without changing the release tag. Windows RTX gameplay frame rate is still unverified.

The exact current-main AMD dry-route [render-thread comparison](docs/test-reviews/render-thread-cap64-current-main-amd-20261220.md) found 5.46–6.42 ms paired median savings with cap 64 and separate rendering, but two runs failed the benchmark's completed-draw gate. Live-rain parity and native platform checks are still open. Keep the product pin at `a1e61e917` and the safe render-thread default. The [Toy Harbour PBR canopy trial](docs/test-reviews/pbr-toy-canopy-trial-20261220.md) was rejected after in-city views showed mottled fabric and a focused ABBA found no reliable frame-time gain; keep the committed GLB.

## Desktop release 0.3.2 published — 2026-12-13

[Harbortown Rollabout v0.3.2](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.2) is published for Windows x64, macOS Apple Silicon/Intel and Linux DEB/RPM/portable. Verified source/tag: `9c327a5ea7510b2896f031eec4b1ec8e4f837dd7`; main was fast-forwarded before publication. Later documentation does not change its runtime. All release notes are English. Android/iPad signing remains deferred.

Pinned installed Godot-ng stable1 source `a1e61e9170d7ad3283da054b7c7618392f2b8b62` is based on official Godot 4.8 stable. The portable Ubuntu 22-built engine requires maximum GLIBC 2.35; original Ubuntu 24 outputs requiring 2.38 were rejected, never published. Public engine asset digests, matched templates and all three local game locks were verified. No official Godot PR/issues.

Game run 49155469381 passed 111 unique scenarios, both seven-language tablet layouts, exports and graphical Linux startup. A workflow-only Mac ZIP-PCK comparison correction was packaged in successful final run 49159299701 after same-game-source provenance validation. All six final archive contents, public sizes/checksums, native installations/startups, Windows installed-file hashes, Mac architectures/minima/signatures and identical cross-platform PCK passed. Seventeen Python checks and six catalogs of 1,075 messages passed. Actual local native/FSR1/FSR2/OpenGL city images were inspected. Full review: docs/test-reviews/release-0.3.2-package-audit-20261213.md.

Exact DEB/RPM mirrors and public indexes passed: Debian run 49161724957 exposes 0.3.2+apt1 through signed APT metadata; actual isolated configuration/download/payload/startup/idempotence/removal passed without modifying system sources/database. RPM run 49161727940 exposes 0.3.2-1 with verified metadata/package checksums and glibc 2.35. Tag-triggered duplicate run 49161702005 safely skipped published assets. All six published packages remain unchanged.

Original dirty worktrees/indexes were preserved. Authoritative release checkout: /home/yeager/.codex/worktrees/release-0-3-2/harbortownrollabout. Broader performance/model/modern-graphics work remains active: Windows RTX 4060 performance, actual RTX DLSS/HDR/MetalFX/VRS hardware acceptance and remaining rendering costs are open. Unverified native pair-cache/profiler experiments remain excluded; do not claim a general FPS improvement or all assets at 100/100.

## Current verified status — 2026-12-12

- A frozen parking-night comparison at OpenGL global light capacity 64 removes the large illumination discrepancy, leaving the same 115-pixel daylight detail residual. Default capacity 32 is distinct from the per-object limit. Extra draw calls and wider/Windows verification remain; defaults stay unchanged. [Evidence](docs/test-reviews/godot-occlusion-far-plane-fixed-20261212.md#global-light-capacity-successful-64-light-comparison).

- A separately compiled RC2 far-plane patch keeps the previously disappearing corner object visible: standalone and 20 camera cases passed; the missing villa roof is restored. Six functional scenarios passed after using normal cleanup in the weather fixture. Four focused live captures measured ~84 ms off / 64–67 ms on, still slow; wider images retain night-lighting differences. Patch artifact is versioned; installed editor, defaults and packages remain unchanged. [Review](docs/test-reviews/godot-occlusion-far-plane-fixed-20261212.md).

- Building-occlusion registration now covers all seven procedural cores (22 total occluders). Structural containment/settings passed; graphical capture found a missing roof and a standalone stock-RC2 probe confirms a perspective far-plane disappearance. The native far-plane correction has subsequent local verification; broader occlusion fidelity remains open. Graphics defaults and packages stay unchanged. [Review](docs/test-reviews/building-occlusion-20261212.md).

- Replaced short-tram geometry is freed after full-length installation while preserving the exchanging passenger, active sound players and the short-train fallback. Startup, seat selection, platform/door and weather checks passed; paired frozen cabin images match. This reduces retained scene data; FPS benefit remains unmeasured. [Review](docs/test-reviews/tram-retired-geometry-20261212.md).

- Ambient pedestrian and gait updates skip exact unchanged poses. 960 complete animation records and 240 pedestrian hierarchy states match the prior source, with fewer local transform notifications; existing gait checks passed. One sequential live-driving pair is encouraging but does not establish an FPS gain. [Review](docs/test-reviews/gait-pose-updates-20261212.md).

- Native profiling now provides 90 owned-game address snapshots with verified Godot symbols: draw path appears in 75 and dirty-instance updates in 17; these are overlapping stop counts, not CPU percentages. Another 2560 focused graphical samples reject default activation of the tested primitive merge/instancing, mesh detachment and zero-energy-light variants. Raw results stay local; 1.816 GB of symbol/archive artifacts was removed after decoding. [Review](docs/test-reviews/native-render-cost-20261212.md).

- Tvärbanan passengers can board into the nearest carriage, walk in its aisle and choose any free seat across three cars. 63 selectable / 9 occupied seats, direct picking, seated eye/listener tracking, 20 route poses and real checkpoint resume passed; actual seated/aisle/Swedish picker views and seven-language layouts reviewed. [Review](docs/test-reviews/tram-passenger-20261212.md).

- Mobile renderer follow-up completed 640 focused held samples and two focused normal-driving captures (311 and 252 intervals). Frame medians 90.825/118.976 ms remain poor; one unfocused repeat was excluded. Shader specialization and host variability prevent a default-renderer decision. [Review](docs/test-reviews/mobile-renderer-20261212.md).

- Driver mount bridge alignment skips exactly unchanged basis/height assignments. All 72 baseline poses matched; repeated-placement notifications fell from 1,440 to 160. Fleet tyre-contact checks passed on both bridges/headings. FPS remains unmeasured. [Evidence](docs/test-reviews/driver-mount-updates-20261212.md).

- Ordinary traffic placement avoids unchanged poses: final scaled scooter height is compared before assignment, and boulevard transforms are assigned only when exactly different. 324 former scooter poses match; 90 stable placements avoid 180 scooter and 90 boulevard notifications. Graphical rider, emergency-yield, wheels/indicators and junction regressions passed. No portable FPS gain is claimed. [Evidence](docs/test-reviews/traffic-pose-updates-20261212.md).
- Renderer probes completed 2,560 held samples plus three real driving captures. Forward+ helps held views but live timings vary; no renderer/light-limit default changed. The opt-in capture now records engine rendering setup and last physics time; source validation found substantial live setup cost (13.418 ms median). Windows RTX and long stalls remain open. [Evidence](docs/test-reviews/renderer-comparison-20261212.md).
- Source-only `--experimental-tram-seats` instances 688 immutable seat parts into 36 native groups. Structural and default/enabled full-length startup audits passed; 36 actual-source day/night pairs and articulated transforms were checked. Small local timing gains and concurrent I/O pressure do not prove an RTX fix; default remains unchanged. [Evidence](docs/test-reviews/tram-seat-instancing-20261212.md).
- Root inventory and 1,280 more focused held-scene samples identify substantial city geometry beyond parked vehicles (shopping centre, tram, construction and signals). Mall cache-only native instancing removes 1,342 overview submissions with identical distant images, but timing drift and missing close/function review prevent default activation. [Evidence](docs/test-reviews/render-root-inventory-20261212.md).
- Held-city cost isolation completed 1,920 focused samples: all-shadow removal improved local frame time but left expensive rendering; finish-detail removal was mixed. No graphics defaults changed. Next inventory submission-heavy scene roots/material groups; normal driving and Windows/NVIDIA remain open. [Evidence](docs/test-reviews/render-cost-isolation-20261212.md).
- Optional pump native instancing is source-only and off by default (`--experimental-pump-instancing`). Functional and visual checks passed, but the longer held-scene repeat did not improve frame time reliably. Default activation was rejected; Windows RTX performance remains open. [Evidence](docs/test-reviews/static-instancing-20261212.md).
- Post-release local work: the seven-model parked-batching opt-in reuses imported LOD topology. Structural/cache/integration checks, a limited four-block live drive and source day/night distance/blue-light sweeps were reviewed. Local live-driving benefit is modest and frame times remain poor; small far-detail differences remain. The rally coupe needed an unobstructed follow-up. Defaults and published 0.3.1 packages are unchanged. Long gameplay, other fleet models and Windows RTX 4060 remain open. [Review](docs/test-reviews/parked-additional-held-20261212.md).

- Desktop release [v0.3.1](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.1) is public for Windows x64, macOS arm64/Intel and Linux DEB/RPM/portable. Released game commit: `f9a6cabbf7346ddc697964424d0b2a7d73f047de`.
- Build [48911694880](https://github.com/yeager/harbortownrollabout/actions/runs/48911694880) passed all scenario/layout/export/native-package gates. Six artifact checksums and resource-pack policy passed. [Package review](docs/test-reviews/release-0.3.1-package-audit-20261212.md).
- Both package mirrors and indexes are current. Signed canonical APT finds `0.3.1+apt1`; public RPM metadata finds `0.3.1-1`. The real APT configuration/download/start/remove exercise passed in an isolated root without changing system sources or package state.
- The duplicate tag build `48915823308` was cancelled. A follow-up workflow guard skips already published tag builds and prevents published-asset replacement; actionlint and read-only integration checks passed. Subsequent documentation/CI changes leave released runtime code unchanged.
- Windows RTX 4060 performance remains unresolved. Local Radeon live-driving captures still show expensive rendering and long stalls; the lower-quality Performance preset helps locally. [Measurements and limits](docs/test-reviews/live-driving-render-cost-20261212.md). Do not infer a Windows fix or acceptable frame rate from native startup tests.
- SandCat steering orientation is verified: upper rim toward windshield, lower toward driver. A40 modeling/integration and further asset-quality work remain unfinished. Continue the work list; the broad game goal stays active.

## Release builds

- CI package builds must remain GitHub release drafts. Do not publish a release or mirror it into public package repositories unless the user explicitly asks for publication. The user reaffirmed this after the 0.3.5 draft was built on 2026-12-14.

- Write all release notes in English, including drafts and package-only releases.

- Build the full set of release packages together when the user explicitly asks for a release. Tablet support is requested for iPad and Android tablets only.

## Playable in the main scene

- The 3D game runs on Godot 4.7 dev5 and supports English, Swedish, German, Spanish, French, Finnish and Norwegian Bokmål. Players choose Axel or Alma from the menu. The game saves their character choice and earned coins locally.
- Drive an ambulance, police car, fire truck, black SUV or taxi. Players can switch vehicles on foot and use mouse pedals, a steering indicator, horns and sirens. Hard braking leaves skid marks. The SUV also has a driver’s-eye view.
- The road network takes inspiration from Sjöstaden, with canals, bridges, small boats, waterfront houses, depot parking, a library, bakery, clinic and fire station.
- Traffic includes cyclists, emergency vehicles and slow A-tractors. Pedestrians greet the player. The central junction has traffic signals, and streetlights follow the day/night cycle. Weather and seasons support manual and automatic settings.
- Press T to open or close the phone. Players can choose F2 in Settings. The phone shows assignments and receipts in the selected language and keeps the 32 most recent messages.
- Three mission steps, roadside arrows and recurring taxi runs. 10 coins per rescue step and 15 per completed taxi ride.
- Players can ride or drive the Tvärbanan tram on a four-stop loop between the traffic lanes in the western district. The door sign reads “Vi åker inte till Ekerö” (“We don’t go to Ekerö”).
- Drive a motorboat in the southern basin, ride the scheduled Lotten ferry or watch the police helicopter on patrol.

- Four shops on the south side of Stationsallén have entrances players can walk through. Spend saved coins on cinnamon buns, berry cordial, ice cream, hot dogs, pizza and candy.

- The red-and-yellow flatbed tow truck has a modeled winch. Pick up a smoking car or one missing a wheel and carry it to the workshop for 20 coins.

- The hospital east of the north bridge has a covered ambulance intake that can be reached on foot or by vehicle. The interior ward is closed. The ambulance assignment picks up a patient at the square, drops them off in the intake, then continues to the marina with first-aid supplies. The patient handoff adds a receipt to the phone.
- A yellow and teal medical helicopter with skids and an enclosed tail rotor approaches the hospital, lands on its lit helipad, waits on the roof and takes off again.
- Drivers hold before a junction when its exit is blocked. Responding ambulances, police cars and fire engines can proceed on red when the crossing is clear. Automated road traffic pulls aside where there is sufficient space or waits before a conflicting crossing.

- A neighbor pushing a stroller and an older pedestrian using a rollator walk along the main street at different speeds. Both accessories have editable Blender models.

- Two low green cruisers with white roofs weave gently within their lanes and stop behind traffic.

- A wooden pier with bollards and ropes connects Lotten’s two landings. Four steps link each end to the western quay.

- The flatbed collects three flour sacks at the square in the morning. The sacks ride visibly on the bed and add 75 kg to the payload. Stop by the bakery to unload the sacks and receive a delivery receipt on the phone.

## Outstanding requests

- Prioritize vehicle models in the modeling queue. Review vehicle exteriors before interiors, then continue with buildings and other objects.
- Refine vehicle shapes, especially the BMW front, the fire truck, the police car, the Tvärbanan and the sitting driver. Improve water and window reflections, architecture and boardwalk based on image references.
- Review any remaining unsignalized crossings and playtest routes, dialogue, readability, sound levels and frame rate throughout town.
- Verify the Blender MCP connection. Blender 5.3.0 opens the bus source file locally and reports 285 mesh objects. The MCP extension loads, but its bridge refuses to start while Blender’s online access is disabled.

## Sources and verification

- The pump price test verifies that all eight main pump displays collectively show petrol 95, petrol 98 and diesel. Each of the 24 nozzle prices matches the corresponding tower price in the currency and number format of all seven languages.

- The bumper contact test checks that all 26 selectable road vehicles have an assigned operating mass, that 75 kg of additional load reduces the drive response for each, and that lighter and heavier vehicles exchange speed differently in contact. The patrol helicopter has a 3,200 kg gameplay mass. Its bank is based on the lateral force needed to follow the patrol curve. Sampling 24 points in Godot gave 2.85° to 5.66°.

- After the route 74 glazing and canal checkpoint changes, Godot 4.7 dev5 verified six bus stops, all 26 road vehicles and three special gallery activities, separate Axel and Alma save profiles, and all 24 resumed mission steps across eight vehicles.

- The water-exit and excavator tests verify recovery onto land when a saved bus or excavator pose is inside the canal. The water-exit test also reloads the bus on both bridge decks and verifies that each valid position remains intact. The city perimeter test treats the motorboat parking bay as a parking area and verifies that its east edge joins the carriageway. It also verifies 32 junctions, 49 street segments and all four perimeter walls.

- The Godot 4.7 dev5 weather transition test verifies that switching from winter to summer removes the tractor plough, tyre tracks, footprints and visible snow. Fresh winter snowfall restores the plough and snow footsteps and covers the previously cleared strip. A forward drive from the tractor selected in the gallery clears snow in the path of the cutting edge while leaving snow outside the blade.

- On a 120-frame rainy station approach at 960 × 563, disabling streetlamp shadows reduced the median frame time to 40.20 ms versus 47.27 and 45.65 ms in the surrounding runs with shadows. Starting shadow fade at 14 m instead of 24 m measured 44.04 ms versus 46.26 and 44.49 ms. That smaller difference was within run-to-run variation, so the game retains the 24 m shadow fade.

- In a fixed 1920 × 1080 daytime view at the western junction (x = −330), Godot 4.7 dev5 Compatibility on Radeon measured a 49.15 ms median frame, with 49.23 ms on repeat. Disabling sun shadows alone measured 47.95 ms, disabling the main game update measured 40.65 ms, and disabling 3D measured 16.67 ms. In separate 45-frame runs, hiding street trees changed the median from 48.81 to 48.52 ms. Hiding the repeated western buildings changed it from 48.58 to 47.92 ms. Neither isolated test explains the slow view. Reducing the gameplay camera far plane to 220 m lowered the western view from 48.48 to 27.81 ms median, with 49.20 ms on a repeat at 4,000 m. The bridge and western intersection were reviewed at both distances. Buildings beyond 220 m disappear from the far horizon.

- Godot 4.7 dev5 verified the central pedestrian crossings and all six tram junctions. The longest sampled red was 9.0 s at the central road junction and 6.9 s at tram junctions. The driving school course also passed its acceleration, braking, reverse, recovery and boarding test.

- Godot 4.7 dev5 on Linux with the Compatibility renderer and Mesa reported two GLES texture allocations at exit (87,376 and 65,532 bytes). The normal quit confirmation reproduced this from the menu and during play. A standalone SceneTree with only a current Camera3D, three rendered frames and then quit reproduced both allocations without any game scene or assets. The same SceneTree without the camera exited cleanly. Retest that minimal case when changing engine versions.

README.md contains the English playing instructions. Blender sources are in `source_blender/` and build scripts in `tools/`. Local reference photos retain their original filenames under `.local-memory/references/`. The tow truck reference filename starts with `codex-clipboard-56557bc1`. These photos are excluded from Git.

The public yeager/harbortownrollabout repository is the canonical project remote. The original private yeager/axels-emergency-vehicles repository is archived. Run Gitleaks before pushing. Check the current scenes, source and running game before updating an entry.

- The medic hands the first-aid bag to the player during the rescue mission. The bag stays on the quay after delivery.

- Both crossings on the central side street have pedestrian signals. Pedestrians wait at the curb on red and finish crossing if the light changes.

- In Tvärbanan’s driver and passenger mode, HUD shows the next stop, wagon speed and countdown at the stop in selected language.

- The front wagon double door opens to the short platform at each stop. The door blades slide again before departure in both passenger and driver mode.

- The train driver can call a double connotation with the H or screen button. The listener follows the front wagon in both trams.

- In the BMW’s driver’s view, you can look at the sides and up/down by dragging the middle button. The driver’s view is centered when you choose it again.

- The BMW's two front windshield wipers follow the precipitation. They sweep faster at stronger precipitation and finish the swipe in parked mode when it clarifies.

- The driver’s view was rendered in Godot with parked and folded dryers. The swipe was increased to about 73 degrees after the image control.

- The four roof modules of the player ambulance now light up nearby surfaces. The Godot test and image from the companion camera confirms the lights in fixed mode and the test controls both blink phases.

- The three emergency vehicles in traffic have blue light spills and alternating blue light groups. Traffic setting for solid or suspended blue light also controls the light spill.

- The sirenton of the traffic follows both the movement of the sound source and the listener. The Godot test verified the pitch of the tone as the boat and tram approach, the sinking as the boat backs off and the keynote when both stand still.

- The phone specifies location and errors during salvation, confirms the loading and displays the reward for the workshop journey. The loading and payment are also visible on the screen.

- When returning from manual to automatic weather, the forecast’s five-minute time begins. Automatic seasons start from the season chosen and retain it for half an hour’s playing time. Precipitation that fits the season continues at the prey.

- Hard braking in snow leaves wider grey tracks and subdued tire sound. Slask provides darker tracks than dry snow. Each track segment retains the color from the road when it was created.

- In the stores, “Your purchase” shows how many copies of each item have been purchased. The list is shared between the stores and reads from the locally saved purchases.

- The store menu has dark background and scrolling for longer shopping lists. In a game window of 800 × 480, the location of both kiosk buttons and a purchase of all six items were verified in the list.

- From the depot leads a signed walkway across the Stations Allén to the cafe. The sidewalk continues along the kioskens, pizzerians and candy shop entrances.

- The transition point between the depot and the shops at Stationsallén has walking signals, traffic lights and stop lines in both directions. The brake help of the car follows the signal.

- The brake aid takes into account the movement under the next frame and lights the brake light when it limits the speed. When testing at Stationsallén, the car braked from 8 m/s to stagnant before the line and continued with retained gas at green.

- When the car stops at the signal stop line, “Wait for green light.” The lyrics remain if the player releases the gas and disappears when the signal gives free passage.

- The Lottens salon window shines warmly when the city is darkening. The night mode was reviewed in a rendered Godot image from the dock and the current situation was checked without the windowlight.

- The canal water reflects Lotten's illuminated side window in dusk and night. The waves break up the shape from the location of the camera and the ferry. The night view from the dock is visually controlled in Godot.

- The engine boat’s wake is based on the stern and changes the length and lightness with the speed. The direction changes when backing. Forward driving was checked in the rendered Godot view and the parameters were tested at stops, backings and advances.

- The motorboat slows softly towards the frontier. With gas and rods, the player can turn back even from stagnant. The entrance and reboot at the northern line is tested in Godot.

- The outboard motorboat has a steering bracket in the Blender model. Motor housing, gear houses and propeller hubs swing together in Godot and are centered when the control is released.

- The engine boat now has a seated driver behind the control pulp following the Axel or Alma player selection. Alma was controlled in the rendered Godot view during boating.

- The motorboat’s red bathing lanes and green steering board lanes follow the clock light. Both sides were checked in rendered nightshots and the extinguishing was verified at present.

- The boat driver has an orange floating vest with backpiece, two front pieces, reflex details and buckle. The West follows the size of the figure and was controlled from both sides of Godot.

- The start and pause menu shows instructions for selected boat ride or tram role. The car selector and the car’s sound sample are shown only in the road activities. The shifts of activity and the pause button of the boat trip are tested in Godot.

- Reading greetings follows the main volume of the game. When sounds are stopped, ongoing speech and new greetings are displayed as text: “Hello!” was verified in Swedish, soundless mode in Godot.

- Tram driver mode shows gas and brakes down to the right. Mouse pedals also work when the player switches from walking in the pause menu. Test in Godot confirms acceleration with the left button and brake priority when both are kept down.

- The front tram cab has a separate Blender model with rounded blue nose, sloping windscreen, headlights and destination sign. The front was reviewed in a rendered three-quart view at the stop.

- Overhead wires and poles follow the tram loop. The middle car carries a pantograph. A Godot roof inspection and driving test covered four stops with opening and closing doors.

- Tram stops have double-sided name signs under the roof, bench and marked platform quantity.

- The tram status display shows distance in meters along the rails to the next stop along with name and speed, in Swedish and English.

- At the salvage on the eastern dock, the unloaded wheel is next to the car until it is picked up. All four mission steps were tested in Godot.

- Parked assignment vehicles cannot trigger pick-up while the player rides a boat or cross-course. Wearing tested at the same goal in five modes.

- At rescue goals, manual driving mode first shows that the player should stop and then which button helps. Tested that space speeds do not cross-stop the car and that assistance after stopping performs the mission stage.

- The task phone counter follows the four saved messages and zeroes when the inbox becomes visible after pause. Tested in Godot.

- The task menu shows Tax drives or Wearing missions when the respective vehicles are selected. The Swedish texts were tested by switching between taxis, salvage cars and ambulance.

- The start menu describes the first trip for the taxi and salvage car. The Swedish descriptions were checked at vehicle change in Godot.

- Left taxi passengers are shown on the sidewalk at the destination until the next pick-up. Three full taxi trips were tested with the correct drop-off point and 15 coins per trip.

- The player’s car and the AI traffic take into account visible taxi passengers and waiting healthcare providers. The Godot test showed that a car stopped for a passenger in the lane and drove on when the road was free.

- Traffic counts the length and width of the crashed car when braking. In a lane test in Godot, the car stopped behind the obstacle and continued as the lane became free.

- A red orange warning triangle with a self-evident reflex frame stands at both breaks and is removed when the car is loaded. Visibility was controlled through all four salvation steps.

- The workshop’s facade against the salvage target has two sectional doors with windows and a sign named Sjöstaden’s car repair shop.

- The workshop’s two garage doors have hot-white downward luminaires that follow the twilight. In Godot, the brightness and visibility of both lights were checked at night and day.

- After the drop-off, a car stands outside the workshop gate until the next pick-up. The player’s car and walkway take into account the parked car.

- AI traffic adapts speed and distance to how wet and snow covered the road. The same car was tested on dry, wet and snow-covered roads as well as on a passenger in the lane.

- Mark on both channel beaches as well as the sidewalks at the main streets now follow the same gradual snow cover and wet as the lane. The material values were controlled at four snow levels in Godot.

- The weather also affects the stone layer at the docks and the promenade. Wet granite darkens and becomes blanker, while snow gathers first more clearly in the joints.

- Rain drops create expanding rings in the channel's surface flaxes. The effect follows the floating precipitation and tons down at a distance. Control in Godot included rain, slack, snow and stop.

- Rain and snow directly suppress sunlight and shadow contrast as the cloud cover. Tested at three precipitation levels with a fixed day mode.

- The reflection map of Heaven suppresses strong highlights and gets a cooler tone in the mulet weather. Godot was started with the changed skieshader without compilation errors.

- Saved manual weather already applies when a new game session is opened, including road law and precipitation. Tested with saved snow weather followed by gradually thawings after switching to sun.

- When the snow melts, the ground becomes wet of meltwater. In Godot, the transition was snow-sol until the snow was gone and the roadway then dried.

- The rainfall particles are hidden in the shop view and are visible again outside. Entrance and exit were tested at all four stores.

- Cafe Bullen has a sheet of six modeled cinnamon noises on the counter. Each noise has a cinnamon spiral that follows the vaulted surface.

- Pizzerian shows a margherita on the wooden board at the counter, with creamed edge, tomato sauce and mozzarella.

- When the money is not enough, the store shows the amount that is missing and how the player earns coins. Swedish announcements and purchases with the exact price were tested in the cafe.

- Upon entering a store, the first item gets the keyboard focus. A purchase of a cinnamon boulder with Enter was verified with Godot’s input system.

- The store menu shows how to choose to be with Tabb and buy with Enter. In the kiosk, a purchase of sausages with bread was tried with these two keys.

- The intermittent final warning of the Kiosktest was identified in Godot’s verbose log as the AudioStreamWAV of the ambulance and its playback. Five repetitions of 250 ms between the released stage and the end of the test process completed the purchase without a resource warning. Normal play closure is not investigated in this test.

- Three separate graphic Godot processes during the X11 received the window manager’s normal closing message while the ambulance sir played. All three ended with code 0 without resource alert in the detailed log.

- The store receipt shows the amount and paid in Swedish and English. The Swedish receipt for a cinnamon boulder was checked against three drawn coins.

- The tow truck’s rear wheel lift has two modeled wheel supports with hinges and capture arms. The Blender source and the game model were updated and imported in Godot.

- Emergency braking aid for persons, in front of traffic and red lights uses the measured length of the car forward and backwards. The tow truck’s new wheel support is included in the rear dimension even when parked.

- Tree collisions use the front bumper's measurements when driving forward and the rear equipment's dimensions when backing. The test with the wearer stopped with less than a centimeter’s release in both directions.

- Parked vehicle collision surfaces are based on the actual outer edges of the model. On foot, the release was tested in front of and behind the wearer in three different directions.

- The depot has a separate paved box for the wearer and a closing line at the taxi site. The Godot test checked that the entire wearer’s footprint is accommodated on the asphalt after the start of the game.

- The door marker shows the name of the vehicle and F to step in. Swedish calling and switching from walk to carrier was verified in Godot.

- In the event of departure, the player ends up on the same door line used when entering. Tested that the wearer requires a stop and that the player can reach the same door again.

- The descent at the stairs of the ferry mode uses the height of the stairs directly. Verified with a parked ambulance at the western dock.

- The unit delivery is set off with location and replacement both on the phone and on the end screen. Three stages were verified with Alma and Swedish texts.

- The end-screen language change was verified by the Swedish-English-Swedish language selection signal in Godot. The delivery receipt was translated directly, the name of Alma was retained and the reward was paid only once.

- A port host in the orange jacket awaits at the marina during the unit delivery and keeps the bag after the handover. This and the receipt were tested through all three mission steps.

- The neighbor in turquoise jacket stands at the first aid target in the square with the hand height and lowers the arm after the aid. Both permits were verified by the rescue mission.
- Assignees can now greet when Axel or Alma arrives on foot. Goodot was checked without graphics.
- The BWM Y5 N70i has a seated driver who follows the game selection. Tested with Alma in Godot when switching between the camera and the driver’s view. The placement remains to be reviewed visually.
- The BMW driver’s hands follow the steering wheel. The hand positions of both figures were checked in Godot in neutral mode and in full steering rash in both directions.
- Axel and Alma have curved elbows in the BMW. Both poses were examined in rendered close-ups with the body hidden. The hand positions were also tested with a full rash.
- The driver’s profile and the faces of the pedestrians have modeled nose and ears. Both Axel and Alma were controlled in rendered images through the BMW side surface with the body visible.
- Deserted cars show yellow warning blinkers back and forth. Both pick-up sites, shipping on the flat and three light modes were verified in Godot.
- The tow truck displays separate instructions to stay, load and load off. Swedish texts were tested at all four mission stages with automatic and manual loading.
- Taxin’s stop shows when the passenger is to be picked up or dropped off, with Swedish and English text. Three taxi trips were tested through six stops, with automatic and manual assistance and a total of 45 coins.
- The waiting taxi passengers are facing the stop point of the taxi and holding up their hand. Direction and gesture were tested at the square, at the clinic and at the marina.
- Released passengers are placed at the measured height of the pedestrian surface and turn to the stop point of the taxi. All three leaves were verified in Godot.
- In taxi driving and salvage, the marking will show the way back to the parked mission vehicle on foot. Re-entry and replacement to boat or Tvärbana was verified in Godot.
- On foot, the return marker shows the door that was used when descending. Tested in Godot with blocked right door on taxis and carriers, including re-entry on the left side.
- Traffic begins to slow when the player is entering the lane within 1.4 seconds. Silent and motion away from the lane was compared to motion towards the lane in Godot.
- Cars tilt on a slow A-tractor only if it limits the distance forward. Tests in both directions with a pedestrian between and then five seconds of follow-up drive gave at least 4.3 meters of gap.
- Raggar car and A-tractor have their own synthesized tutors. The ring watch of the cyclists and the connection of the two new sounds to the traffic vehicles were verified in Godot.
- Paus interrupts tutors, tire sounds and read greetings and silences traffic sirens directly. Pause and return with simultaneous vehicle sounds were tested in Godot.
- Paus freezes the remaining reading time for temporary messages. Taxins confirmation was tested with 60 seconds simulated break and resumed countdown.
- The pause menu shows the current mission text from the phone. Six mission steps were verified in Swedish and English, with no double phone messages.
- Improved text contrast on bright buttons at the keyboard focus, mouse pointers and pressure. Rendering at 800 × 500 verified focused continuation button and two visible rows for the salvage mission in Swedish and English.
- The seaside school with plaster façade and copper roofs was modeled in Blender. School taxis pick up and leave students and bus route 502 operates four stops. Both assignments and payouts were tested in Godot.
- The BMW M3 E30, Volvo 240, Saab 96, Tesla Model S and city bus are available in vehicle selection and depot. Own Blender sources, tutors and low-measured electrical sound are included. Vehicle radio with its own instrumental loop starts with J.
- Compatibility, Mobile and Forward+ rendered the bus and school on the computer’s Radeon. play.sh You can start all three and choose AMD FSR 2.2 in Forward+. No measurement of frame rate or verification on other hardware yet.
- Line 502 shows the next stop on the front sign of the bus. Verified over four stops, a new lap and free run.
- All four stop posts show line numbers and stop names on two opposite sign fronts, directed along the respective streets. Checked in Godot.

Settings are available in a separate dialogue with tabs. The renderer is selected under Graphics and activated at the next start. Verified switch from Compatibility to Forward+ with FSR2 on AMD.

The western district connects to the road network in three crossings. The game limit is now 690 × 151 m. Axel and Alma use Blender-modeled faces and jackets. The bench with color samples changes jack paint and brew values have a special replica. Full speed has double top speed for road vehicles, quiet driving retains 30 km/h.
Rended close-up in Compatibility showed a grind under the head. The neck, hair, eyes and mouth were adjusted and controlled in a new game.
Snowmobiles from Blender with bands, skis, suspension and visible drivers. Sample in Godot with gas, brakes and disembarkation. The park bench has four legs. Axel has shaped sleeves, trousers, hands and shoes.
The snowmobile now has its own synthesized motorloop with speed-controlled pitch. Playback and vehicle selection were verified in Godot.
The two skis and rule of the snowmobile now follow the ruling rash. The driver’s hand positions follow the handles. Tested with control in Godot.
The terrain speed of the Scooter follows the snow cover. Try the western field with bare ground, half and full snow cover in both driving modes.
The snowmobile night light is based on the two Blender-modeled lamp glasses. The positions of both light sources were verified in Godot.
The night light was tested in Godot Compatibility on the western main street with the same camera and the lamps on and off respectively. Both candles together illuminate the asphalt in front of the skis.
The scooter driver now sits branch with curved knees. The model has footboards with grip on both sides. Checked from the side of Godot and test drive after reimport.
The main streets and cross streets of the western district have stretched midlines. All 185 markings controlled across the roadway and beyond the crossings of Godot.
The western district has 75 street lamps along the main streets and cross streets. Verified in Godot that everyone is lit at night and extinguished in the day.
The three western main streets have 2.8 meters wide walkway on both sides. Accessibility verified along six strings and across intermediate cross streets.
Five neighbors walk in the western quarter. Verified greeting at meeting and turning on the pavement at the end of the neighborhood in Godot.
The walkways along the western cross streets connect on a level around all ten blocks. Walking height and prosperity checked around every quarter of Godot.
Bus 502 is now picking up at the West Square and leaving at Västerängen. Godot test through all six stop exchanges with destination sign, reward and return to the square.
The passengers at the bus stops also welcome. Size and distance of the group is restored before placement when switching from school taxis to bus. Tested at western pickup and leave.
Night view compared to Compatibility, Mobile and Forward+ on AMD. The color space of the night sky is now converted by Godot, so the volcano modes do not show a light dusk at midnight.
In automatic clock mode, the light direction wanders through the day, with lower and warmer lights at dawn and dusk. Direction, shadow setting and continuity over the circadian screw tested in Godot.
The canal’s water materials spread light in rain and foam, with sharper sunblink on calm water. The ferry’s window mirroring uses the reflected vision line of the wave. Channel View with all three renderers.
Lotten pulls a V-shaped wake behind the active acre. The strength follows the speed of the crossing and goes to zero at the dock. Both directions tested and exceeded in Forward+.
The motorboat’s swallow starts from the stern at the front and from the bow when backing. Godot test with three courses, both directions and standstill.
The braking of the motorboat to the eastern shark limit is verified in Godot with the gas suppressed from 9 m/s at 30, 60 and 120 updates per second. The ship reached zero at the border and the boat was able to back off at all three frequencies.
A new boat ride starts at the engine boat’s original mooring point with zero speed and straight outboard. Verified by driving a tour and starting a new one in the same game instance.
The boat ride start menu now explains how the left and right mouse button works when driving. Swedish language choices and the translations of the boat instruction controlled in Godot.
Screenshots can be used with the left mouse button. Verified gas, brakes and drop off the pedal via Godots viewport.
Paus also restores the clickable screen brake. Trying to pause with the pedal suppressed, continuing and gassing again.
The motorboat stops if both pedals are kept down. Try driving forward, backwards and from stagnant, including dropping the gas to back.
The snowmobile drive band now has an open towing with dual wheels, meds and bandcams. The Blender model is exported and tested in Godot.
The snowmobile skiing tips now have lifting villages that follow the skis' steering rashes. Governance, gas, brakes and disembarking tested in Godot.
The front wagon on the snowmobile has modeled spiral springs with spring seats and separate shock absorbers. Both feathers are available in the export and the driving test in Godot went through.
The snowmobile leaves a centered, 40 cm wide brake track from the drivebar at hard braking. The tyre screams of the cars are used only for wheel vehicles. Controlled track instance and sound in Godot.
When snow covers the ground, the scooter’s drive tracks also leave during regular driving. Tested gas on bare ground and snow in Godot.
Fixed the brake light on the scooter. The lamp had a material type that the game did not recognize. Verified stronger light at brakes and returns when the brake is released. The back party also has lamp houses and arc.
Brake lights now also work for the classics, Teslan, the bus, the tow truck, the raggar car and the A-tractor. Tested brightness on all twelve selectable vehicles and two traffic models and the LGF reflex is separate.
The brake lights of the player vehicle will shine during the automatic wait at red even after the release of gas. Tested red to green in Godot with free lane.
Driving aid brakes in front of parked vehicles along the direction of the journey with the same vehicle measure as the collision control. At the store’s transitional point, the main hazard app decreased from 5.80 to 0.083 m/s per step at 60 Hz. I also tried free passage at the green.
The depot bus was partly in Stationsallén’s lane. It moved 2.6 meters into the depot and extended and marked the bus route. Verified soft stop at red and passage on green with all parked vehicles on site.
The guide from depot to cafe and street kitchen is located. Checked the texts of both depot signs in Godot by switching English-Swedish-English.
The snowmobile's two skis leave 12 cm wide sheep in snow. The positions of the tracks are taken from the joints of the skis. Tested switching between snow and bare ground during track formation in Godot.
Traces formed in the snow cover fade by thigh and are removed when the snow melts. Brake tracks from Barmark remain. Verified intermediate and zero snow in Godot.
Older brake tracks on asphalt are gradually hidden by the snow cover and appear after thaw. Visibility of verified materials and preserved traces in Godot.
The start script seeks Godot 4 and explicitly prioritizes GODOT_BIN, even for specially built engines. Tested against simulated 3.x, 4.x and special buildings.
Verified choices of snowmobiles, control, gas, brakes and disembarkation in the main stage with Godot 4.7.dev NGX. Added and tried Swedish text for the DLSS setting in the same engine. The test was driven headless.
Started the main scene with real graphics in Godot 4.6.3 on AMD Renoir and controlled four frames per renderer. All three were completed normally.
Godot 4.6.3, AMD Renoir, 960×540, VSync of, fixed simulation step 1/60s. After 30 heating boxes, 90 frame ranges were measured under 5,215 m of scooter drive per renderer. Median/95th percentile in ms: Compatibility 39.3/46.9; Mobile 41.9/57.1; Forward+51.2/58.8. A short drive per location.
Profiling of the depot vehicles in Godot 4.6.3 Compatibility, 960×540: four runs with the order visible/hidden/hidden/visible, identical movement 5.215 m. The MeshInstance3D of parked vehicle models was hidden in the test. The final image went from 8304 to 7610 draw calls. Median 40.7 and 41.6 ms with models, 38.9 and 37.4 ms without. The rest of the scene also needs to be profiled. The game's vehicle display is unchanged.
Vehicle-controlled assignments, separate progress in prey, family-SMS and eating buttons for ice cream and sausages in the kiosk. Tested allocation, replacement, homework SMS, both snacks, balance and happy indicator in Godot 4 with insulated savings file.
The fire truck’s control at the square has a modeled fire mail. Tested access, collision and completed inspection on foot in Godot 4.
The fire truck's inspection in the marina has an orange lifeboy on the stand next to the walking destination. Tested collision, accessibility and transition to the next mission in Godot 4.
Two people from the fire protection team meet the player at the health centre during the first mission of the fire truck. Tested the walking goal, the meeting and the transition to the inspection at the dock in Godot 4.
Current assignments are at the top of the phone even after the SMS history is completed. Verified vehicle replacement, Swedish heading and free driving in Godot 4.
The keyboard marking of the kiosk is moved to the next edible snack when the last portion is eaten, then to the first buy button. Verified with two Enter prints through Godots viewport and control of stock balance and coins.
Package assignments have two visible cartons in the square. After pick-up, the respective cardboard is shown at the drop-off point of the health centre or marina when the delivery is completed. Verified all four states in Godot 4.
Two folded blankets are visible at the snowmobile pickup point, on the scooter during delivery and on the recipients after dropping. The entire assignment was verified in Godot 4.
The phone’s SMS list can be rolled and opened at the top. Verified separately with Swedish text in Godot 4 and 640×360 windows.
The phone supports Page Up, Page Down, Home and End when the inbox is open. Tested keyboard events in a separate telephone view with Swedish text in Godot 4.
Pure imports of published origin/main b283268 into separate project folder: the main stage and depot started in Godot 4.6.3 Compatibility. Swedish SMS rolling through the main stage, package and file delivery and keyboard-controlled kiosk visits passed with graphics in 640×360 and isolated savings files. No scripts or engine failures in the test logs.
The vehicle selection task menu shows the assignment type before start. Swedish headlines for ambulance, police, fire truck, packages and file delivery verified in Godot 4.
The player’s mouth gets upturned mongipes after ice cream or sausage. Verified activation on the walking and driver model and return when the joy time has expired in Godot 4.
Mouse control with V and free pointer when the button is released. Axis, Alma and pedestrians have new facial features, clothing details and steps with curved knees. Tested time in the quaystacks with both gamers. Weather clothes follow the season and current rainfall for walking and sitting people.
At the start, all 25 people get their clothes already when the stage is built. Tested with four saved weather choices in Godot 4.6.3 prior to the first process frame.
The front wagon of the road shows the next stop on a stone-colored side sign at the door. Tested all three sign changes during both automatic and manual driving in Godot 4.6.3.
Four signal-regulated transition sites have targeted night lighting. Godot 4.6.3 verified day and night modes and that each candle canopy reaches the center of the transition site.
The eight wheels of the stroller and the roller tower roll after real movement and the respective wheel radius. Tires, rims, hubs and valves follow the same axis. Verified in Godot 4.6.3.
The pedestrians on the sidewalks of the main street turn and go back at both ends of the street. Verified coherent movement through both turns in Godot 4.6.3.
Daylight is subdued before automatic precipitation and gradually returns afterwards. Verified transition sun-snow sun in Godot 4.6.3.
The cloudiness of Heaven follows the same weather transition as the sunlight. Tested the celestial material before the snowfall and during the clearance in the main stage.
The four main crossings have painted stop lines in the right lane of the route. The location of verified markings against red light braking in Godot 4.6.3.
Two new family SMS about grandfather's mirror image on the Tvärbanan and the teddy's socket cap. Tested delivery and language change in the inbox with up-to-date mission at the top.
Escape closes an open phone and allows driving to continue. Also tested the Swedish closing button and the next Escape pauses the game.
Vehicle radion pauses at disembarking and continues in the same place when embarking. Tested both seat changes and shutdown with the radio action in Godot.
The stop braking of Tvärbanan counts with the movement under each frame. Verified all stations in driver and passenger mode at 30, 60 and 120 simulation steps per second.
The school’s taxi seat has a yellow double-sided TAXI sign at the assignment’s pavement curb. Controlled placement and both reading directions in Godot.
The school transport confirms that the student is in the taxi and the student thanks at the school. Tested Swedish text, pick-up and drop-off and exactly a payout of 15 coins.
Driving aid is verified in Godot 4.6.3: a rolling taxi does not pick up a pupil, a suspended wait begins again and a complete stop at both pickup and drop-off gives 15 coins exactly once without button pressing.
The store menu retains keyboard focus at language change. Tested that the ice cream button remains selected and two owned ice creams are displayed in both Swedish and English.
The shops show the wallet balance in the shopping menu. Tested the balance before and after an ice cream purchase and when the coins were not enough for sausages.
Coherent savings file test in Godot 4.6.3: school transport provided 15 coins, the ice cream cost four and was in the kiosk after recharging the main stage. The student could eat the saved ice cream; the next recharge kept the balance and showed zero ice creams.
The rear destination sign of the bus shows the line and the next stop even from the side of the camera. Verified six mission steps and free run in Godot.
The text size of the bus destination signs is adapted to the stop name. Checked the text width for all six names and the same size in front and back.
Verified six stops with the bus’s driving assistance: rolling bus served no stop, three drops gave a total of 45 coins and the next goal and sign returned to the square.
Pure imports from published 1c76c53: eight scenario tests in Godot 4.6.3 approved for mouse camera, stop lines, tvärbanan braking, school transport and kiosk-saving, bus round, winter weather, phone and radio. Each scenario used a separate savings folder.
Graphic control of published game code in Godot 4.6.3 at 960×600: Compatibility, Mobile and Forward+ rendered the bus mission. On the Compatibility image, the entire 502 SUBD was read from the companion camera.
The open phone releases the mouse pedals so that clicks during SMS reading do not gas or brake. Verified with the left and right mouse button before, during and after the phone view in Godot.
The mid-button trait now keeps the camera still when the phone or store’s shopping menu is open. Tested to pull back the camera after both views of Godot 4.6.3.
The phone’s current mission has a fixed location above the rollable SMS history. Tested position when scrolling, Swedish heading, unread messages and history without a mission.
At bus missions, two passengers await together and as many are visible after disembarkation. The number and position of the groups tested at the six stops.
Swedish stop information verified in driver and passenger mode through the entire Tvärbanan loop. During each stop, the correct station and six and four seconds remained; at the time of departure, the status line was switched to the next stop.
The first handed-in car remains in the workshop even while the next car is on the tow truck’s flatbed. Verified both salvations and two payouts of 20 coins.
- Slask combines scarf, rain hat and rain collar. The visibility of the garments in slask, snow, rain and residence was controlled in Godot 4.6.3.
- Automatic weather retains the manual forecast in five game minutes even at unusual seasonal weather. Tested with summer snow and gradual thawing in Godot 4.6.3.
- Rain streaks follow the fall direction and six-edge snowflakes vary in size. The life of the particles also covers high cameras. Weather tests run without graphics in Godot 4.6.3, visual control remains.
- Visual control from the compatibility ambulance camera showed dark spots even on full snow cover. The snow now covers the roadway gradually and has matte surface at full coverage. Compared before and after in the same view.
- Snow and hydrogen now also affect painted lanes, cycling quantities, passageways and parking boxes. Checked full snow cover from the companion camera in Godot Compatibility.
- The same winter view with the ambulance and total snow cover was visually checked in Mobile and Forward+ on Radeon Renoir with the Volcano in Godot 4.6.3. Assignment arrows, steering wheels and pedals are also visible there. This checks the look of the scene on this computer.
- Gas and brakes each have solid color and shape even in sleep mode. A printed pedal is lowered and has a light frame. The rest controlled visually in the camera.
- The boat's back pedal shows the right mouse button when backing and is visually released when the boat slips backwards. Both permits were verified in Godot 4.6.3.
- Land vehicles brake before both quay edges with the dimensions of the body and cannot turn out the corners over the surface of the water. Checked with the ambulance against both beaches and free passage on both bridges in Godot 4.6.3.
- Lotten received reshaped hulls, loops, landings, steering cabin and transparent salon with fourteen seats as well as hull mirroring in daylight. Final GLB imported and controlled in the channel's regular Godot scene. Backing and turning at the quay also tested.
- The player’s feet need support on the dock, sidewalk on the bridge or bridge. Even long walking steps are divided so that they can’t skip water. Verified both landings, the promenade and walking towards the quay edge.
- The model now features Lotten's high flag bars, upper reling, black fenders, yellow gates, lifeboys and waterline from the new references. Final game view controlled in Godot.
- Lotten takes passengers from both bridges. Ascension and disembarkation with F or the screen button when the ferry is inside. Steering and stepping out over the water is locked up while traveling. Goodot test of luck and return with the quay protection and the new model approved.
- Passengers at Lotten see the remaining seconds to the dock followed by the drop-off button. Swedish countdown checked visually on board in Godot 4.6.3.
- Both bridges show the waiting time for that bridge. Tested in Swedish at departure, at the opposite bridge and a second before arrival; boarding was activated upon arrival.
- Both stairs to the ferry are marked with double-sided LOTTEN signs on land. Checked the sign's readability from the street in Compatibility.
- On board, the player can choose the next bridge in advance and regret the choice. Tested interrupted disembarking and automatic disembarking on viable dock in Godot.
- With the phone open, F does not affect the ferry’s disembarkation or vehicle replacement. Tested F with open and closed SMS windows on board in Godot.
- Alma was given Axel's length when she left Lotten. A test that measured the scale even on the bridge failed before the change and passed afterwards.
- Persistent regression test for both directions of the Lotten, disembarkation of open water, foot attachment and preserved character scale can be found in tests/ferry_passenger.gd. approved in Godot 4.6.3.
- Radio with J also serves as passengers at Lotten. Player tests in Godot checked that the onset radio was paused on the walkway, resumed on board and paused upon disembarkation.
- The mission of the package cars sends SMS receipts for pickup on the square and the respective recipients. The entire package tour was tested with the Volvo 240, including three receipts and 30 coins.
- The next package follows the player visible on foot. Tested that both packages in the Volvo assignment are moved to the right recipient after delivery.
- The package follows the walking movement of the upper body and both arms are held forward during delivery. Reservation and handover controlled in Godot.
- The close-up showed that the hands disappeared into the carton. Adjusted arm angle and new control from the side show the closest hand to the outside of the carton.
- Testing tests/water_exit.gd Check that the player can get out of and in the car on both sides of the bridges and stay on board the motor boat in the canal.
- The plot shows a personal countdown when disembarking is selected. Swedish status in elections and regrets and disembarking at the next bridge tested in Godot.
- Assignment arrows are hidden at the time of ascension on Lotten and are displayed from the new dock at disembarkation. Tested with active mission in Godot.
- At both ferry docks, the walkway tour begins on the boards of the landing and leads via the quay staircase to the street. The position and height of the first arrow controlled in Godot.
- In the case of a vehicle change in the depot, the time for ongoing assistance and temporary status text is zeroed. Verified telephone assignments and restored times for taxi, bus and salvage car in Godot.
- The regression test in `tests/taxi_dispatch.gd` picks up a taxi passenger, switches to the bus and back, and checks the destination, a single fare payment and the next school pickup.
- The student who is picked up at the school tells us that the next stop is the health centre. Both the lodge and pickup were tested in Swedish.
- tests/bus_route.gd Try line 502 through six stop visits with automatic assistance, both destination signs, three ticket revenues and return to Torget.
- Traffic reacts to the visible player vehicle and parked vehicles. In an isolated Godot test, the car stopped 1.10 m behind the bus and continued as it disappeared from the lane.
- Automotives who have already taken care of an A tractor will remember that even if another car comes in between. Godot tests confirm that the titanium is restored when the distance to the tractor increases.
- The Porsche 911 GT3 RS is available in the depot with its own Blender model, wheel rig, engine sound and dumb. The body has shaped headlight houses, open cooler intake, sculpted hoods, wide rear screens and double rear wing. Driving tests compared to the taxi show exactly three times the acceleration of the first second and three times the top speed of both driving modes (90 and 237.6 km/h respectively). Departure and re-entry tested in Godot 4.6.3.
- The white backlight of the pot sits under the curved rear light ramp. The Godot test verifies that the brake lights shine at stops and that the backlight is lit upon reversal. The lower reflexes have separate passive material.
- The front-carbon fibre splitter of the porsch has a arched profile and rounded front edge that follows the bumper during all three air intake. Checked in Blender rendering and with driving tests in Godot.
- The sidoprofil of the porsch follows the new image references with white lacquer, red tenected rims, wide GT3 RS decor, carbon fibre blades behind the front wheels and reshaped air intake in front of the rear wheels.
- The buckwing range decreased by 11%, the depth of the wing profile by 24% and the height above the fortress by 21%. Less grid openings, folders with separate projectors, seals and transparent lenses. Checked from two rendering angles and with driving tests.
Both projector lenses shine with the half light at night. The switch between day and night is tested in Godot 4.6.3.
Manual weather changes now follow the same slow course as automatic. Godot test tests/weather_transition.gd Controls clouds before snow and the snowfall continues when switching to automatic.
Automatics can provide slask during spring and autumn. The weather transition test also checks that slask provides both hydrogen and snow on the ground.
During the winter rain, the people retain the scarf when the rain hat comes on. The visibility of the garment checked in Godot for winter and summer rains.
Reviewed rain and snow in a separately rendered Compatibility scene. The thickness of the snowflakes was increased so that nearby flakes are also visible from the side.
Particle systems only release the precipitation that actually falls. Tested in Godot that both emit particles when slack and shut down after arousal.
Precipitation is placed after the camera moves in the same frame. Tested with Lotten and Tvärbanan in Godot 4.6.3.
The pause of the game also freezes falling rain and snow. Godot tests verified the speed of both particle systems at pause and resume during slask.
Verified vehicle radio when switching from car to Lotten. The music paused on foot and continued from the same place on board.
Extended SMS history from four to 32 messages per game round. Verified reading of a family text message after 31 receipts, the unobstructed counter and that the oldest message disappears only at the next delivery.
The family now sends seven different SMS messages, including grandfather greetings from Lotten and mother’s cinnamon noise. All seven were delivered via the phone’s timer and displayed in both languages after language change in Godot.
SMS is displayed in a mobile phone of 248 × 350 with rollable history. Visually verified in Godot in Swedish. Axel and Alma have their own face shapes and portraits as drivers. The gait has weight transfer, curved elbows and heel-to-tow steps. Both were tested in Godot 4.6.3.
The steam rig measures the ground at heel and toe. Tested Axel and Alma with the toe on a 12 cm high test step and heel over lower ground.
Local Godot 4.7.dev.custom_build.f8d44ac6b: all seven tests/*.gd approved without reported motor or script errors in headless mode (bus, Lotten, walk, Porsche, taxi, water and weather).
The XC60 has new body, T-shaped lanterns and freed blue light ramp. Tvärbanan has new carriage baskets, moving belts and two cabins. Cars can run into other traffic and parked cars. The Bumper test controls contact and rebound.
The road traveler sits inside the middle wagon with a free mouse. The coupe has patterned seats, ceiling lamps, yellow handles and stop signs. Image from the passenger camera and three sign switches checked with local Godot 4.7 DVD.
The Perronger of the Cross Trail follows the curve along all three carriage parts. Six door blades against the perrong are opened at a break and closed before departure. Tested at all three stations in Godot 4.7 Dev.
The electric park cycle is folded with U on free ground. Axel and Alma can control, gas and brake. A neighbor goes on the sidewalk. Tested both players, wheel movement and stop and drop off at the bridge edge of the local 4.7-dev building.

## Local preliminary edition c8c5c83

- The glass car and the electric park cycle are included in DEB, RPM, take.gz and DMG in `~/Dokument/Axel-releaser/`. Select the files for c8c5c83. The RPM file is called `axels-spel-0.1.0-0.1.preview.x86_64.rpm`.
- The editable model of the Glass Car is available in `source_blender/IceCreamVan.blend`. H plays the melody. The glass round has three stops and provides ten coins per stop.
- The Linux package uses the local Godot 4.7-dev build and requires glibc 2.44. The Mac app uses Godot 4.6.3 and has verified Intel and Apple Silicon binaries in the same app. The integrity of the DMG file and the embedded game file have been checked.
- Remains for macOS: try running the app on a Mac. The preliminary edition is ad hoc-signed and lacks notarization.

## Vehicles and workplaces in the western district

- The MINI Cooper S Cabriolet can be selected in the vehicle menu and also stands at the depot. Open a coupe with the player at the driver’s seat. Sample in the main scene in Godot 4.7-dev.
- The Volvo EC950F and Volvo wheel loaders are set on the gravel pitch west of the depot. Both game models have been verified in the main stage. The machines are exhibition models with solid scooping.
- The granite wall encloses the game area. Sjökiosken, pizzeria and Sjöstaden Livs have walk-in entrances.
- The C8c5c83 package is located in yeager/deb-repo and yeager/rpm-repo. Newer local game changes are included in the next package only when built. Just create a GitHub release on explicit request.

The tram runs at street level on a 685.4 meter long loop with four stops, grass between the rails and lane in opposite directions. F at open doors allows the player to step on and off. The entire tour and protection of persons on the track were verified with Godot 4.7-dev. tests/street_tram.gd.

Six track transitions have signals for trams, cars and foot traffic. Red stops both automatic and manually operated tram. After yellow and a red time, the next direction gets green only when the crossing is free. Transition with tests/tram_signals.gd in Godot 4.7 Dev.

## Building, night lights and moped in the local game version

- In the eastern district there are four historically inspired residential buildings and seven modern Sjöstadshus. Six of the modern houses face the canal. The staircases behind glass shine warmly in the evening.
- Sjöstadens Pizzeria has brickwork, awnings and a menu in the window. Godisboden has 40 illuminated pick-and-mix bins. Tests covered walking in and out, buying pizza for eight coins and candy for four, and checking the wallet and inventory.
- Of 155 road and park lamps, 18 stand at the bench, promenade and bridge. The lanterns are lit and extinguished in the day cycle. The ground lighting at the bench is controlled by comparing rendered night images with the park lamps on and off.
- The canal reflects 15 lights along the quay and pier. Night views were rendered in Compatibility, Mobile and Forward+ using the local Godot 4.7-dev build on AMD Radeon. Testing DLSS on compatible NVIDIA hardware remains outstanding.
- Puch Dakota is available in the vehicle menu and in the depot. Axel and Alma can drive it, and a neighbor rides moped in traffic. Testing `tests/classic_moped.gd` covers, among other things, grip on the control, braking and vehicle change in the depot.

The tram’s Blender models have rounded cab fronts with recessed lights, arched roofs, gently curved sides and blue roof panels above the sliding doors. The destination display updates at each stop. The articulated gangways have rounded corners. The exterior was inspected in the local Godot 4.7-dev build. See docs/tram-exterior.png.

### Sjömackens pumps – visual assessment 2026-11-23

Comparison between the reference photo of the pump and [pump 3 and 4 in the game view](docs/sjomacken-pump.jpg).

| Feature | Score out of 100 | observation |
|---|---:|---|
| Silhouette | 94 | Three hoses and handles sit next to the payment terminal as on the reference pump. The compact number sign sits on top of the meter house. Its rounded corners are most clearly visible on pump 3 in the updated game view. |
| Color and readability | 96 | The yellow plate separates the black hoses from the socket. The handles have the same color as the respective fuel sign. The signs above the handles show both fuel and litre price. The yellow service door is also visible under the roof. |
| Exterior details | 94 | Three open bays with dark backs and light dividers house the nozzles. The hoses pass through fittings, and the service panel has a round lock with a keyhole. The housing corners are still sharper than in the photo. |

My visual overall rating is **95/100** rounded, with equal weight for the three parts. The assessment applies to the outside viewed in the reference photo.

### Shopping Moped's Model Assessment

Assessed against the supplied Shopper photographs using front three-quarter, side and rear three-quarter views taken in Godot with a seated driver. Each category carries equal weight.

| Feature | Score out of 100 | Observation |
| --- | ---: | --- |
| Silhouette | 88 | The tapered rear deck, single rear wheel and swept roof read clearly in profile. The front corners look squarer than the moulded shell in the photos. |
| Color and surface | 84 | The cherry-red panels, silver basket and black seat match the reference palette. Sunlit panels have a flatter sheen and the lamp lens loses definition at driving distance. |
| Driving position | 85 | The side view shows the rider’s bent knees and feet extending below the handlebar. The rebuilt vinyl backrest has a rounded padded face, a slight rearward rake and ivory piping around its perimeter. |
| Exterior details | 91 | The rear view shows both deck vents, the mesh side intake and the filler cap inside the tapered basket. The tapered basket now has continuous rounded wire rims, checked in a rear three-quarter game view. |

Overall visual score **87/100** (348 ÷ 4). The front shell corners and the surface finish remain the clearest discrepancies in these views.

## Renderer diagnostics

- On Godot 4.7 dev5 with Compatibility and Radeon Renoir, two texture RIDs (87,376 and 65,532 bytes) are reported at shutdown. The same warnings reproduce in a standalone scene with only a camera and a box, as well as when quitting Harbor Town through its confirmation dialog. Use the standalone scene as a baseline when investigating future rendering warnings.

## Release 0.3.1 preparation and occupancy, 2026-12-11

- Desktop release is being prepared in `/home/yeager/.codex/worktrees/release-0-3-1/harbortownrollabout`, branch `codex/release-0.3.1`, based on current origin/main. The original workspace Git base was 197 commits behind; do not overwrite newer public packaging metadata with its old copies. Preserve public display name Harbortown Rollabout.
- Loading-bay trucks now reuse the construction-truck cab and seated crew builder. Work-cab crew fit actual seat/floor bounds, with hands at the wheel. The 124-selection occupancy audit and site/warehouse regressions pass. Construction perimeter fences and six registered barriers were removed; 13 walking samples and a vehicle crossing pass. See `docs/model-reviews/vehicle-occupancy-20261211.md`.
- Numbered workflow dispatch accepts `release_version`, requires matching project.godot, and leaves a draft for inspection. Run 48847474207 failed a stale launcher-name test (fixed); 48847935458 was cancelled to include the user's driver/fence changes before publication. No 0.3.1 release has been published yet. Android/iPad signing remain deferred.

## Release gate failure, 2026-12-11

- Run 48853096358 is terminal failure, not live. Gameplay gate: 81 completed entries, 71 zero, 10 failed/timed out, then 45-minute step timeout. No 0.3.1 packages exist. Stop relying on earlier live-job notes.
- Local runtime copy overwrote newer published functionality despite the release checkout starting at origin/main. Reconcile against base 1bb4c411a and published main 09bd4afd0. Candidate buffers in ~/.cache/harbortown-tests/release-0.3.1-reconcile are outside the project and contain conflict markers; do not copy wholesale into runtime. Main has 117 conflict regions. Preserve the current local game/verified driver/fence fixes and newer published container, full-tram and save behavior. See docs/test-reviews/release-0.3.1-reconciliation-20261211.md.

- Partial reconciliation: warehouse job checkpoint/hidden walking-avatar support restored from published main while retaining fitted loading-truck crews; main saves/restores/clears the warehouse job at the appropriate points. Warehouse resume and full profile-resume (corrected siren-off expectation) now pass in isolated local runs. Do not copy stale main/warehouse buffers from release-0.3.1-reconcile over these changes. Other release gates and vehicle-ID migration remain unresolved.

- Verified reconciliation: street furniture saves/restores fallen mast directions using stable placement keys while preserving local strike-grid/oriented sweep and fixed roadside collision slots. Basket jobs save/restore lamp/kite stages, locate/repair fallen lamp masts, retain current diffuser/fault materials and show their arrival marker. Lamp target matches actual z=39.52. Road damage resume (headless + graphical), bumper contacts, basket resume and all basket jobs pass. Night captures inspected. Other release gates remain. Cached main/street_signals three-way buffers are stale; audit the both-added bucket module separately.

- User steering: current LOCAL device time is now default mode 3; saved manual day/night/cycle preferences remain, and the new localized Current time option follows the clock again. OS sampling is throttled to one second. Headless/graphical system_time and weather_transition passed; seven-language labels checked and Swedish settings image inspected. A40 articulated dumper and early Swedish police SandCat are new active modeling requests, not completed models. Sources/toolchain in docs/model-reviews/a40-sandcat-20261211.md. Blender 5.3.1 works via /snap/blender/current/blender, not the snap launcher.

- Release scenario launcher verified 2026-12-11: `tools/run_godot_scenario.py` creates fresh user-data directories, streams diagnostics and stops its own process group shortly after logged Godot errors (including split/color output), retaining trace lines. Nine Python checks, a real hung-assertion fixture (exit 1 in 0.635 s), a passing Godot model scenario and shell syntax checks pass. The Linux gameplay workflow uses it with the same 840 s cap and full scenario list. Container jobs still fail: 16 published yard helpers/11 constants and main integration are absent; retain both local hooklift behavior/latest GLB and published loading/save behavior, and resolve conflicting vehicle indices before publication. See the reconciliation review; no full release approval is implied.


- Container reconciliation 2026-12-11: published procedural carrier restored as appended ID 63, Volva Flakväx 6×2, with its cab/wheel code isolated in `environment/container_truck_model.gd`. Retains the newer GLB hooklift ID 59 and its jobs; its yard moved 85 m west to avoid obstructing the restored apron. Combined pavement cutouts retain all adjacent driveway openings. Full container jobs, route by normal arrows, checkpoint resume, both local hooklift scenarios, work-yard access, vacuum drains and full profile resume pass in Godot 4.8 RC 2. New `checkpoint_vehicles.gd` distinguishes published 55/56/57 from the known expanded untagged save layout and writes stable identity/progress keys in new saves; actual progress-loader/resume checks cover all three remapped IDs. Six PO catalogs pass at 1,048 messages. Four graphical Compatibility/llvmpipe views inspected. Current carrier rating corrected from unsupported 100/100 to provisional 60/100; refinement/FPS and other release gates remain. No main push or release is implied. Reconciliation buffers remain stale.


- Release gate reconciliation 2026-12-11: refuse_route now checks the localized Harbor Town town name in all seven languages instead of hardcoded SJÖSTADEN, measures actual uppercase text, and retains all livery/route/payment assertions. Full scenario passes. NumberVehicleSwitches uses word wrapping; tractor_grit passes large-text 800×600 in all seven languages, including the previous Spanish overflow. The Spanish scrolled control was visually inspected in Compatibility/Xvfb and fits on two lines. No model geometry, translations or gameplay assertions were removed. Next revalidate recovery_route and tram_platform_audit; full CI, release publication and FPS work remain open.

- 2026-12-11 recovery clearance candidate: static collision/turn SAT now uses actual asymmetric front/rear reach; road-mill conveyor special case retained. Padded initial contact falls back to actual body for tight-bay escape. New asymmetric_vehicle_clearance plus bumper_contact, practice_driving (actual-nose wall fixture), work_vehicle_yard_access and container_route pass. Full recovery_route clears previous workshop failure and second pickup, then stalls leg3 at (-20.15999,-2.350017), stationary cyclist (-21.87512,-4.179999) and Scooter neighbour (-24.20985,-3.65). Signals/rail 115.745m, junction INF. Next diagnose actual person/cyclist yielding; do not waive full gate or publish main.

- 2026-12-12 release candidate remains uncommitted on top of ee74b638e. Collision SAT and scooter circuit are verified locally, but recovery_route still fails at workshop departure. Rejected: scooter turn-away workaround only moved blockage to old endpoint; removed. Rejected: experimental reverse departure guide/controller; removed completely, tests/recovery_route.gd equals HEAD again, README unchanged. Final NPC uses native traffic dictionary (also in walker_data with traffic_route=true), closed Rect(-55,-48,55,48) lane3.2, mounted person actor + scooter model, two real wheels with radius metadata, native signal/queue/turn behavior. Skip traffic_route in pedestrian position/road-static lists to prevent duplicate/self obstacles; generic traffic still supplies dynamic collisions and on-foot blocking. Scooter.roll now displays abs speed for reverse. scooter_traffic_route, kick_scooter, emergency_defaults and traffic_turn_indicators pass; approved new images docs/verification/scooter-circuit-{start,route}-20261212.png. No code sync to original or commit/push yet.
- Direct stalled-pose contact audit found Wash spray column centre(-118.35,22), gap0.000259m at truck(-118.8176,18.19728), not just repaired car. Candidate layout now wash_center=center+(-10,0,-5)=(-140,12), STATION_PARKING(-125,0,26.2), repair stripe z+1.10, sign offset(-3.4,0,.7), tool cart(-3.2,0,0). References and pending checks docs/model-reviews/workshop-yard-20261212.md. Asymmetric test now inserts the original car-sized static box and hides actual workshop car so relocated layout cannot invalidate its regression. Latest asymmetric-yard-independent.log passes.
- LIVE own sessions at this note: recovery_route session52323 log ~/.cache/harbortown-tests/recovery-separated-yard.log; graphical layout audit session48131 log workshop-yard-review.log, expected images workshop-yard-{overview,repair-bay}.png. Poll these exact handles before restarting. Layout probe cache script asserts no repaired-car overlap and no wash working-area overlap with other solids. Earlier recovery-roomy-repair-bay failed with wash post contact; native-scooter-route also failed workshop; do not call either green. If latest full route still heads northeast into paint booth, next inspect path/arrows and provide a clear forward corridor at x≈-121 to Station Avenue35/37.35, including proper pavement opening. Do not blindly move more objects. No external blocker; main/release gate remains open, tram full-length hierarchy still pending too.

- LATEST 2026-12-12 correction: all earlier listed recovery/graphical handles are terminal. Final current yard is STATION_WASH(-132,0,14.8), STATION_PARKING(-125,0,26.2), sign offset(-3.4,0,.7), tool cart(-3.2,0,0), stripe z+1.10. Wash(-140,12) hit a price pylon; (-140,14.8) sat on curved tram pavement (.065 high) despite static boxes being clear. Finite placement probes in cache workshop-wash-{placement,surface-placement,dense-placement}.gd checked static solids then dense height/walkway/feet clearance. Final132 passed pump_prices (nine clearance samples, cleaning, seven-language prices), log workshop-wash-centred-clearance.log. Forecourt uses min(center.x-8.8,WASH.x-2.25), ends at north public-paving edge27.4; now has south4.5m wash crossing +6m unload crossing and north6m exit atx121. Resident driveway mutual-clearance includes wash. Fixed workshop_car bounds enlarged depth1.80 to cover measured actual1.748646 (actual overall3.9582x1.4615x1.74865); corrected local-frame actual bound audit passed. Earlier world-frame AABB report spanned origin and was invalid, not an actual collision.
- Final forward yard departure branch for RECOVERY leg%4==2 Rect(-124,7.6,13,29.7), straight x121 fromdrop toz31.35 thenR6 curve to(-115,37.35), onward(-105,37.35); original recovery_route test unchanged. No experimental Reverse guide/state/controller remains, deleted untracked recovery_departure test. This full route passed departure and got to next road, then failed at (50.37999,-.02,4.213765), heading(.699832,0,-.714316), speed0, signal/rail INF, junction INF, nearby moped(50.35,8.731603) stopped. Log recovery-forward-yard-corridor.log. Static/water/bridge contact still needs diagnosis; do NOT mark full gate passed.
- Own LIVE processes at latest note only: final graphical yard review session4425, log ~/.cache/harbortown-tests/workshop-yard-centred-review.log; focused junction contact audit session44643, log recovery-junction-contact.log. Poll these handles before restart. No full recovery test live. Both earlier visual layout views inspected, but images showed previous wash at140; final132 views must be inspected before public proof. Current static car/wash rectangles passed earlier audits; pump_prices and bumper_contact current logs pass. NPC scooter final native route + both riders + all11city/4boulevard wheels/indicators verified; added tests asymmetric_vehicle_clearance and scooter_traffic_route in workflow. No stages/commit/push or original-workspace sync yet. Original main/practice/recovery files were checked equal ee74b638e base, so selective sync remains safe once this candidate is ready. Broader release still gated by full recovery and tram hierarchy; performance work remains highest broad priority.

- LATEST END-OF-TURN 2026-12-12: no own tests or graphical processes remain live; sessions4425/44643/76333/80879 and earlier handles collected terminal. Final132 yard three views inspected and copied docs/verification/workshop-yard-{overview,repair-bay,wash-lane}-20261212.png. Numeric actual model bounds + fixed props and wash area pass; pump_prices final centred-clearance.log PASS; bumper_contact new-yard-bumper.log PASS. The physical apron was extended to meet both crossings; south gate atSTATION_WASH132 width4.5 plusdrop121 width6, north121width6. Former140 wash failed because curved tram pavement .065, not a missing asphalt material; finite dense surface/walkway/feet search rejected it. Full recovery with final forward corridor FAILED later at(50.37999,-.02,4.213765), same log recovery-forward-yard-corridor.log, no longer workshop. A focused reproduction in recovery-junction-contact.log and recovery-junction-detailed.log proves zero forward movement even with traffic_data cleared; no static SAT contact within2m, no positive _shore_overlap, surfaceheight-.02, controls true, mouse/pedal brakefalse, phonefalse, street_sweepergapINF, only nearbytree(43.2,r.133988,8.6) local(-2.059,0,8.158) gap3.098m (behind, not contact). Next instrument initial stopping_distance or drive early-return/input state (road_engine_load etc) in this focused cache script; do not assume traffic, bridge, tree or water without evidence. _play_bounds CITY_INTERIOR end170 (not55); practicefalseexpected. Exact x50.38 looked like a boundary but that hypothesis is not proved. Keep full release gate open.
- All current candidate changes remain UNCOMMITTED/UNSTAGED in release worktree atop ee74b638e and are NOT synced to original. Main current diff includes asymmetric static/turn collision math, native road scooter circuit + physical reverse wheels, yard/forecourt/curb cuts/forwarddeparture, enlarged repaired-car collisiondepth1.80. Newtests asymmetric_vehicle_clearance and scooter_traffic_route. Modified tests practice_driving (actual-nose wall fixture), kick_scooter (native directional lane wheel checks), traffic_turn_indicators (2-wheel scooter and physical roll sign). Original recovery_route and README had been reset; README now only adds correct north driveway sentence, not Reverse instructions. Docs/workflow updated; private/A40/import artifacts untouched. No commit/push/main/tag/release publication this turn. Before committing staged diff + gitleaks, outgoing scan beforepush as always. Candidate still requires full recovery repair + tram full-length hierarchy + full CI; do not mark broad goal complete.

- LATEST 2026-12-12 recovery integration: complete unchanged recovery_route PASS, exit0, log ~/.cache/harbortown-tests/recovery-scooter-refuge.log. Both pickups/deliveries and reward/save/reopen verified. Actual asymmetric canal SAT fixed false stopping distance at50.38; independent polygon body-water test + full water_exit PASS. All3 station driveway connections and public-road city_perimeter PASS. Scooter partial emergency refuge now continues forward until safe full pull-over; scooter_emergency_yield PASS (live signals/walkers, no pavement/overlap, fire clears corner), emergency_traffic PASS, scooter_traffic_route recheck PASS. Graphical refuge before/clearing inspected, approved clearing image retained. No own test or graphical process live; 87929/91441/54950/71042 collected terminal. Current verified runtime/tests selectively synced to original after checking original bytes equal release HEAD; no user source overwritten. No main/tag/release publication; full tram hierarchy and full package CI still open, RTX4060 performance unresolved. Broad goal remains active.

- LATEST 2026-12-12: recovery batch committed/pushed as988103de9 on codex/release-0.3.1, clean staged/outgoing gitleaks; original selective sync completed. New current-tram batch is not committed yet: scripts/tram_full_length.gd clamps boarding tread toactualdecklip +25mm andcallbacksrequireactualstopoffset<=1cm. New tests/tram_platform_alignment.gd audits live72-seat models,36cases/24leaves/12steps,short/displacedplatforms,partialextension/retraction. tools/tram_platform_audit.gd delegates tothisactualmodelaudit; original audit preserved tools/legacy_tram_platform_audit.gd forhistoricalGLB. tests/tram_full_length_start.gd fixtureupdatesreturn_distancewhenplacingreturntrain. Allcurrent gate/startup/weather/signal scenarios PASS; graphical main/returnentrycloseups +workshopsignoverhead inspected. Signcentre changedto(-114.5,0,8.4),bothsupportsfreeofpaving; west140.35 wasrejectedforoverlappingaccesspaving. Source links/evidence docs/model-reviews/tram-platform-current-20261212.md. Workflowalsoincludesfullstartup+weather.
- Rejected historical finished-tram restoration experiment: restored publishedGLB temporarily andportedFullTramModelservice,geometry,18saloonlights,42seats,controls,version3checkpoints. Platform/return/mainloop/checkpoint tests passed afterintegration, BUT lostcurrent72seats,roof/windows/handles/weatherdetails. ALLthoseexperimentalruntime/GLB/audit edits revertedto988103de9 beforecurrentfix. Savedonlylocally ~/.cache/harbortown-tests/tram-finished-restoration-experiment/{scripts,tools,vehicles}. NoexperimentalFullTramModelvars/service inlivecode. Do not copycandidatewholesaleorclaimpublishedmodelislatest. CurrentliveassetisintentionallyStudyCarhierarchyplusruntimefinishedinterior; oldgatewasauditingwrongconsumer. No ownprocesseslive after60202/59071/22870/91542/73555/56273 collected. Fullrelease/packageCI andRTX4060 performance remainopen; broadgoalactive.

- RELEASE CANDIDATE 2026-12-12: current tram/sign batch committed and pushed9612bcd8172a774be3afdaf5d4ecbf7f83f60beb, both staged/outgoing gitleaks clean. Runtime/tests selectively synced original after byte checks (original tools/tram_platform_audit.gd was absent, copied explicitly as new; no user file overwritten). Full desktop draft workflow dispatch succeeded and run48903628701 is CONFIRMED in_progress for this exactSHA: https://github.com/yeager/harbortownrollabout/actions/runs/48903628701. Monitor this run; do not restart on observation timeout. No main/tag/publicrelease/package repo mirroring yet. No own localtestprocess live. This note is a local post-push memory update, not part of9612bcd81.

- PERFORMANCE STUDY 2026-12-12 after9612bcd81: no runtime/source changes. Local inventory +three320-focused-sampleRenoirCompatibility960x600heldruns. Newcandidateindices55/34/63/58 eligible578/652/96/117meshes->17/8/11/9surfaces. Initialstreetviewnochangedcalls/primitives,66.496vs66.448msaggregate (notgain). Targeted60mwholecityviewscalls9891->8769,17889->16040,19190->17707,24965->23374. Butbias.25changed993/549/682/841pixels,max192–231; heavycropinspectedfront/glazingchanged. Localprobe bias1changed412/179/429/529pixels,stillmax190–228. Baselineframevary23->35msbetweenrunsandseveralmswithinblocks; rejectportableFPSgainclaim. DefaultOFFandsevenallowlistunchanged. Nextseparateno-LODgeometrycontrolfromLOD,inspectmaterial/transform/coplanarissues,thennear/moving/repaint/night/Windows beforeenable. Reviewuncommitteddocs/test-reviews/parked-additional-held-20261212.md inbothworkspaces; rawcache directories parked-extra-{held-day,far-view,far-view-bias1}-20261212 containCSV/JSON/PNG. Localprobes parked-geometry-inventory.gd,parked-additional-batch-inventory.gd,parked-extra-profile.gd (latestbias1). Allownlocalprocessescollectedterminal:28835,77731,64274 andinventorychildren. No newcommit/pushthisturn.
- Release run48903628701 remainsCONFIRMEDin_progressatjob150400769605,Checkgameplayscenariosbeforeexport,lastqueriedafterallthreeprofiles. Head9612bcd8172a774be3afdaf5d4ecbf7f83f60beb; remotemainstill09bd4afd0875539cea333ca10a43fd556f29d319; no v0.3.1releaseyet. Monitor samehandle,neverrestartonobservationtimeout. PublicationstillrequiresallCI,nativepackages,archive/PCK/file/secrets/SHA256review,thenauthorizedmain/tag/publicreleaseandindexeddebian/rpmrepoimports. Broadgoalactive.

- LATEST CI 2026-12-12: run48903628701 TERMINAL FAILURE (93/98 gameplaypassed), NOT live. Logs ~/.cache/harbortown-tests/release-9612bcd81-failed.log. Five failures:construction_site_open,junction_queue,vehicle_gallery_drive,tram_meetings,parcel_vehicle_missions. Local fixes nowALLPASS: actualhookliftparkedrearblockedopenboundary(-311,75.8),PARKINGz72->70(rear76.3->74.3),pickup/deliveryunchanged. Finitealternateplotsearchrejectedstaticoverlaps. Construction13walkingpoints+drivethroughPASS;hooklift_drive+2hooklift_deliveryjobsPASS;day/nightviewsinspected,dayproofdocs/verification/construction-hooklift-parking-20261212.png. SandCatthumbnailrenderedactualtscnvia tools/render_sandcat_thumbnail.gd tovehicles/sandcat_thumbnail.png,mainassignedstandaloneicon;gallerytestrecognizesSandCat/containerstandalones+container6wheels;all64road+3activitiesPASS. _vehicle_tasks CONTAINERreturnsCOLLECT/DELIVERexistingl10nkeys,31parcelvehiclesPASSandcontainer_jobsfullPASS. junctiontestnowobservesresumption>=4mpositivepacewithinoriginal5s:instrumentedfireactuallymoved10mthenlegitstoppedforroadscooter;initialyield+cruisercollisionguardsretained,fulljunctionPASS. tram_meetingshadall3eventsbutoldfixedstroke1.369/1.37nevermarkedshortenedstepopen;usesreturn_door_openingfullphase+actualdecklipandverifiedstroke,fullPASS. No gameplaylogicchangesforcingtrafficthroughrider;no timebudgetsweakened. CurrentfixesUNCOMMITTEDuntilreview/scans;originalsyncperformedonlyafterbasebytechecks. No ownprocessesliveafter33874/71309/47462/85686/83427/96626/48481/84501/97485andpreviousprofilehandlescollected. Nextcommit/pushbranch+NEWcompleteworkflowrun;oldrunmustnotbepolledaslive. Noassets/main/tag/publicreleaseyet.

- LODDIAGNOSIS 2026-12-12: completedlocalprofiles56283(noLOD)and84455(fullbatch),exit0,320focusedrowsapiece. noLOD bothoriginals+batchbias1e6:primitivecountsexactforall4views(1212299,1931736,2091562,2824093),samecallreductions,only11/5/5/18pixelchangesmax2/2/38/42;heavycloseupsinspectedsamefront/glazing. RootlargevisualdiffisLODselectionratherthanbasegeometrybaking. DefaultoriginalLODvsfullbatch:466/195/114/188pixelchanges,morecandidateprimitives,diagnostictimingonly. Rawcache parked-extra-no-lod-20261212 andparked-extra-full-batch-20261212 containCSV/JSON/PNG. Helpersource/defaultOFF/allowlist/cacheformatUNCHANGED. Nextpreservefullgeometry+evaluateGPUmemory/transitions/repaint/night/Windows beforeenable;donotclaimFPSfixed. Scenario-cachecleanupprobeonlydryrunfound0oldscenario-*dirsbecausefreshprofilesauto-clean;nothingdeleted. Reviewupdatedbothworkspaces.

- CURRENT VERIFIED STATE 2026-12-12: reconciliation batch committed/pushed as e1b52217ce6b0abd5758159c8d4973e944e8302e; staged and outgoing secret scans passed. Complete desktop workflow 48908215156 is live at export job150416552090, gameplay scenarios step in progress; translation/logo/launcher checks, Godot installation, import and runner checks passed. No main/tag/public release yet. Original workspace import completed after adding local docs/test-reviews/.gdignore to exclude research CSVs from localization import. Original SandCat model check rerun passed: actual rim upper-minus-lower (0,.305163,.120071), upper toward windshield. Runtime batching remains disabled by default; RTX4060 performance unresolved.

- FULL-GEOMETRY NIGHT STUDY 2026-12-12: local cache-only helper removes generated LOD, bias1, cacheformat3. Synthetic transformed-triangle/material/separate-part/cache-reuse/invalidation check PASS. Night/wet1, 320/320 focused samples PASS, session47460 terminal exit0 collected. Four calls10237->9676,17402->15919,18465->17067,22686->21288; medianms36.872->33.897,55.647->57.368,58.685->52.927,71.558->66.854. One view slower; image diffs420/194/129/166 max125/106/85/163, original LOD vs full batch primitives differ. First paired city images inspected; no default activation/RTX claim. Rawcache parked-full-geometry-night-20261212 + scripts/log; review appended. Production helper/release SHA unchanged. Workflow48908215156 job150416552090 still live gameplaystep at final query.

- FULL-GEOMETRY INTEGRATION 2026-12-12: cache-only candidate rehearsed actual ParkedVehicleLOD scheduler/existing7models; hysteresis, culling layer restore, collisionbounds, livefirelocker/lights, ladderexclusions and complete separatedrivingmodel PASS. Newrally/pickuppaintshare/repaint/reset PASS. Initialprobeindentationparseerrorcorrected; finalsession26448 exit0collected, log parked-full-geometry-integration.log. Productionhelper/default/releaseSHAunchanged. Does not verifyfouradditionalworkvehicles orWindowsFPS. Review/worklistupdatedinbothworkspaces.

- NATIVE INSTANCING STUDY 2026-12-12: resource+material sharedmesh groups localcacheonly. Inventory34models/theoretical2393savedsubmissions; stricter candidates63:433->71,58:411->93,37:340->32,42:306->55. Graphical synthetic transforms/material/bounds/exclusion/paint/visibility PASS viaXvfbllvmpipe; DummyheadlessreadbackidentitynotvalidGPUcheck. FirstcityprobeincorrectCONCRETE_PUMPfailedthenfixedPUMP_TRUCK; finalsession97376 exit0/320focusedcollected. Fourdayviewsdraw19335->17635,24921->22498,26925->24509,24597->23107; pixel0/1/13/4max0/4/43/11; ms38.627->40.092,43.698->43.585,51.375->53.645,57.104->55.715,notconsistentgain. View2candidatevisuallyinspected. Reviewincludesalllimits. Production/default/releaseSHAunchanged. Workflow48908215156 stilllivegameplaystepatlastquery. Nextisolateshadows/lightcostandmovingcamera/Windows;donotenableprematurely.

- SHADOW COST 2026-12-12: localprobe uses existing distantparkedshadow updater only, nobatching,320focused/exit0session76919collected. Fourdayms38.103->37.676,44.414->43.009,51.012->48.305,50.483->47.666; shadowsvisiblyremoved(view2inspected),GPUtimeimprovesbuttotalgainmodest; existingPerformancepresetalreadyenablesthis,no defaultsourcechange/RTXclaim. Rawcache parked-shadow-cost-day-20261212 andprobe/log; reviewupdated.
- DISK CLEANUP 2026-12-12: removed8obsolete rebuildableharbortown.exe/pckfiles from cacheWindows diagnostics/v2/v3/v4 packagefolders after lsof confirmedunused andSHA256manifestwritten. Exact2208651168bytes(2.06GiB)removed; latestv5,alllogs/source/researchkept. Manifest~/.cache/harbortown-tests/obsolete-windows-package-cleanup-20261212.json. Session69685exit0collected. Latestworkflow48908215156 job150416552090confirmedlivegameplaystep01:06:37UTC.

- RELEASE GATE PROGRESS 2026-12-12 01:08UTC: workflow48908215156 exacte1b52217ce6b0abd5758159c8d4973e944e8302e job150416552090 completed Checkgameplayscenariosbeforeexport SUCCESS (98-scenario gate); tablet-layout step nowlive. Translation/logo/launcher/import/runnerchecks alsoSUCCESS. Mainstill09bd4afd. No publish/main/tag yet; remainingtablet/export/graphicalSteamDeck/nativepackages/archive/PCK/secrets/checksums. PreparedlocalPCKenumeratoraudit-pck-files.gd inemptycacheproject; oldv5PCK2534files/0forbiddenpassed (notcurrentreleaseproof). BenignsyntheticPCKsource_blenderfixturecorrectlyrejectedexit1/oneforbiddenpath. Needrunagainonactualnewexports.

- RELEASE RUN48908215156 TERMINAL FAILURE: gameplay98gateSUCCESS, tablet4:3failed Spanishlongaddressclipping; noexport/assets/nativepackagesran. Log release-e1b52217c-failed.log downloadedusinghomediskTMPDIR after /tmpquotaerror. Realfix scripts/map_address_picker.gd sizessearchforlongesttranslatedfulladdress+normalstylepadding+clearicon,notonlyplaceholder. Both4:3(1200x900)and16:10(1280x800)FULLlayoutchecksPASS all7languages, speedometer/insetexcavatorchecksretained; logs tablet-address-width-{4-3,16-10}.log, sessions79927/99924terminalexit0collected. Spanishlongaddressscreenshot tablet-address-spanish-16-10.png inspected,entireaddressfits. Optionaltest--address-image=proofcaptureonly. Localizationcheck6PO1048messagesPASS. Changescurrentlyuncommitted; newcompleteworkflowrequiredaftercommit/scans/push. No defaultperformancechanges.

- TABLET ADDRESS FIX VERIFIED 2026-12-12: bothlayoutscenarios7languagespassed, Spanishproofcopied docs/verification/tablet-address-spanish-20261212.png andinspected. Originalclippingassertionsretained; optional--address-imageonlycapturesproof. Localizationall6PO1048PASS. Performanceexperimentdocscommitted8eef262ab; mapwidthfix/test/proof/releasenotesnextseparatecommit. Fullrun48908215156terminalfailedtablet,noassets. Re-runcompleteworkflowafterpush.

- CURRENT RELEASE RUN 2026-12-12: tabletfix+proof/releasenotescommitted f9a6cabbf7346ddc697964424d0b2a7d73f047de afterdocs8eef262ab. Explicitstagedlist/diffreviewandgitleaksprotectCLEAN; outgoing15commits2.09MBgitleaksdetectCLEAN. Pushconfirmed origin/codex/release-0.3.1 e1b52217c->f9a6cabbf. Newcompleteworkflow48911694880 CONFIRMEDin_progressexactf9a6cabbf (https://github.com/yeager/harbortownrollabout/actions/runs/48911694880),dispatchsession86969exit0collected. MonitorTHISrun,old48908215156terminalfailure. Originalsourcebothmap_address_picker/tablet_controlsbytecheckedagainste1then synced; originalrelease-notesfilewasabsent,copiedasnewafterinitialsyncscriptstoppedatmissingfile; no user source overwritten. Noownlocalprocesseslive; no main/tag/publicrelease/assetsyet. NextfullCI/nativearchives/PCK/scans/checksums thenauthorizedpublicationandindexedAPT/RPMmirror.

- LIVE DRIVING STUDY 2026-12-12: cacheharness normalengine/gameprocess+normalpedals30s,roadx-209..-189.5/z-42,forward/reverse,no crashtow. ActualWMsize960x563(REQUEST960x600notactual),daymode0/dry,cap0/vsync0. Default287focusedmedian98.534/p95128.28/p99213.44/max599.65ms,entry9156.20excluded,main9.7/renderCPU64.286/GPU65.564ms,25841calls/2.604mprim. ExistingPerformance+adaptive431focusedmedian61.547/p9576.19/p99147.70/max2224.12ms,entry21998.23excluded,main12.048/renderCPU19.218/GPU20.892ms,5891calls/.422mprim,medscale.55/view130/shadow12/LOD4. Imagesinspectedblurryqualitytradeoff,NOTsinglevariableABBA/RTXproof. Thirdcallbackprobe557samples each:fountain.013/construction.141/plant.143/warehouse.258/komodo.005msmedian(sum.56),allmax<.75ms; wrapperchangescallbackorder,noperfgainclaim. Currentruntimeunchanged. Reviewdocs/test-reviews/live-driving-render-cost-20261212.md inbothworkspaces(uncommitted); allcacheCSV/PNG/logsretained. Rejectedinitialtrialmode2cycleddaynight; next45swatchdoghitextremestallthen120souterguardfinalcapturebudgetstill30s. Allownedprocesses72428/52523/37993/77921/76210terminalcollected; failedlatehostsamplerfoundprocessalreadyfinished,norestartneeded. /tmphugeunrelatedStellariumfilesandotherappsleftuntouched. Nextmeasureengine/transform/renderingstallsnotthrottlecheapworksitecallbacks. CI48911694880job150428427598confirmedlivegameplaystepat01:33:07UTC.

- RELEASE PUBLISHED 2026-12-12: fullCI48911694880ALLSUCCESS incltablet/export/graphicalSteamDeck/nativeWindows+Ubuntu22.04+Fedora43+bothMac. SixpackagesdownloadedSHA256SUMSallOK. Pack2573paths0forbidden; exactsamePCK90f016e56279496f9aeaa97229a0f65d6caa8389dda2ae2802d29a9a3b203813 acrossplatformexports+bothMacDMGs. Linuxformatsfilelist/exe/icon/license/PCKhashanddesktopnamesPASS. Macarchitectures/names/localeinherit/minOS11/PCKPASS. Windowsnativeinstalledfilelist5filesreviewed; stableinnoextractunsupported6.7.1,nativeinstallerpasses. ELFmaxGLIBC2.34 matchesdeps. LocalfreshLinuxexportstartupPASS(ObjectDBexitwarning). Afterredactedoutgoing15commitsscanCLEAN,pushedmain09bd->f9a6cabbf, publishedv0.3.1at01:54:18UTC exactf9tag/main withEnglishnotes. Tagduplicate48915823308CONFIRMEDcancelledterminal topreventclobber. Officialcopiesmirroredpublicreleaseharbortownrollabout-v0.3.1inbothrepos/SHAexact. RPMimport48915860576SUCCESS+publicmetadata0.3.1-1verified. Debianimport48915857392job150442545450stilllivePagesdeploy; isolatedsignedAPTcurrentlyold0.3.0+apt1pendingPages, normalURL/keyvalidated,no systemsourcechanges. RetrySAMEjob/isolatedAPTsetupafterdeployment. All14oldernotesreadEnglish. Packageauditdocnewuncommittedpluslive-drivingreview/worklist/memoryawaitfinalAPTproofthenexplicitdoccommit/scans/pushmain. RuntimecurrentHEADf9unchanged. Allowncommandhandles4975/39465/98641/25793/25925/73045/3425/80598/72126/73324/51266/37433/8098/98539/13550terminalcollected. Packagecachepath~/.cache/harbortown-tests/release-f9a6cabbf, audithelperpathsrecordedinreview; no privatekeysdownloaded. Broadperformance/A40/assetqualityworkunfinished.

- FINAL RELEASE MIRROR VERIFICATION 2026-12-12: Debian48915857392SUCCESS, RPM48915860576SUCCESS. Canonical signedAPTcandidate0.3.1+apt1downloaded; realpostinstunderDPKG_ROOTdownloadedpublicmirroredDEB/checkedb458SHA/exe+cookedPCKmatchofficial,repeatconfigureidempotent,isolatedheadlessstartandpostrmremovePASS. Session41586exit0collected; no systemDPKG/sourcechanges. PublicRPMindexSHA/deps0.3.1-1verified; bothmirrorassetdigests exactofficialcopies. Guardfollowup .github/workflows/packages.yml skipsalreadypublictagpushesandrefusespublicassetoverwrite; actionlint1.7.12(binarychecksumverified)PASS; actualpublished/draft/manualpreflightanduploadgatesPASSwithallmutationsdeniedintesthooks. Gamecodediffsincef9empty. Readme/releasenotesMac11/ad-hocfactsandlocalreviewdocsnextcommit/pushafterstaged/outgoingsecretchecks. OldAPTmetadatawasobservedbeforePagesfinishedthenrecheckedcurrent; donotrebuildoldworkflows.

- POST-AUDIT CACHE CLEANUP 2026-12-12: revalidatedall6publicGitHubassetdigestsagainstcheckedSHA256SUMS; lsofconfirmedunused. Removed10redundantWindows/Macexports/templatesanddownloadednonDEBpackagecopies,3539029395bytes(3.30GiB); manifest release-f9a6cabbf/cache-cleanup.json. CurrentDEB+Linuxexe/PCKretainedforongoinglocalinstall/perf; allJSON/lists/logs/checksumskept. EarlierobsoleteWindowscleanup2208651168bytes makes5747680563bytes(5.35GiB)total. No sourceorplayerdatadeleted. OriginalREADMEandworkflowdifferedfromf9baseandwerepreservedratherthanoverwritten; publicmainchangesareinreleaseworktree. Updatedreleaseauditretentionstatement.

- RELEASE 0.3.3 2026-12-14: source/tag 0719a16d8da2228225db9a13e1302c88eff862d4, full CI 49184596827 success including gameplay, tablet, graphical Steam Deck and native package jobs. All six downloaded packages match SHA256SUMS/GitHub digests; Windows installed-file SHA/startup, Linux DEB/RPM exact payload/dependencies, both Mac DMG names/architecture/PCK pass. Shared PCK SHA 1197554942253adcdb41cd461538e7d9df32249a783f0082812e63a99f244d07, 2586 files/0 forbidden. English notes; public release https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.3. Debian mirror 49188582055 success; public signed APT 0.3.3+apt1 isolated download/configure/start/remove passed. RPM mirror 49188581929 success; public metadata 0.3.3-1 exact checksum/deps passed. Full review docs/test-reviews/release-0.3.3-package-audit-20261214.md. Windows RTX 4060 gameplay performance remains unverified; 30 FPS target not yet met in all local Radeon city scenes.

### 2026-12-15 — desktop release 0.3.5 completed

Published v0.3.5 at https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.5. Source/tag afe8e15556d776d541ac9cb88b4b79d8b6698c8e was scanned and fast-forwarded to main before publication. Full workflow 49619472366 passed all scenarios, exports and native Windows/Linux/Mac Intel/Mac ARM packages. Earlier 49613737603 failed four stale test assumptions; corrected tests passed locally and in full CI. Six assets plus SHA256SUMS verified against GitHub digests. Shared PCK 763c38e6839c536cf17aed7668977232301670d8e97c19c1af7473fe702e2a61: 2598 files, zero forbidden/private artifacts or internal MD5 failures. RPM runtime equals DEB; native Windows verifies nine installed hashes; both Macs verify actual DMG/PCK/architecture/minimum OS/signature/startup.

APT import 49627558499 and RPM import 49627566095 succeeded. Signed public APT selects harbortown 0.3.5+apt1; fresh download/configure/reconfigure/start/remove passed under isolated DPKG_ROOT with identical runtime and no host source/package changes. Headless check-startup emits ObjectDB shutdown warning (246 instances), exit 0 and both menu/speedometer markers; cleanup remains on work list. Public RPM 0.3.5-1 has exact SHA 5849d68601dff1e8b119ffe800f8324b94e66e47aa4f1cc56d2af13cde6643a3 and mirrored URL. Full audit docs/test-reviews/release-0.3.5-package-audit-20261215.md. Local evidence/plan in ~/.cache/harbortown-tests/release-0-3-5-20261215. No owned test/watch process remains.

Release checkout /home/yeager/.codex/worktrees/release-0-3-5/harbortownrollabout, branch codex/release-0-3-5-20261215. Original dirty R&D checkout /home/yeager/.codex/worktrees/release-0-3-2/harbortownrollabout preserved; do not reset or blindly sync it. Engine experiments also preserved and NOT included: pinned editor/templates remain a1e61e9170d7ad3283da054b7c7618392f2b8b62. Experimental binary d5c33736245d85021fe04aee5aef6080bab90c45a1ac65e721519541a5cd38a9 not installed/published. Continuous ladder experiment matched pixels but failed geometry gate in 19 night frames; remains off. Broad FPS/model-quality goal and native Windows RTX 4060 gameplay verification remain open. No further release without explicit request. Mobile signing remains deferred.

## Desktop release 0.3.6 — 2026-12-17

Published v0.3.6 from 36226bb5d6c73f789f1bae40ee0b9c318b9d683c after workflow 50136737234. AX40 is under Work vehicles, uses gravel tasks and ships its collision JSON. The gallery checks its own six wheel pivots. Shore checks use both articulated sections. Dedicated bridge and gravel scenarios run in CI.

All six assets match SHA256SUMS and GitHub digests. Windows installed files, both mounted Mac images and three Linux packages share PCK ce85009a1f64523b35465de04140f0a7243fd6473c81fa874f94241880005659. All 2694 internal hashes passed. Original DEB and RPM mirror hashes match. Signed APT selected 0.3.6+apt1 after run 50145089706. RPM primary metadata verified 0.3.6-1 after run 50145094891. Windows RTX 4060 gameplay speed remains unverified.

## Generic vehicle descriptions — 2026-12-22

- Public vehicle names must describe the vehicle type without manufacturer or model names. Internal resource paths, fleet indices and checkpoint keys remain stable. Generic names are translated through the existing catalogs.
- `scripts/vehicle_labels.gd` centralizes road/extra names, gallery categories and explicit compatibility aliases. Old favourites and receipt subjects migrate before validation; new receipt subjects use the same conversion. Unknown future favourite names remain intact.
- Reference credits and compatibility aliases retain accurate source names. Baked-in manufacturer lettering requires a targeted asset edit, preserving body geometry and service/registration markings. See [verification](docs/test-reviews/generic-vehicle-names-20261222.md) for acceptance status.

### Named sister ferries — 2026-12-22

- Lotten and Lisen are proper vessel names, retained as an explicit exception to generic manufacturer/model descriptions. UI templates read `vessel_name` metadata, defaulting to Lotten for old assets. Preserve the named-landing quest/audio/save identities. [Verification](docs/test-reviews/ferry-vessel-labels-20261222.md).

## Radio additions — 2026-12-22

- Seven new original Suno recordings, one per game language, use existing language-aware MP3 discovery and metadata conventions. The remaining new compositions stay in Suno. Preserve the existing -16 LUFS target and avoid loading all songs at once. [Sources](docs/radio-additions-20261222.md), [verification](docs/test-reviews/radio-additions-20261222.md).

## Scene-wide rendering standard — 2026-12-22

The requested rendering/material upgrade applies to previously made models as well as future work. Follow [the standard](docs/rendering-standard.md), audit existing capabilities and material semantics, and validate renderer-specific visual quality and real-time cost. Adding every effect unconditionally does not establish acceptance.

## Higher default road camera — 2026-12-22

Untouched road views are 0.75 m higher, with continuous first manual adjustment and protected custom, cockpit, workplace and garage views. Pinned-engine scenarios and actual city comparisons pass. [Review](docs/test-reviews/default-exterior-camera-20261222.md).

## Side-only driving HUD — 2026-12-22

Keep the top HUD center clear. `scripts/driving_header.gd` owns two content-sized side panels; mission/status stays with the logo on the left and wallet/pause/actions on the right. Layout updates are event-driven and coalesced. The phone scroll viewport and right utility offset adjustment keep controls reachable around wrapped text/radio cards. [Verification](docs/test-reviews/side-hud-20261222.md).

## Existing rendering/material audit and local build — 2026-12-22

The [pipeline/fleet audit](docs/test-reviews/rendering-pipeline-audit-20261222.md) identifies uneven material coverage and supported renderer boundaries. Two-car tyre/alloy PBR and opt-in GL SSAO remain private trials; no scene-wide quality or FPS approval. The [exact local 80f14f5f export](docs/test-reviews/local-hud-radio-export-20261222.md) passes PCK/source/content and graphical startup checks and is the current verified launcher target. Native package run 51164665545 is separately pending; no release was created.

## Current Bakery FPS route — 2026-12-23

The ambulance's warning lights alter traffic yielding and stall the old Bakery benchmark drive. Two current-main, no-lights 240-frame controls now traverse about 29 m with matching positions, draw counts and graphics settings. They reproduce slow frames at 152 and 220; no FPS gain is established. The first draw-thread attribution attempt was invalidated by host memory pressure. See the [route evidence](docs/test-reviews/bakery-gles3-stage-probe-amd-20261223.md#current-main-no-lights-driving-baseline).
