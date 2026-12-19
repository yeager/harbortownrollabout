# Historical 0.3.1 regression list on current committed main

Evidence applies to an isolated `git archive` of current game main `5dcaaf3a`, imported with pinned Godot NG `a1e61e917`. Every scenario used a fresh XDG user-data directory via `tools/run_godot_scenario.py`; no dirty working-tree source was copied into the archive. This is a **current-main** check, not a rerun or approval of the old overwritten 0.3.1 release candidate.

| Historical failure | Current-main check | Result |
| --- | --- | --- |
| Container loading/delivery | `tests/container_jobs.gd` | Headless exit 0; pickup, loading, delivery, unloading and replay passed. |
| Container checkpoint | `tests/container_resume.gd` | Headless exit 0; interrupted loading/unloading and finished delivery restored. |
| Recovery route | `tests/recovery_route.gd` | Headless exit 0; two traffic-active deliveries, payments and save restoration passed. |
| Lamp/crane checkpoint | `tests/bucket_truck_resume.gd` | Headless exit 0; lamp and kite jobs resumed and cleared. |
| Warehouse checkpoint | `tests/warehouse_resume.gd` | Headless exit 0; two carried pallets restored, one receipt each. |
| Full-length tram | `tools/tram_platform_audit.gd` | Headless exit 0; current live 72-seat trains, 36 platform cases, 24 leaves, both sides and 12 steps. |
| Full-length tram startup | `tests/tram_full_length_start.gd` | Headless exit 0; both trains, doors at four stops, day/night lights and seven-language passenger displays. |
| Spanish shortcut layout | `tests/tractor_grit.gd` | Headless and graphical X11/OpenGL exit 0; 800×600 large-text setting fits in all seven languages, including Spanish. Tractor mission, 7/keypad 7 and save behavior passed. |

The Spanish settings dialog was captured during the graphical test with the panel scrolled to the shortcut control: [Spanish settings screenshot](../verification/spanish-spreader-800x600-20261220.png). Visual review shows the full Spanish label wrapped to two readable lines inside its button with no clipping. The screenshot is a cropped window texture from the 800×600 game window, not a full-window capture. The cache-only screenshot hook changed no active test or game file. Logs are adjacent to this report.

The remaining three historical cases were checked afterward in the same clean archive; see the results below. The old release candidate itself was not rebuilt or approved.

## Remaining three historical scenarios, same clean main

The remaining cases were run through the same strict runner with separate fresh profiles:

| Historical failure | Current-main check | Result |
| --- | --- | --- |
| Damaged road furniture checkpoint | `tests/road_damage_resume.gd` | Headless exit 0; fallen road sign and lamp restored, signal repaired, and a new trip reset both props. |
| Refuse-truck side livery / full route | `tests/refuse_route.gd` | Headless exit 0; interrupted villa-bin lift restored, full recycling route, unloading and payment passed. |
| Profile resume / legacy bench / patrol | `tests/profile_resume.gd` | Headless exit 0; two profiles restored vehicles and bench pose, legacy bench, bulldozer tracks, Gullwing cockpit, estate/bay placement and parked police motorcycle patrol without duplicate payment. |

**Updated conclusion:** all ten named failures in the original historical table now have passing current-main scenarios (the full-length tram also had a second startup test; the Spanish case passed graphically with visual review). This supports replacing worklist point 2313 with a completed **current-main verification** item, provided its wording explicitly says the obsolete overwritten 0.3.1 release candidate was not rebuilt or approved. It does not show that the old candidate passes, that an export package was tested, or that a release is authorized. The original release-oriented wording should not be marked complete unchanged. No source patch was needed or made.
