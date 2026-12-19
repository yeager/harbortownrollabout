# Rear walk at the police station · 19 December 2026

[Satco’s 65-555 wall light](https://assets.satco.com/media-prod/image/upload/Marketing/SN1776_LED_Full_Cutoff_Wall_Pack_FINAL.pdf#page=1) shows a sloping metal cover and recessed underside lens. The [OEO wall pack](https://oeo.com/content/pdfs/LED_Full_Cutoff_Wall_Pack_Selectable.pdf#page=1) has raised horizontal ribs and side fittings. The three fixtures behind the police station share a graphite housing with four ribs, two side plugs, an open frame and four screws. The mounting plate closes the previous 5 mm gap to the brickwork. Its top edge clears the horizontal facade trim by 20 mm.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the geometry in [police_wall_light.pipe](../../tools/police_wall_light.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/fixture.glb tools/police_wall_light.pipe
bob render --size 400x420 --spp 22 --out /tmp/fixture.png tools/police_wall_light.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_police_wall_light.py
~~~

All 15 solids have positive volume and form one connected assembly by surface contact. The frame has one opening for the existing game diffuser. The housing has two surfaces and 412 triangles. Six random-colour and wireframe angles were inspected. Blender 5.3.1 game QA passed for the source and GLB reimport with zero measured UV overlap. The origin shares the diffuser height, so the plate extends 35 mm below zero. Reimport also reports 353 duplicate vertices at split seams and no loose vertices.

An isolated Godot NG a1e61e917 import, police station gates test and building occlusion test passed. The gates test checks three fixtures against the wall, their diffuser bounds and the day-night-day transition. The existing beam angles and range remain unchanged. In a separate X11 run the three beam axes met the walk at local Z −5.586 m within the strip from −5.60 to −4.52 m. The [daytime close view](../verification/police-wall-light-20261219.png) shows the slope and side fitting. At night the diffuser is visible from below. Parked police vehicles obscure parts of the wider views.
