# Direct workplace selection · 22 December 2026

## Scope

Isolated candidate based on `58a438b5` (the `038beba7` runtime plus the stationary-position equality guard), pinned Godot NG build 2 `26443087b`. The canonical source, original dirty checkout, circulation prototypes and rink implementation were not edited.

The menu now selects the combine, mobile crane and warehouse forklift at their actual workplaces. It keeps the inactive road vehicle in its own parking bay. The excavator's existing menu entry now returns a fresh start to its authored equipment-yard pose instead of retaining a previous road position; its existing checkpoint still resumes the validated saved excavator pose. Road IDs 0–65 and existing extra entries 66–68 retain their meanings.

## Inventory audit

| Machine | Current player controller | Menu treatment |
|---|---|---|
| Crawler excavator | Existing tracked drive and arm controls | Existing entry 66; fresh selection uses authored equipment-yard pose |
| Kornvik combine | Bounded farm drive/harvest/unload | New workplace entry, string ID `combine` |
| Mobile crane | Fixed carrier, swing and hoist at construction console | New workplace entry, string ID `mobile_crane` |
| Warehouse forklift | Manual warehouse loading/unloading job | New workplace entry, string ID `warehouse_forklift` |
| Construction Bobcat/skid steer | Static imported display with building bounds | No fictitious driving entry |
| Construction duplicate wheel loader and Merloo handler | Static imported displays with building bounds | No fictitious driving entry; telehandler work is separate |
| Paving rollers and milling roller | Automatic task/NPC movement | No fictitious player controls |
| Winter tool carrier | Immutable display; explicitly no driving/implement controller | No fictitious driving entry |
| Road fleet wheel loader, tractor, mower and other road-going work vehicles | Existing road-vehicle controllers and stable IDs | Preserved; existing bulldozer/paver/work-yard authored starts remain intact |

The rink/resurfacer is being developed separately and has an explicit extension contract below. This candidate does not make the static displays newly controllable.

## Dispatch and lifecycle

`game.selected_activity` is an empty string for ordinary road/legacy selection, or a stable site key. `scripts/workplace_activities.gd` centralizes the new menu descriptors, start adapters, active ownership, checkpoint marker validation and operator cleanup. New cards follow all 66 road entries and the three legacy extras. The current three cards occupy indices 69–71, but no save stores these menu indices.

Call `game.workplace_activities.select(game, key)` from a menu card, then the ordinary `_start_game()` performs its reset and calls `workplace_activities.start(game, key)`. Starts place the player at the actual ladder/console and enter the existing controller. A warehouse delivery retains its reservation: if the truck is away, the player waits at the actual job console rather than teleporting it back.

The normal `_process` movement dispatch now reaches hidden-walker combine control. Previously `combine.board()` hid the walker, so `elif walker.visible` bypassed the only call to its `_walk` control adapter. The normal-loop test moves the combine; reverting only that conditional reproduces the failure. Crane and forklift controls use the same guarded adapter. Phone, map and pause gates retain control blocking.

Paused site operators cannot silently change the inactive road vehicle through the gallery. The invalid paused road gallery is hidden. Site starts clear mouse pedals and require centered sticks. The combine no longer advertises unsupported road mouse-pedal input. Menu and resume captions identify the workplace instead of the hidden road vehicle.

The new optional `workplace_activity_v1` checkpoint marker uses a version and stable string ID. Combine and forklift geometry/progress retain their established checkpoint implementations. Active crane state additionally preserves bounded swing, hook height, attached state and cab view, with type/finite/range checks before mutation. Legacy checkpoints without the marker retain their old restoration paths. Actual profile changes release the previous site operator.

## Rink and future site extension

Append a descriptor to `WorkplaceActivities.ENTRIES` with `id`, localized source `name`, its own `thumbnail` resource and a `start` adapter method on the helper. Add the controller's actual active predicate to `active(game)`. The start adapter receives `game` and returns whether the operator entered; it must use the existing machine controller at its real workplace. Retain the controller's own validated progress checkpoint, then let `restore` identify its already-restored active owner. Add any extra operator-state validation there if required, as the crane does.

Do not append these actors to the road arrays or repurpose the old three extras. Do not select an arbitrary atlas cell for new cards. The final icon test requires every registered new card to load its declared independent texture resource.

## Own-source menu images

