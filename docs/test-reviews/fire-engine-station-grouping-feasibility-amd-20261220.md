# Moving fire-engine grouping feasibility (AMD, 2026-12-20)

Status: **inconclusive; no candidate promoted or timed**. No active project files were edited or pushed.

## Source audit

The moving fire engine uses `res://vehicles/brandbil.glb` (`VEHICLE_SCENES_ALL` entry 2 in `scripts/main.gd`). The current local traffic benchmark's native path passes `item.model` to `parked_vehicle_batch.gd.build(..., local_space=true)` and separates `TrafficOccupants` and wheel/steering subtrees. That helper accepts only rigid, leaf, single-surface opaque `ArrayMesh` instances with compatible transforms and groups them by material. Thus body-panel instances may be reduced while moving wheels, occupants, glass, emissive lights, and other special surfaces retain their own draw behavior. The previous bakery inventory counted 1,104 fire-engine model surfaces, but that is an upper bound before exclusions, not a predicted draw saving. Prior targeted Bakery fire-engine run saved zero draw calls, so Station camera visibility is the unresolved gate. The Station RID trace of 196,248 RS-visible dirty events proves updates, not frustum-visible draws.

## Isolated probe and why its measurements are invalid

I made a cache copy at `/home/yeager/.cache/harbortown-fire-station-1220/project` and used the pinned `a1e61e917` Godot binary with fresh absolute XDG paths. The first control run from the committed archive could not load new fixture dependencies: `facade_batch.gd` and `tram_platform_information.glb` were absent from that commit snapshot. I then copied active game files into the cache and successfully ran a 60-frame control, but those active files contain pre-existing uncommitted changes. I stopped its candidate run when the parent agent required an exact committed-main baseline. **The control output must not be used for a performance or structural claim.** No graphical comparison or ABBA timing was completed.

## Next valid gate

Recreate the control entirely from one committed main revision, import that snapshot with the pinned engine, and apply an explicit cache-only fire-engine grouping patch to a second copy of the same snapshot. Record source instances and resulting material surfaces, compare Station-route draw calls/primitives and near/far/night stills, and run warm ABBA only if the structural and visual gates pass. If the committed fixture lacks the native-LOD helper, include that helper explicitly as part of the candidate rather than borrowing uncommitted active files into either baseline.
