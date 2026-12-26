# Full-size Lisen boarding pilot — 26 December 2026

## Scope and references

This is a **private, one-landing feasibility fixture**, not an active game vessel or a second sailing. It rebuilds the [full-size static Lisen study](lisen-fullsize-pilot-20261226.md) so its four Bob 1.3.1 gate leaves remain separate delivered GLB meshes. The hull keeps the published 18.98 × 6.88 m dimensions from [Ressel's Lisen vessel page](https://ressel.se/ms-lisen/) and the independent [Skärgårdsredarna listing](https://skargardsredarna.se/fartyg/m-s-lisen/). The three sister-ferry photographs supplied by the user informed the white saloon, turquoise hull and open end decks; no photo pixels were copied. [Lotten's active walking system](../test-reviews/lotten-walkable-decks-20261222.md) remains unchanged.

**Source provenance correction, 27 December:** The original east-city Lisen scratch source originated from historical game commit `49f3e2035d6df9196ab680f182151837ceb5b09c`, identified by its tracked worklist blob. It was not an archive of authoritative current `main`. Its no-driver, upper-deck, localized-gate and graphics results were historical-source pilot evidence. The later section titled “Rebased current-main pilot and water clearance” separately records the fresh exact-main recheck. The active game was not changed by either pilot.

The scratch source and complete log are at `/home/yeager/.cache/ht-lisen-boarding-slice-20261226/RESULT.md`. The fixture adds two pivoting fore gate leaves, a short docked ramp, a jetty pad and a lower-deck reference. It copies the production `ferry_walk.gd` collision and walking code, with only private extra dynamic-root names for the independently hinged leaves. A provisional deck lamp supports the night inspection view.

![Closed fore gate](../verification/lisen-fullsize-gate-closed-20261226.png)

![Open fore gate](../verification/lisen-fullsize-gate-open-20261226.png)

![Open fore gate at night](../verification/lisen-fullsize-gate-night-20261226.png)

## Measured result

- The delivered GLB has 12,068 base triangles across nine static material meshes and four separate gate meshes. The walking collision builder accepted 11,916 triangles after its normal floor/height filtering.
- The fore leaves rotated through 21 sampled positions. The production capsule query found the centre opening blocked when closed and clear when open for both tested body sizes. The transfer gate rejected closed boarding and admitted open boarding.
- Axel-sized (1.715 m) and Alma-sized (1.511 m, 0.88 scale) **proxy bodies** crossed the gangway and reached five supported lower-deck targets, ending near local z=+4.91 m. These are geometry-sized proxies, not the real character meshes, gait or input UI.
- Fresh absolute-XDG pinned Godot NG runs had no logged errors. The isolated headless run observed 1.75 ms to load and instance the GLB and 8.23 ms to build the local collision; the AMD OpenGL Compatibility run observed 2.86 ms and 14.21 ms respectively. These one-shot figures are not a controlled startup or frame-time comparison.
- Matched 1280 × 720 AMD views show the closed and open gate and a readable, provisionally lit night ramp. With the proxy hidden, the fixture rendered 15 draws / 11,904 primitives; with one visible proxy, 16 / 11,916. These include the scratch ramp and jetty. No live-city traffic, second-ferry memory, FPS or native Windows/macOS result is established.

## Integration blockers

### Eastern-quay landing survey

A scratch-only AABB survey found one candidate berth without disturbing Lotten's current docks or route. A stationary full-size Lisen centred at world X=80.5, Z=25 occupies X=77.06–83.94 and Z=15.51–34.49. A separate end-on platform at X=79–88, Z=36–39 leaves a 1.51 m hull/platform gap for a movable boarding ramp and meets the existing eastern promenade at X=87–93. Source-grounded plan clearances are 3.06 m to the east water edge, 9.71 m to the southern bridge, 21.01 m to a conservative Lotten route box, and 5.75 m from platform to the motorboat launch pier. The survey's repeatable assertions and full measurements are in `/home/yeager/.cache/ht-lisen-landing-survey-20261226/RESULT.md`.

