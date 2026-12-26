# Sjöstaden roundabout geometry survey and isolated pilot (2026-12-26)

## Reference and source state

Independent design reference: [WSDOT Design Manual, chapter 1320](https://www.wsdot.wa.gov/publications/manuals/fulltext/M22-01/M22-01.16Revision.pdf#page=82) describes a landscaped central island and a contrasting, mountable truck apron for trailer offtracking. It informed the concept; no geometry was copied. Read active `AGENTS.md`, `scripts/main.gd`, `scripts/street_route.gd` and relevant site source. No active repository files changed.

## Isolated bus-scale geometry at (-330, 0)

`roundabout_geometry.gd` builds a 14.0 m radius asphalt disc, 4.0 m radius/0.18 m high curbed central island, 1.85 m wide curved pavement links in four corner sectors, and a circular static collision shape. It provides a winter/summer island finish hook and an exact radial `surface_at` helper. A pinned `godot-4.8` `26443087b` headless isolated test with fresh absolute XDG paths parsed and instantiated the script: **4 draw surfaces, 480 triangles, 1 cylinder collision shape**; probe heights were road `-0.012`, island `0.183`, walk `0.066`. No full-game or GPU graphic check was run. The basic materials are placeholders; the city's existing road/sidewalk finishes would need to be applied during integration.

The 14 m apron was chosen only for a bus-scale route pilot. The lane agent measured a 6.06 m bus wheelbase and 33° steering limit, requiring about 9.33 m minimum turn radius, then sampled a 14 m apron with a 4 m island. The playable 18.95 m articulated Peterbild has a trailer-bogie radius constraint around 17.23 m and requires an outer apron over 20 m to circulate without an explicit alternate route. The R14 pilot **does not satisfy all-vehicle access** and must not be inserted into the city as-is.

## Local clearance and integration blockers

The existing west avenues/cross streets are 9.6 m wide and their concrete sidewalks begin only about 4.8 m from the junction center. An R14 mesh would appear underneath the higher existing sidewalks unless their original boxes are trimmed and curved corner links added. Existing centerline MultiMesh strokes within the circle must also be omitted. `_surface_height` indexes rectangular AABBs; adding the circular mesh's 28 m square AABB would falsely elevate its corners. Integration needs an exact radial height path or a dedicated circular surface query. The game's road-vehicle solids and on-foot building bounds are separate from a Godot `StaticBody3D`; the island must be registered with both paths and visually checked for curb clipping.

A pinned index probe identifies the nearest building as `bibliotek.glb` at (-310, 17), rotated by PI. Its delivered GLB mesh bounds put the nearest corner approximately **16.27 m** from the junction center. At road R14 and walk R14.15–16.0, the curved pavement is only **1.85 m wide**, with approximately **0.27 m** to the model's conservative bound. Preserving a 2.8 m sidewalk would require moving this building and its address/tree placement roughly 3 m outward, then checking its entry and the adjacent lot. The nearest two avenue lamps are at about 11.5 m radius; a third side-street lamp is at about 15.1 m and may obstruct a walkway. Their source-generated positions and breakable-furniture bounds need relocation. This has not been tested in the active game.

## Larger-site survey

West of x=-510 is occupied by the monster course, museum, rink, harvest field, and grader sites. East of x=162 the current road stops at x≈166.8 and the city boundary is x=170. South candidates near (-300,75) intersect the construction and hooklift yards; near (-230,75) they intersect the paving site and container apron. The central south area contains fleet parking, the park greenway, practice yard and canal.

A north greenfield circle around **(-330,-80)** with R21 apron leaves only **2.6 m** between its south rim z=-59 and the z=-48 tram avenue's north pavement edge z=-56.4, too short for an approach. Moving its center to **(-330,-88)** yields roughly 10.6 m but a 3 m outer walk would reach z=-112, requiring a **20 m northward expansion** of `CITY_INTERIOR`, ground and wall. A second connector near x=-289 would run within about 2.2 m of the heavy-recovery yard's western edge and would add a tram crossing. This is a new road district, not a local decorative insertion.

## Decision

Retain the isolated geometry as a scale/mesh prototype only. Choose between a large greenfield road-district expansion or a smaller R14 site with explicit articulated-vehicle bypass, then verify every playable and AI swept route, pedestrian continuity, lamp/building collision, day/night/winter graphics, and guarded frame cost before integrating. No FPS or native Windows result is claimed.