All three `vehicles/menu_sites/*.png` files are actual game renders of the selected playable actors at their workplaces: Kornvik field, construction site and warehouse loading bay. They are not reference photos or generated substitutes. No outside image source was used. Source actors:

- Combine: `environment/harvest_landmark.gd`, `vehicles/trionn_530.glb`.
- Crane: `environment/mobile_crane.gd` and its normal procedural geometry.
- Forklift: `environment/warehouse.gd` and its normal procedural geometry.

`tools/capture_workplace_gallery.gd` captures a 1024×512 X11/OpenGL viewport and downsamples to 512×256. Visible mesh/multimesh bounds determine a safe framing margin. The field header, crane boom/stabilizers and forklift are visible in the reviewed final images. Initial overly wide views and a clipped combine-header attempt were rejected and retained privately; the final field/crane captures were reframed. The forklift's original clear interior capture was retained.

Hardware capture used Mesa 26.2.4 on the AMD Ryzen 9 9950X3D graphics device, with CPU affinity 8–11 and fresh XDG paths. It was an approved bounded graphical check, not an FPS benchmark. All final capture logs are free of warnings/errors. The accepted icon resources were then imported and checked through the actual menu construction. These captures do not establish Windows performance or complete controller/tablet hardware review.

## Verification

Accepted logs are under `/home/yeager/.cache/ht-site-activities-evidence-20261222/`:

- `behavior-results.json`: normal process/lifecycle test, fresh-process save/resume for both avatars and all three new activities, then existing harvest, crane, warehouse-resume and excavator-resume scenarios. All 17 invocations passed.
- `latest-results.json`: normal-loop lifecycle with malformed marker checks, map/phone/pause blocking, busy delivery reservation, own-site positions and fresh excavator placement; legacy excavator resume and full gravel job. All three passed.
- `final-results.json`: final-source normal-loop/independent-icon checks, clean negative control, then fresh-process resume for both avatars and all three new activities. Resume captions identify the actual workplace, saved poses match and normal-loop controls remain usable.
- `l10n-final.log`: six catalogs, 1,104 translated messages each. The two machine names and `Start work` use existing catalog infrastructure; `Mobile crane` was already translated.
- `final-import.log`, `capture.log` and `capture3.log`: accepted import, forklift capture and final combine/crane captures. All three PNGs were visually inspected.

An earlier negative-control fixture replaced the script on an already-instantiated scene and leaked its abandoned initial objects; it is excluded. The clean control starts with a new Node3D before assigning the generated baseline script. One earlier crane resume fixture pressed further into its existing swing end stop; it was corrected to move away from the limit. These were test-fixture defects, not accepted evidence.

No new runtime machine, physics controller or world mesh is added. No broad FPS, native Windows/macOS gameplay or universal input-device claim is made. Full-fleet circulation remains frozen and open.

## Root composition checks

The 23 frozen files were composed onto canonical `7d7c2694`, retaining the separately verified puddle audio and player-position guard. Root confirmed every composed file against `source.sha256` and visually inspected all three thumbnails. Fresh-profile editor import and the complete `workplace_selection` scenario pass on this checkout.

The existing full-fleet gallery regression initially rejected the new cards because it assumed every picture belonged to the old atlas and every name appeared in the static road-category arrays. Its checks now retain exact unique atlas coverage for the original 69 entries and separately require each workplace card to have its registered name, independent nonempty texture, unique resource path, sufficient resolution and correct Work vehicles/favorite filtering. No road or legacy activity assertion was removed. The complete updated scenario passes: all tabs/favorites, all 66 road vehicles starting, moving, steering, braking and reversing, and all three legacy driving activities. The positive workplace scenario is also registered in package CI.

All six localization catalogs pass with 1,104 translated messages. Root logs are retained under `/home/yeager/.cache/harbortown-tests/`: `scenario-k64b20oz` (import), `scenario-7o3jq9k5` (workplace selection) and `scenario-uwmdvclw` (complete gallery drive). The earlier gallery failure is retained at `scenario-rpuxwlk5`; it was not counted as a pass.

Root additionally repeated Alma's crane save and resume in two separate real pinned-engine processes using one fresh absolute profile. The selection, active operator, saved pose, actual workplace caption and resumed controls pass; logs are in `/home/yeager/.cache/ht-workplace-root-review-20261222/crane-alma/`.