The existing solid quay wall at X=86.75–87.25, rail at X=87.45–87.55 and coping stones cross Z=36–39. They need a deliberate pedestrian opening and re-batching; simply placing a platform there would block boarding. Scripted police patrol stops, marina berths and the motorboat berth lie outside the static footprint, but player-controlled boats can enter it. This geometry survey does not verify dynamic traffic, water-height/ramp slope, real Axel/Alma walking, or live-city startup and frame cost.

The active Lotten landing has a 6.32 m ship ramp end and 7.08 m jetty end, while Lisen's half-length is 9.49 m. At the current boat position and either landing, the full-size hull would overlap the existing end jetty by **about 2.5 m** longitudinally and intrude across its shore-side width. The landings, bridge and water clearance need a new spatial design. `scripts/ferry_walk.gd::restore` limits saved local positions to ±3 m across and ±7.1 m along, smaller than Lisen's usable full-size deck; vessel-specific bounds and legacy save handling are required.

The active game has one ferry actor and schedule. Real Axel/Alma walking at both ends, moving-gate sweep holds, deck and gangway collision in the city, boat/traffic yield, save/resume, startup/draw/memory/frame cost and graphics on each native platform must pass before Lisen can join the game. The vessel's silhouette and interior also remain below the requested 99/100 likeness goal.

### Eastern-quay city integration pilot, 26 December 2026

A later **scratch-only copy** of tracked `HEAD` opened the east quay wall, rail and coping at Z=36–39, added a separate guarded platform and a ferry-attached rising ramp, and placed the full-size Lisen at (80.5, −0.97, 25). It did not edit the active source or Lotten route. The copied game reused production ferry collision/motion methods with Lisen-specific gate pivots and saved-local bounds. The private source, logs and test driver are at `/home/yeager/.cache/ht-lisen-east-integration-20261226/RESULT.md`.

Normal on-foot input walks from the promenade across the ramp to five supported lower-deck targets with the actual Axel and Alma meshes. Closed fore gates block boarding; open gates clear it. The existing seat button in the copied game displays “Board Lisen” / “Step ashore” and its pressed signal performs the transition. A second process restored `lisen_walk_v1` through the game's `road_checkpoint` save path. A fore gate held open while an avatar occupied the transfer zone, then closed when clear. The aft gate independently blocks and clears, but this berth has no aft landing. One driven motorboat approach stopped short of the platform; comprehensive roaming-boat behavior remains untested. Pinned Godot NG headless and AMD OpenGL Compatibility runs used fresh absolute XDG paths and logged no script errors.

![Open gate at eastern quay](../verification/lisen-east-gate-open-20261226.png)

![Closed gate at eastern quay](../verification/lisen-east-gate-closed-20261226.png)

![Night platform inspection](../verification/lisen-east-night-20261226.png)

The fixed-view visible Lisen costs 28 additional draw calls and 22,424 submitted primitives relative to the copied city with it hidden. One-shot load and collision-build observations were 2.337 and 12.479 ms, with no matched startup baseline. The 30-second quiet-host CCD preflight rejected at second 2 (0.29 unrelated cores above the 0.25-core limit), so exploratory frame times are invalid for FPS claims. At this stage the upper deck was inaccessible: the delivered model had illustrative treads but no continuous walkable companionway/floor. A second dock, full schedule and traffic integration, platform safety review, quiet matched FPS/startup checks and native-platform verification still blocked active integration. No second ferry or release was published.

### Walkable upper-deck pilot, 26 December 2026

A later private Lisen variant adds a port stair with fourteen Bob 1.3.1 nonslip treads, a cut roof stairwell, continuous upper floor, posts and guards. Blender 5.3.1 assembled these with the four separate existing Bob gate leaves. The full-size hull and reference dimensions remain unchanged. The source and complete local result are in `/home/yeager/.cache/ht-lisen-upper-20261226/RESULT.md`; no active vessel file was edited.

In the copied game, actual Axel and Alma models both used normal `ui_up` walking input with heading changes to ascend from the lower saloon, cross the upper promenade, checkpoint and restore there, and descend. Every step had floor support and a clear full-height capsule. The upper side and stairwell guards blocked capsule crossing. Fresh private-XDG pinned Godot NG headless and AMD OpenGL Compatibility runs logged `PILOT_PASS` without script errors. [Upper day view](../verification/lisen-upper-day-20261226.png) and [night view](../verification/lisen-upper-night-20261226.png) show the stair opening, upper walkway, posts and Alma; the lighting and geometry remain pilot quality.

