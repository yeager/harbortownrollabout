# Trionn 530 cab, access and grain level

The [CLAAS TRION cab photographs on pages 21–22](https://www.claas.com/caas/claas/media/90110/data/ea62e596ab606ea1aa7a9e669ed225c7#page=21) informed the driver sightlines, raked posts, curved brow and inset side glass. The [530 field photographs](https://claascdn.co.uk/testimonials/369064/20211013154804_cls2607-scott-hamilton-article.pdf#page=2) and [grain collection photographs on page 16](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14#page=16) show the raised side sheets, open well and central heap. The game retains its own markings, seat positions, clearances and unloading arc.

![Boarding side and seated view before and after the revision, followed by open access and Alma driving](../verification/trionn-cab-access.jpg)

The installed model faces through a half-turn relative to the vehicle. That put the old ladder on the opposite side to the boarding action. The bottom step now sits at vehicle-local (−1.60, 0.48, −2.265) m. The existing approach at (−4, 0, −2.25) m stays outside the header collision envelope. Paired handholds leave the landing clear. The glass, latch and frame swing together through 82° in 0.38 s when boarding is available. The door pauses with the game, closes when occupied or hidden and resets on restore. Boarding still switches directly to the seated pose. There is no ladder animation or walking simulation inside the cab.

The visor, roof and lower sill follow the windscreen bow. A narrow return on the posts covers the seam behind the closed door. Both seated portraits retain their existing scale and steering poses. The driver-eye views show the field and the header edge ahead, with the reel and crop divider visible to the left.

![Tank before and after, quarter full, full, transferring and empty at Kornvik](../verification/trionn-grain-level.jpg)

The new bin has a recessed floor, splayed upper sheets and a central fill tube. One mesh shows the approximate barley level. The game caches it on import and changes its height only when the displayed fraction changes. During transfer the visible level drops with the saved unload timer. The cargo count and reward still change together at delivery. The tube and covers are static. Grain movement inside the tank is illustrative.

## Reproduction and checks

Astra 6.3 modeling pass on revision `e1fcfc58fad64697b542b60253f13f04b0944da4` using [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1 on Linux. Use an isolated checkout with Bob on PATH. The build writes the Blender scene and GLB. The build and two separate exports of the scene produced SHA-256 `c51d93635f73db6749627fa15213d24ebbb6151e4178bdac756a80d645177dfc`.

```sh
blender -b --factory-startup --python-exit-code 1 --python tools/build_trionn.py
blender -b source_blender/trionn_530.blend --python-exit-code 1 --python-expr 'import bpy,sys,os; sys.path.insert(0,os.path.abspath("tools")); import build_vehicles as v; v.export_vehicle(bpy.data.objects["Claars Trionn 530"],"trionn_530.glb")'
godot-ng --headless --import
godot-ng --script res://tools/trionn_ingame_review.gd -- --review-unloading
```

| Metric | Previous | Revised |
|---|---:|---:|
| GLB bytes | 3,426,104 | 3,398,052 |
| Unique meshes | 333 | 327 |
| Primitives | 338 | 332 |
| Materials | 16 | 17 |
| Unique triangles | 72,358 | 71,558 |
| Imported surfaces across instances | 344 | 338 |
| Full-detail triangles across instances | 78,862 | 78,062 |
| Coarsest available triangles across instances | 8,370 | 8,856 |

Joining the ladder grips and simplifying their bevels offsets the new parts at full detail. The most distant meshes cost 486 extra triangles, including 164 for the tube and 64 for the door frame. Counts include the visible load. Surface counts do not measure actual draw calls.

Blender game-profile QA found zero errors. The 90 warnings include 75 rigid n-gons, nine overlapping UV sets on untextured assemblies, four internal contact warnings at the pedals, motor and extinguisher, four duplicate grille vertices in one warning, and the existing 14 mm tire penetration. Revisit overlapping UVs before texture baking. Six-direction material, wire and random-color views were inspected. A mesh intersection sweep at one-degree intervals from 0° through 85° found only intended contacts between the frame and hinge pins.

Pinned Godot NG build 2 (26443087b) used fresh absolute XDG profiles. Folded and swept bounds and measured model boxes matched the baseline at 0°, 22.5°, 45°, 67.5° and 90°. The steering rake, vehicle occupancy, harvest delivery, resume-harvest and harvest-profiles scenarios passed. The graphical review used a private Weston display and Mesa llvmpipe for 23 in-game views, including both portraits, boarding, empty and loaded tanks, auger motion and delivery. The new views hide the HUD because the scripted cameras freeze normal HUD updates. Hardware frame time, other platforms and final art approval remain open.

## Integrated controls, restore and hardware review

![Final production cameras and refreshed controls, including right-hand head-look and the ready boarding action](../verification/trionn-normal-cameras-20261222.jpg)

Root composed this asset with the later main source and reviewed 23 hardware OpenGL inspection views, followed by eight final 1280×800 production-camera views: approach, exterior and forward cab views, right/down head-look controls for each portrait, and a full-load exterior. The normal forward view emphasizes the field; the existing head-look control exposes the monitor. Scripted observers refresh the ordinary UI and freeze simulation between views. These images do not measure frame rate.

The review exposed a pre-existing control mismatch: F could board at the ladder while the on-screen primary button remained disabled. The button now uses the same ready-to-board condition and existing localized `Enter %s` template with the proper vehicle name. A negative-control test reproduces the disabled button; final keyboard and simulated tablet tests enable and use it in all seven languages. The right-anchored primary action grows inward so its complete localized caption stays within the 1280×800 frame; the tests check those bounds after each language change.

Independent geometry checks test all 82 visible meshes of each seated portrait against 14 actual cab roof, glass, door, pillar and bulkhead meshes. There are no triangle intersections at the unchanged 0.70/0.64 seated scales. Lowest roof height minus avatar top is 353.20/407.76 mm. All door parts through 0–82° remain inside the cached folded vehicle bounds; no larger road collision envelope is introduced.

A separate pre-existing restore defect left the old operator driving after a profile reset interrupted unloading. Restore now validates the complete record before changing occupancy and uses the existing recovery exit. Invalid records or blocked exits preserve the current session. Ordinary gameplay exits remain blocked during transfer and auger return. The focused lifecycle test changes independent profiles during half-transfer, restores the load and completes one payout. Cargo accounting and the visual level remain distinct.

The integrated local gate includes delivery, simulated touch delivery, harvest resume, independent harvest profiles, lifecycle restore, steering rake, 132 vehicle selections, full idle camera and general profile resume. The additional harvest variants and lifecycle scenario are registered before package export. Evidence is retained in `/home/yeager/.cache/ht-trionn-cab-main-70cd721e/` and `/home/yeager/.cache/ht-trionn-independent/`. Original active source/assets are preserved. Hardware FPS, native platform packaging and final art approval remain separate gates.

A clean staged-tree Linux release export also passes the actual executable’s X11/OpenGL Safe startup check (menu and speedometer readiness). The pinned editor running the exported PCK passes ferry idle/bridge, harvest delivery and Trionn restore lifecycle scenarios, verifying the shipped imported resources. Release templates disable command-line script overrides; an attempted headless script invocation therefore ran the ordinary splash and is excluded from scenario evidence. The 4,388-entry PCK manifest contains no docs, modeling sources, tests, tools, packaging sources, cache paths or private-key/photo filename matches. Evidence: `/home/yeager/.cache/ht-trionn-staged-linux-20261222/`. This is a local Linux package check, not native Windows/macOS verification.
