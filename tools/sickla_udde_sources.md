# Sickla Udde geometry and references

Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). The normalized geographic database in [sickla_udde.geo.txt](sickla_udde.geo.txt) is available under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Keep this attribution and license with the geographic data. Credit OpenStreetMap in the game credits when distributing the district.

## Geographic input

- [Overpass API](https://overpass-api.de/api/interpreter) way geometry retrieved on 2026-12-27, with the OSM database timestamp 08:08:04 UTC. The query included ways tagged `building`, `highway`, `railway`, `natural`, `waterway`, `man_made` or `leisure` in the same bounds as the XML extract.
- [OpenStreetMap API XML extract](https://api.openstreetmap.org/api/0.6/map?bbox=18.097,59.302,18.114,59.310) for [courtyard relation 390434](https://www.openstreetmap.org/relation/390434) and the four roof sections of [building 43024387](https://www.openstreetmap.org/way/43024387). The sections follow OSM way order 1552997958 through 1552997961. The main section has a tagged height of 18 m including a 2 m single-pitch roof. The remaining sections are 13 m high.
- The model uses approximate local metres. East is `x = (longitude - 18.104) * 56958` and south is `z = (59.305 - latitude) * 111400`, rounded to centimetres. These are local modeling coordinates, without survey precision.
- The district follows the northern, western and southern shoreline from ways 358688327 and 562055815. The eastern edge is a modeling cut along the far side of Lugnets Allé. The data contains 18 building ways and one courtyard relation. Heights use OSM tags. A floor count of zero means unknown.
- The 85 route paths include footways, steps, roads, cycleways, tram tracks and piers. Land routes are clipped to a 2 m buffer around the outline. Two separate paths retain the ID of clipped footway 238976349. Seven bridge paths across Allébron and Sicklauddsbron and nine attached pier paths extend over water. The circular pier 43024379 closes on its starting vertex. Building rings omit the redundant closing point.
- Geographic records contain the selected geometry and modeling attributes only. There are no map tiles or photographic textures in this dataset.

## Visual references

- [City of Stockholm, Sickla Udde](https://vaxer.stockholm/projekt/hammarby-sjostad/atgarder-sattningar-sickla-udde/) for the street setting.
- [Brunnberg & Forshed](https://www.brunnbergoforshed.se/sickla-udde/) for the housing development.

- [Aerial view of Sickla Udde](https://sodermalm.one/sickla/sickla.html) for the shoreline, staggered housing and circular waterside platform.
- [Sveriges Arkitekter, Vassparken and Observatorium](https://www.arkitekt.se/arkitekturpris/landmarket/vassparken-och-observatorium-vinnare-landmarket-2006/) for the wooden boardwalks through tall reeds and the viewing platform.
- [Google Street View, April 2026](https://www.google.com/maps/@?api=1&map_action=pano&pano=iqZhpzlxWs4WJMmVc_P4iQ) for street-level façade details. Geographic geometry comes from OpenStreetMap.

## Background land and buildings

The `context` array continues the shoreline using OSM ways 358688327, 562055815 and 562055817. The two banks form a single polygon around the southeast end of the canal. The outer modeling cut uses x from −230 to 340 m and z from −280 to 270 m. The polygon shares the eastern district edge without overlapping the main district. All 14 endpoints of the seven bridge paths lie on land.

The `neighbours` array contains 36 background silhouettes on this land with footprint distance at most 100 m from the main district. The selection includes 35 building ways and the exterior of [OSM relation 21288462](https://www.openstreetmap.org/relation/21288462). These are whole exterior footprints, so the far sides can extend beyond 100 m. Background courtyards are simplified. Where mapped height is absent, a level is estimated at 3.2 m and buildings without a level count default to one level. The background footprints were checked for land coverage and mutual area overlap.

## Rebuilding and reviewing

Run `python3 tools/build_sickla_udde.py` from the project root with Bob 1.3.1 on PATH, NumPy 2.4.6, Shapely 2.2.0, trimesh 5.2.6 and mapbox-earcut 2.1.0. Bob builds the rounded entrance canopy. The generator batches the district into 26 meshes with vertex colours, including one shared shadow caster. A second build produced a byte-identical GLB. Import with the pinned editor before running `godot-4.8 --script res://tests/sickla_udde.gd` with isolated XDG directories.

The main menu opens the district in a separate 3D world. 1 or Home frames the district, 2 frames the entrance, left drag orbits, right drag looks around and the wheel zooms. WASD or arrows move, Q/E change elevation and Shift increases speed. Escape or × returns to the menu.

The model is an exterior study. The entrance has paired bays, offset glazing, timber cladding, a numbered stone pier and a shallow canopy. Other façades use procedural windows and balconies. Planting, materials, road widths, paths through steps, bridge decks and the distant skyline are approximate. There are no building interiors or simulated traffic routes in this viewer.

The 960 × 600 AMD Linux Compatibility review used pinned NG 26443087b. The first entrance view intersected a balcony across the street. The revised view clears it and shows the full doorway and roof. The district overview includes both shorelines, Vassparken, the viewing platform and the tram corridor. These are visual checks only. They do not measure frame rate or establish Windows performance.


## On foot

Select 3 to start at street level. WASD moves relative to the camera. The up and down arrows move along the street and left and right turn. Hold Shift to run. Drag to look and scroll to adjust the field of view. Select 1 or 2 to resume free flight.

The generator also writes `environment/sickla_walk.tres`. The collision outline merges land, bridge decks and piers before removing buildings and tree trunks. The platform approach extends to the centre of the round deck so its end overlaps the platform across the whole path width. At eye level the walkable surface is treated as flat. This is a separate first-person exploration mode with no profile changes or vehicle entry.

Pinned Linux test `tests/sickla_walk.gd` covers the door stop, the side of the footbridge, both paths on Allébron, Sicklauddsbron and the round platform approach in both directions. The original tangent contact stopped movement 9.35 m from the platform centre. After the deck adjustment, all eight crossings reached their endpoints within 0.15 m. The 960 × 600 graphical review checked the entry and both views along the pier. Run `tests/sickla_udde.gd` to check menu and camera transitions.

## Golf cart

Press 4 to start on Sickla Kanalgata. W or Up accelerates, S or Down brakes and reverses, and A/D or Left/Right steers. Drag to look around. Switching views stops the motor. Selecting the cart again resets the trip.

The existing [golf cart](../docs/model-reviews/golf-cart.md) loads on demand. The builder intersects the road footprint with the walkable surface to generate `environment/sickla_road.tres`. A circular collider follows this flat boundary and nudges the cart away from kerbs. The front tyres, steering wheel and hands follow manual steering and automatic kerb corrections. The visual correction decays independently of driving input. The viewer has no city transfer, saved vehicle state or ambient traffic.

Pinned Linux tests covered both steering directions, grip alignment, braking, reverse and 72 simulated seconds of continuous throttle around the bend with 61 boundary contacts. The headless and AMD graphical menu tests each completed two round trips including keyboard acceleration. The regenerated district and both collision resources matched byte for byte.

### Cart steering update check

Compared with b20a1b9a on AMD Linux using NG 26443087b. Reset each cart and call drive at 60 Hz for 4,320 steps per case. Compare the cart transform, speed, body velocity, wheel, tyres, hands and sleeves at each step. With no throttle or steering, all 4,320 steps skip the driving update. With full forward throttle and no manual steering, 4,108 steps skip wheel and arm fitting. With full throttle and steering set to sin(step × 0.03), 452 steps skip fitting.

Only sleeve transforms differed. Maximum displacement of the local origin or unit axis endpoints was below 0.00000022 m. Fixed 60 Hz GL cockpit captures at peak automatic steering (step 718, zero-based) and one second later matched the original PNGs byte for byte. These counts measure avoided updates. No FPS estimate follows from them.