The private collision contains 13,912 triangles, versus 11,916 in the lower-deck pilot. One graphical observation loaded/instanced the GLB in 2.243 ms and built collision in 15.623 ms, without a matched startup baseline. A fixed-view hidden/visible count showed +28 draws and +26,416 primitives. No guarded FPS result exists. Ordinary boot without the private driver, the second landing, wheelhouse access, every seat, crowd-safe gate sweep, long-run boat traffic, weather on the stairs, save migration and native-platform checks remain open. The active game still has one ferry actor.

### Normal-startup scene ownership gate, 27 December 2026

In a subsequent private copy, a scene-owned Lisen site is built during normal `main.tscn` startup before checkpoint restoration. The test driver no longer injects the vessel. Pinned Godot NG reached the main menu without script errors; normal on-foot input reached the east platform and Lisen, and the existing seat-button signal boarded and exited. A separate private-XDG process saved an upper-deck local position `(-2.31, 3.305, -0.9)` and a fresh process resumed at the identical pose. Lotten remained at its original berth `(68, -0.97, -72)`. The exact scratch source and `nodriver-*` logs are in `/home/yeager/.cache/ht-lisen-east-integration-20261226/RESULT.md`.

This removes the pilot-driver ownership limitation only in scratch. Localization, timed passenger-safe gates, an aft landing, roaming traffic and actual user-steered boat routes, guarded startup/FPS comparison and native-platform checks still block active integration. No active game source or release was changed.

### Localized prompt and timed fore gate, 27 December 2026

The private city copy now reuses the existing localized `Board %s · F` and `Step ashore · F` entries. A pinned no-driver check switched among Swedish, Norwegian Bokmål, Finnish, German, French and Spanish and confirmed translated Lisen prompts. The proper vessel name stays unchanged. No production catalog was edited.

The scratch fore leaves take 1.2 seconds to open. Boarding waits until fully open; a closing request holds when an avatar occupies the conservative sweep zone, and partial closure reverses if the avatar enters. Pinned no-driver headless tests passed approach, seat-button board/exit, all six prompts, occupied hold, reversal, complete closure, partial-open denial and separate-process upper-deck save/restore without script errors. AMD OpenGL Compatibility images from a fixed camera show [closed](../verification/lisen-timed-gate-closed-20261227.png), [half-open](../verification/lisen-timed-gate-half-20261227.png) and [open](../verification/lisen-timed-gate-open-20261227.png) leaves clearing the ramp. Logs and original images are in `/home/yeager/.cache/ht-lisen-east-integration-20261226/RESULT.md`. Broader crowd safety, the aft landing, boat traffic, art quality, guarded FPS/startup and native checks remain open; the active game is unchanged.

### Rebased current-main pilot and water clearance, 27 December 2026

The Lisen-only pilot was ported into a fresh isolated `git archive` of authoritative game commit `021ec720`; the worklist blob matched that commit, and the patched `main.gd` diff contained only Lisen changes. Pinned Godot NG imported it and reached the menu through normal `main.tscn` startup. The no-driver test again passed on-foot boarding, seat-button board/exit, all six translated prompts, the timed fore-gate hold/reversal/partial-open checks and separate-process upper-deck save/restore. AMD OpenGL Compatibility day/night views show Axel on the continuous [upper deck by day](../verification/lisen-current-upper-day-20261227.png) and [night](../verification/lisen-current-upper-night-20261227.png), plus closed/half/open gate sweeps. This establishes those behaviors in the isolated current-main copy, not in the active game.

An actual-city water test used the real motorboat and selected police boat. Both completed a straight X=75, Z=43→11.896 route with zero computed hull overlap, but a police-boat sample at X=76 overlapped stationary Lisen by up to 4.752 m². Its nominal X=75 lateral hull clearance is only about 0.64 m; the [fixed-camera police-boat view](../verification/lisen-current-police-clearance-20261227.png) confirms a visibly tight passage. That corridor is unsuitable for easy child steering without a wider route or avoidance. The berth still lacks an aft landing and second destination; crowd-safe gate cases, refined model/landing art, quiet-host startup/FPS and native platform checks remain open. No active ferry or release was added. Full pinned logs and original captures: `/home/yeager/.cache/ht-lisen-current-021ec-20261227/RESULT.md`.

