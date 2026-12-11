# Release 0.3.1 reconciliation gate, 2026-12-11

The candidate is not approved for publication. [Run 48853096358](https://github.com/yeager/harbortownrollabout/actions/runs/48853096358), commit `f5ee90671f89c1250b6f2176ca536da161f6c247`, failed its gameplay gate and reached the 45-minute limit. 81 scenario entries completed: 71 exited zero and 10 failed/timed out. The remaining scenarios and all package jobs are unverified. No 0.3.1 packages were published.

## Root cause and recovery

The original workspace was based on `1bb4c411a`, 197 commits behind published main `09bd4afd0`. Although the release checkout started at published main, copying local runtime files wholesale overwrote several more recent published features. Preserving remote-only test files exposed the regressions; those tests must not be deleted to obtain a green build. Reconcile local changes against their historical base and the published code, including models and save compatibility, before publishing. The current release branch is a rollback point for this integration, not an approved release.

Three-way candidate buffers (not applied and not importable code) are stored outside the project in `~/.cache/harbortown-tests/release-0.3.1-reconcile`. `results.json` lists affected files. Main has 117 conflict regions, tram 35, work-vehicle yard 19 and street signals 7. A clean textual merge alone will not prove behavior or visual fidelity.

## Failed gates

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
