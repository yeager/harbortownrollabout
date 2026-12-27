# Parked-fleet turnover and two-car lease audit (AMD Linux, 27 December 2026)

## Provenance and actual behavior

The isolated source is a `git archive` of authoritative game main `8a87ee1a`, tested with the pinned Godot NG build `26443087b` and private XDG profile. Game code in `scripts/main.gd` is unchanged through main `843180f2`. This review is about a private scratch pilot; no active gameplay implementation was added.

Normal game `_process(0.05)` updates over 7,200 ticks kept all 77 parked drivable vehicles at their original transforms (0.0 m displacement every simulated minute), while all 16 ambient traffic rigs moved. A 1280×720 pinned graphical start/three-minute pair showed the western parking row unchanged. Autonomous rotation of the selectable fleet remains missing.

## Isolated traffic-slot lease pilot

An ordinary estate (fleet ID 7) leased one of the existing 16 traffic actors and moved from `(-298, -0.1, -65)` to a typed vacant bay at `(-304, -0.1, -65)`. A second ordinary car (fleet ID 75) concurrently leased a different existing actor from `(-280, -0.015, -65)` to `(-268, -0.015, -65)`. Both routes reached their stop points (29.8 and 35.79 m travelled); the sampled actor separation remained at least 18.0 m. The two destination commits were accepted and a fresh checkpoint resume restored both identities in their new bays with 16 traffic slots.

Two distinct duplicate-identity faults were found during gallery selection. First, selecting ID 7 while it was leased created a player-controlled ID 7 alongside the moving lease. Cancelling its lease before selection removed that duplicate, restored the old traffic slot dictionary and released the bay. Second, starting that selected vehicle made the *other* leased car's parked display visible again while its traffic actor still moved. A scratch-only reconciliation immediately after `_start_game()` hid the other parked display; the pinned selection run then showed ID 7 as player, ID 75 still leased, both parked copies hidden and 16 traffic slots. Production game code has neither transaction hook.

A forced building bound at ID 75's destination rejected only that arrival; ID 7 committed, ID 75 returned to its original bay, and fresh save/reload preserved both identities and 16 slots. Saving mid-trip while both were leased produced no fleet relocation records; fresh resume restored both at their original bays. This prevents a persistent duplicate but discards route progress. An arrival with a nearby camera held the first moving car and hidden parked copy until the destination went offscreen; only then did the one-car pilot commit.

The private pilot used existing actor roots but instantiated replacement car meshes under them. No complete scene draw cost or comparable frame time was measured. A surveyed wheel path has a 0.165 m single-wheel terrain jump over 0.1 m travel at the bay/apron seam. Day route and night arrival images were inspected for the one-car pilot; close wheel contact, concurrent two-car graphics, night movement, broad route/contact safety, all 77 vehicles, and native Windows behavior remain open. Linux results cannot establish Windows performance. The prior one-car extra-actor approach was rejected for +1.17–1.31 ms AMD Linux median and about 50 draws; this scratch lease does not reverse that decision.

## Integration gate

Keep the pilot out of active gameplay. A controller needs atomic lease start, selection cancellation, start/resume visibility reconciliation, offscreen arrival hold, safe rollback and serialized trip state (or an explicit documented rollback policy). It also needs compatible vacant bays and swept paths for the full fleet, close wheel/driver visuals, comparable guarded AMD frame/draw measurements and native platform acceptance. The scratch evidence is at `/home/yeager/.cache/ht-fleet-turnover-8a87-20261227/RESULT.md`; no FPS claim is made.
