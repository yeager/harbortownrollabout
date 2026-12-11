# Release 0.3.1 reconciliation gate, 2026-12-11

The candidate is not approved for publication. [Run 48853096358](https://github.com/yeager/harbortownrollabout/actions/runs/48853096358), commit `f5ee90671f89c1250b6f2176ca536da161f6c247`, failed its gameplay gate and reached the 45-minute limit. 81 scenario entries completed: 71 exited zero and 10 failed/timed out. The remaining scenarios and all package jobs are unverified. No 0.3.1 packages were published.

## Root cause and recovery

The original workspace was based on `1bb4c411a`, 197 commits behind published main `09bd4afd0`. Although the release checkout started at published main, copying local runtime files wholesale overwrote several more recent published features. Preserving remote-only test files exposed the regressions; those tests must not be deleted to obtain a green build. Reconcile local changes against their historical base and the published code, including models and save compatibility, before publishing. The current release branch is a rollback point for this integration, not an approved release.

Three-way candidate buffers (not applied and not importable code) are stored outside the project in `~/.cache/harbortown-tests/release-0.3.1-reconcile`. `results.json` lists affected files. Main has 117 conflict regions, tram 35, work-vehicle yard 19 and street signals 7. A clean textual merge alone will not prove behavior or visual fidelity.

## Original failed gates (later fixes below)

| Scenario | Evidence / required investigation |
| --- | --- |
| `tram_platform_audit` | Full-length GLB no longer matches required cars, doors, bogies or axles. Reconcile the published full-length tram integration and updated local geometry. |
| `recovery_route` | Recovery vehicle stalls near (-120.55, 13.82) while aiming for (-117.05, 2.35). Investigate street layout and obstacles, keeping the complete delivery route. |
| `tractor_grit` | Spanish spreader shortcut label measures 733 px in a 626 px content area. Fix layout, keeping complete translated text. |
| `profile_resume` | Old test expects the siren-on selection to survive resume. User explicitly requires emergency lights/sirens off by default, including resume. Correct that expectation while retaining engine mix and independent profile save checks. |
| `refuse_route` | Side-livery lookup fails on the garbage truck. Check actual localization/model nodes and preserve readable markings. |
| `container_jobs` | Missing `CONTAINER_ROLLER_RADIUS`, `CONTAINER_RUNNER_BOTTOM`, `CONTAINER_RAM_BARREL` and related geometry. Restore the complete published hooklift behavior while preserving current vehicle choices. |
| `road_damage_resume` | Missing street-signal `_mast_checkpoint_key` and persisted damaged furniture integration. Preserve local collision-slot/cache behavior when restoring published save support. |
| `container_resume` | Missing `CONTAINER_TRUCK` integration. Reconcile vehicle indices and checkpoint compatibility; avoid a cosmetic alias that leaves loading jobs broken. |
| `warehouse_resume` | Assertion at line 17: forklift operator/first-person face visibility. Reconcile save/crew behavior with current avatars. |
| `bucket_truck_resume` | Missing `lamp_at_upright_position`; lamp service/checkpoint functionality also needs the published street-furniture helpers. |

The full CI log remains local at `~/.cache/harbortown-tests/release-0.3.1-current-job.log`. Future runs should stop hanging Godot processes after a logged assertion, rather than spending 14 minutes per failed test; preserve test failures and diagnostic traces.

## Additional compatibility gate: vehicle identifiers

Published 0.3.0 uses indices 55=bucket truck, 56=doctor SUV, 57=container truck. The copied local array uses 55=heavy recovery, 56=Porsje 917, 57=Maybar, 58=bucket truck, 59=hooklift, 60=police motorcycle, 61=doctor. A saved integer alone would select the wrong vehicle. Preserve stable published identifiers or add a tested, explicit migration for published saves and progress/preferences. Local saves carry additional marker fields, but do not assume one marker is a complete migration design without inspecting every save entry point. This gate is currently unverified and must not be bypassed by aliasing constants.

## First reconciliation fixes verified locally

- Warehouse code now retains the local fitted loading-truck crews and restores the published forklift job checkpoint/hidden walking-figure support. Main saves the pallet job, restores it after the walking pose, and saves after leaving the forklift to clear the old job checkpoint. `tests/warehouse_resume.gd` passed in fresh user data: both directions restored a carried pallet, completed with exactly one receipt/reward, and restored the walking figure on exit. An earlier intermediate attempt exposed the missing save-on-exit call and was terminated after its assertion; the final repeat passed.
- `tests/profile_resume.gd` now checks that sirens remain off after resume, following the explicit current requirement. It still checks engine mix volume, separate profiles, bench saves, bulldozer tracks, cockpit views and the parked police motorcycle patrol. The complete isolated repeat passed without SCRIPT ERROR. An initial 3-minute observation was too short and was preserved as a timeout, not a pass; the final run used a 7-minute upper bound and finished normally.
- These are partial fixes. Full tram/container/street-furniture integration, vehicle-ID migration and the other failed gates still prevent publication. Recreate three-way buffers before using them on these edited files; stored buffers predate these changes.

## Street furniture and basket-job saves reconciled

Published damaged-furniture save/restore and basket-job checkpoints are integrated with the local spatial strike lookup, oriented collision sweep, fixed collision slots and shared street-lamp fault/diffuser handling. Fallen props restore immediately from their placement key/direction; a new trip restores poles and collision slots. Lamp servicing locates a fallen lamp from its upright position and repairs the mast before the basket approaches. The target now matches the current diffuser at z=39.52, rather than the old z=38.57 location.

Main saves/restores `road_damage` and `bucket_job`, rejects invalid saved basket-job numbers and displays the specific arrival marker. Completed work is saved before lowering the basket, preventing repeated rewards. Current arm targeting still follows the actual diffuser and current fault materials remain in use.

Fresh-data Godot 4.8 RC 2 results:

- `tests/road_damage_resume.gd`: passed headless and graphical Compatibility. Signs and lamps remained fallen on resume; a new trip restored them.
- `tests/bumper_contact.gd`: passed, including three restoration cycles with exact original collision slots, assisted stops and traffic behavior during a signal fall.
- `tests/bucket_truck_resume.gd`: passed lamp/kite interrupted-lift restoration, invalid/legacy checkpoint validation, repaired bulb at night and completed checkpoint cleanup.
- `tests/bucket_truck_jobs.gd`: passed all three jobs, work-zone clearance, traffic restart, basket leveling and 23 steering positions on each side.

Initial basket-resume attempts exposed the stale target and missing arrival-marker branch. Those attempts failed and were not treated as passes. Final complete repeats passed without script errors. The graphical road test now optionally writes images using `--images=/absolute/path`; both night views were inspected.

[Resumed fallen lamp](../verification/road-damage-resumed-night-20261211.jpg) · [New trip, upright lamp](../verification/road-damage-new-trip-night-20261211.jpg).

The complete release is still unapproved: container integration, full-length tram compatibility, vehicle-ID migration and other failed gates remain.


## Prompt scenario failure handling verified (2026-12-11)

The Linux gameplay job now runs each unchanged scenario through
`tools/run_godot_scenario.py`. The 840-second cap, three scenario shards, test list,
nonzero-exit handling and final error-log check remain. The launcher streams merged
stdout/stderr, detects the existing `SCRIPT ERROR:`/`ERROR:` failure signatures
(including colored/split output), retains the following diagnostic trace, then
terminates only the process group it created. It also stops descendants that ignore
TERM. A closed stdout cannot evade either a logged-error stop or the timeout.
Every invocation uses a fresh save directory, retained for investigation.

Verification: nine Python behavioral tests passed, including a real owned child
process that ignored TERM. A Godot 4.8 RC 2 fixture intentionally asserted and hung;
the launcher returned 1 after **0.635 s**, preserving the assertion and stack trace.
The real `sandcat_model` scenario returned 0 through the same launcher. Python
parsing and the extracted gameplay shell block's `bash -n` check passed. The Python
checks are now a separate workflow step before gameplay scenarios. Native Windows
package smoke tests retain their separate existing runner.

This change does not turn a failed scenario green or approve the release.
Fresh executions still fail `container_jobs` on missing roller/runner/hydraulic
constants, and `container_resume` on missing `CONTAINER_TRUCK`. The second now
terminates promptly after its runtime error rather than hanging until 14 minutes.
Raw local logs: `~/.cache/harbortown-tests/scenario-runner-godot-assertion.log`,
`reconcile-container_jobs-runner.log` and `reconcile-container_resume-runner.log`.

The next container reconciliation must preserve both sets of behavior: the local
`environment/hooklift_jobs.gd` and latest GLB vehicle use a different yard, loading
motion and checkpoint stage from published `environment/container_jobs.gd`.
Published 0.3.0's yard has **16 container helper functions** and **11 constants**
that are absent from this candidate, including the complete procedural truck,
container shell, rollers, hydraulic linkage and transport locks. Adding constant
aliases alone would leave the required physical loading/locking and saved job
behavior missing. Published vehicle identifiers 55/56/57 also overlap different
local vehicles, so the complete model/job restoration must include save-identity
migration before publication. No conflicting three-way buffers were copied into
runtime during this investigation.


### Container component restoration (first verification)

Restored the published roll-off container, hydraulic cylinder construction/pose,
transport-lock pose and eleven geometric/yard constants in `work_vehicle_yard.gd`.
The newer GLB hooklift vehicle and its jobs are untouched. Restored the missing
phone receipt constant using the existing localized “Container delivered.” entry;
there is one receipt dictionary key, with no duplicate string keys.

`tests/container_mechanism.gd` passes in Godot 4.8 RC 2 with fresh isolated user
data. Both hydraulic rod endpoints remain attached to their clevis pins within
0.1 mm through 76 frame angles (−5° to 70°); rod extension stays positive. The
check also covers open/half/closed locks, runner underside height, both lock
keepers and landing rollers. The retained container job script now compiles.
All seven localization catalogs pass (1,043 messages each).

Independent mechanical reference: [Hyva hookloader user manual, lifting and
locking sequence](https://www.truck-components.se/uploads/files/2199/Hyva_Lift_User_Manual_for_Hookloaders.pdf).
The manual describes runner contact with rear rollers and separate hydraulic
container locks; it does not establish exact dimensions of this game vehicle.

Still pending: complete carrier/cab restoration, yard clearance, playable job
wiring and published-save vehicle identity migration. The existing full
`container_jobs`, `container_resume` and route scenarios are not passing yet.
No release or visual-quality completion is claimed by this isolated check.


### Playable container restoration and save identity

The published procedural carrier is selectable again as **Volva Flakväx 6×2** at appended road ID 63. Its specialized cab/wheel code is isolated in `environment/container_truck_model.gd`; the newer GLB hooklift at ID 59 remains playable. Its yard moved 85 m west because its container blocked the restored apron. Multiple driveway cutouts now coexist on the same pavement segment.

Fresh-profile Godot 4.8 RC 2 checks passed: `container_mechanism`, `checkpoint_vehicle_ids`, `published_vehicle_resume`, `container_jobs`, `container_route`, `container_resume`, `hooklift_drive` and `hooklift_delivery`. The latter intentionally simulates a failed settings write; its expected warning is followed by successful recovery and two exactly-once payouts. The route scenario drives by the game arrows from the real parking bay to both work bays. The two seating checks measured 108/147 mm headroom and correct hand/foot contact. Five restored mission strings use their original translations; all six catalogs pass with 1,048 messages each.

Checkpoint normalization distinguishes published IDs 55/56/57 (bucket/doctor/container) from the untagged expanded development fleet. New saves include layout and stable vehicle/progress keys. The integration check loads reconstructed published-layout ConfigFile entries through the normal progress loader and resumes each of the three vehicles. Unknown layouts/keys are rejected instead of silently choosing a different car.

`container_review` completed graphically under Compatibility in Xvfb/llvmpipe. Four images were inspected and retained in `docs/verification/container-restored-*-20261211.png`. Only Xvfb input-method/V-Sync environment warnings occurred. This is not a GPU performance benchmark. The current model rating was corrected from an unsupported 100/100 to a provisional 60/100; visual refinement and performance remain open. No main push, tag or release has been made.

The full `profile_resume`, `work_vehicle_yard_access` and `vacuum_drain` regressions also passed after identity and driveway changes. Failed exploratory runs are retained in the local cache; the passing route log includes both driven leg endpoints.

Final driver-occupancy regression passed for 128 player road selections plus autonomous and special vehicles. Fourteen workflow Bash blocks pass syntax checking. The nine scenario-launcher Python tests still pass.


### Refuse route and spreader settings text

`refuse_route` failed at an obsolete hardcoded Swedish `SJÖSTADEN` expectation.
The current model already uses the `Harbor Town` localization key with uppercase
rendering and fitted lettering. The test now checks the explicit town name in
all seven languages and measures uppercase glyphs when the label renders in
uppercase. Logo identity, outward placement, spacing, slogan translation and
movement with the compactor remain checked. The complete route passes,
including villa-bin retries after interrupted lifting, collection, unloading,
checkpoint restoration and payment. No vehicle artwork or geometry changed.

The NumberVehicleSwitches CheckButton now uses word wrapping, keeping the full
existing translated setting and its 1/2/7 bindings. `tractor_grit` passes at
800 × 600 with large text in all seven languages, including the Spanish case
that previously required 733 px in a 626 px content area. Winter spreading,
vehicle/traffic friction, reverse behavior, saved on/off state and both keyboard
shortcuts remain covered by the same scenario. API reference:
[Godot Button.autowrap_mode](https://docs.godotengine.org/en/latest/classes/class_button.html#class-button-property-autowrap-mode).

The Spanish setting was also inspected in the running Compatibility renderer
with an 800 × 600 game window and large text. The complete phrase wraps onto
two lines beside the toggle (logical control bounds 625 × 68); the retained
capture shows the scrolled control, not the top of the list. Only the expected
Xvfb input-method/V-Sync environment warnings occurred. This is a layout check,
not a frame-rate benchmark.

![Spanish large-text setting](../verification/settings-shortcut-es-20261211.png)

Next revalidate `recovery_route` and `tram_platform_audit` against the current
candidate. The original full CI run remains failed; no desktop packages or main
publication are approved by these two local fixes.