### Shifted-berth navigation survey, 27 December 2026

An isolated exact-main `1bebde50` archive shifted stationary Lisen 1.8 m toward the eastern quay, to X=82.3, and narrowed its platform to X=81–88. The measured imported hull reaches X=85.74, leaving 1.01 m to the quay water face. The ramp overlaps the platform by 0.7 m; normal Axel walking, boarding, the timed gate and fresh-process upper-deck restore still pass. Two batched red/green buoy rows at X=69.5/77.5 mark an 8 m west-side boat passage. Pinned day/night site and gate views were inspected.

Scripted keyboard steering through the actual `_drive_launch` path took both the motorboat and police boat from their existing berths beyond Lisen to Z≈13 with zero hull overlap; the minimum projected hull-to-marker clearance was 2.049/0.985 m respectively. A straight X=75 route also cleared both, including the police boat at X=76 where the earlier berth overlapped. Yet an unsteered motorboat from its usual berth still stops safely at Z=37.1903 against the ferry and needs reverse or an earlier turn. This fails the requested easy child-driving behavior, so the shifted layout and markers remain scratch-only pending a gentle avoidance/recovery path, wider steering cases and patrol checks. A second landing, crowds, art, quiet-host FPS/startup and native checks also remain open. Exact source, route logs and captures: `/home/yeager/.cache/ht-lisen-current-1beb-20261227/RESULT.md`. The active game is unchanged.

### Site-local boat steering-aid pilot, 27 December 2026

A fresh isolated `3f1fa838` game archive combined the shifted berth with a local steering suggestion during forward throttle and neutral player steering inside Lisen's approach. The suggestion is capped at half normal steering and yields immediately to manual steering or reverse. Three soft buoy pairs at X=67/77.5 mark the west passage. Normal startup, on-foot boarding, localized timed gate behavior and separate-process upper-deck save/restore passed under pinned Godot NG; Lotten and the actual boat berths were unchanged.

Both the motorboat and police boat reached Z≈13 from their usual berths with **no player steering** at calm and fast settings. All four `_drive_launch` routes had zero computed obstacle overlap; the minimum projected hull-to-marker clearance was 1.432 m. A 25-step wrong-way right input overrode the aid and recovered after release in both speed settings. AMD OpenGL Compatibility day/night route views were inspected without graphical errors. This is a bounded route pilot, not hands-on steering-feel acceptance. Automatic heading changes without a key press may surprise a player; varied manual/contact cases, patrols, a second landing, crowd safety, quiet-host FPS/startup and native-platform checks remain open. The active game is unchanged. Private code, tests, logs and images: `/home/yeager/.cache/ht-lisen-current-3f1-20261227/RESULT.md`.

### Steering-aid falsification and patrol conflict, 27 December 2026

A fresh private archive of authoritative `e0612f9a` replayed the site-local aid through the actual `_drive_launch` control path with manual turn, reverse and patrol inputs. The previous neutral-input success did not generalize. Late right steering intruded the west passage markers by 0.85 m on the motorboat and 0.17 m on the police boat; the motorboat had a tiny computed obstacle contact. A late left motorboat turn ended at the canal boundary (X=58, Z=32.92), and 260 reverse ticks recovered only 1.17 m in Z.

Most decisively, patrol stage 2 requires the police boat to check the buoy at (66,56) within 3.2 m. Straight forward input starting at X=67.1–70, Z=80 made the aid steer to X≈72.43 at Z≈55, leaving it 6.51–6.56 m from the buoy and unable to advance the patrol. A control start at X=66.9, just outside the aid's X=67 boundary, reached 1.42 m. Day/night images from the game's actual chase and cab cameras show the corridor, but the cab bow and rail hide much of the near-water clearance. This steering aid is **rejected for active integration**. A replacement needs patrol-stage-aware goals and forgiving wall/ferry recovery, then varied manual and graphical checks. The Lisen boarding and gate results are separate; no active gameplay source was changed. Exact scratch test scripts, logs, images and limits: `/home/yeager/.cache/ht-lisen-current-e061-20261227/RESULT.md`.
