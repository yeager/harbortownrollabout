# Trionn 530 cab roof · 21 December 2026

The [TRION 530 reference photograph](https://de.tec24.com/1000/183480/800/800/3641480_IMG_44098.jpg) from [this equipment listing](https://de.tec24.com/c-20100/m-claas/t-trion-530-mit-schneidwerk/mid-3641480.html) inspired the high work lights. The fictional cab uses a pale crown swept back from a projecting lip. The graphite visor provides contrast behind all six lenses and wraps around the front pillars.

| Boarded at Kornvik | Main 1e45dd38 | Revised |
| --- | --- | --- |
| Front | [Before](../verification/trionn-roof-before-boarded.png) | [After](../verification/trionn-roof-final-boarded.png) |
| Side | [Before](../verification/trionn-roof-before-profile.png) | [After](../verification/trionn-roof-final-profile.png) |

Bob 0.1.5 reports both [lofts](../../tools/trionn_body.bob) watertight. With Bob on PATH, run `blender --background --factory-startup --python-exit-code 1 --python tools/build_trionn.py` in Blender 5.3.1 to regenerate the editable source and GLB. The underside stays at 3.600 m. The existing lenses move forward 22 mm and up 24 mm. They now share one mesh with their original LED headlamp material and triangle count. All other original node transforms match. The GLB falls from 451 meshes, 455 primitives and 91,210 triangles to 447 meshes, 451 primitives and 91,142 triangles with 16 materials in both.

Use fresh absolute XDG directories and pinned Godot NG build 2 (26443087b) for each run. After import, run `--display-driver x11 --rendering-method gl_compatibility --script res://tools/trionn_ingame_review.gd -- --review-unloading`. The two additional views pause after boarding, before the combine moves. As in the previous review, the harness positions the loaded combine at the delivery mark. The headless scenario is `--headless --script res://tests/harvest_delivery.gd`, repeated with `-- --resume-harvest` and `-- --harvest-profiles`. These checks do not measure FPS or Windows appearance.

Two graphical attempts stopped at boarding while the window was out of focus. A captured frame showed the pause menu. The review script now resumes the game during its automated captures. The game itself still pauses on focus loss. All three headless runs passed, including the driver checks, a single payment after resume and independent crop progress for Axel and Alma.

The final X11 run on AMD passed the rest, harvest, partial auger, full auger and delivery checks. The seated driver remains visible below the visor and all six lenses are distinct.
