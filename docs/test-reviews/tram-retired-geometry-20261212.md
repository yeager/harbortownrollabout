# Release replaced tram scene data — 2026-12-12

Ordinary startup constructed both short trams before fitting the full-length service, then only hid the short cars and gangways. They retained old cabins, saloons, seated passengers, lights and labels. The active trains did not use this geometry.

After successful full-length installation, the obsolete geometry is now freed. The four rolling/chime players already belong to the new middle carriages, and active wheelsets, displays, indicators and door callables already refer to the full-length service. The old door/step/gangway arrays are cleared and invalid weather-clothing entries are removed.

The exchanging passenger remains alive in its original hidden coordinate frame, stripped of all other children. The existing passenger exchange later reparents it into the active carriage. This preserves the initial hidden passenger state and placement. One empty frame may remain afterward; the former detailed car does not. Short-train startup is untouched, and unsuccessful full-length preparation returns before retirement.

## Evidence

- Before/after inventory in fresh profiles: the former hidden roots reduced from ten to one, containing only the exchanging passenger (32 nodes / 23 meshes in the observed startup). Registered old headlights had already been removed during installation; the only remaining hidden references are the live passenger and its clothing.
- A direct synchronous invocation of the actual new retirement helper on a frozen pre-edit source project measured 2,163 to 32 nodes and 1,735 to 23 meshes in the retired hierarchy, with 7,477,664 fewer bytes reported by Godot's static allocator. This is one local allocation observation, not an RSS/VRAM claim. Spawn-dependent counts differ between runs.
- `tests/tram_full_length_start.gd` passed with default rendering and with `--experimental-tram-seats`. Its added lifecycle checks reject retained obsolete geometry, lost sound parents and invalid light/clothing registry entries. Existing lighting, seven-language displays, moving/away-platform door closure and platform alignment coverage remains intact.
- `tests/street_tram.gd`, `tests/tram_passenger.gd` and `tests/tram_weather_shelter.gd` passed: all four stops, normal boarding/alighting, person protection, 63 selectable / nine occupied seats, camera/listener tracking, checkpoint resume and outdoor precipitation with sheltered interiors.
- The actual revised game passed the graphical passenger fixture: seated/aisle camera views and seven-language picker layouts. Seated, aisle and Swedish picker captures were inspected; the full-length interior and its occupants remain visible.
- A separate short-train fallback run retained three cars per train, both pairs of gangways, all six platform door leaves per train and all boarding steps, and advanced normally.
- A paired Compatibility cabin render in the frozen pre-edit project compared before/after cache-only retirement: identical image bytes with time and weather held fixed. The first uncontrolled pair differed by 659 pixels; it was not treated as an exact match. An initial frozen fixture reached the exact image assertion but timed out during shutdown because it left time scale at zero; restoring time scale before quitting yielded a clean final run.

Local evidence: `~/.cache/harbortown-tests/tram-legacy-inventory-20261212.log`, `tram-retire-inventory-20261212.log`, `tram-retire-counts-20261212.log`, `tram-legacy-retire-start-20261212.log`, `tram-retire-{street,passenger,instanced,weather,fallback}-20261212.log`, `tram-legacy-retire-profile-final-20261212.log`, `tram-retired-passenger-render-20261212.log`, the `tram-retired-passenger-*-20261212.png` captures and the associated cache-only scripts/reference project. No source artwork, vehicle shapes or materials were redesigned.

The change reduces retained scene data. No frame-rate improvement is established; Windows RTX 4060 performance and the wider rendering bottleneck remain open. No release packages changed.
