# Bus 74 stop request control · 19 December 2026

[EAO’s urban transport photograph, page 18](https://railway-news.com/wp-content/uploads/2023/09/EAO_Transportation-Broschuere_EN_23-02-2022-compressed.pdf#page=10) shows a round red button in a curved grey housing on a pole. [CAPTRON’s rod mounting illustration and product photographs](https://www.captron.com/fileadmin/user_upload/data/downloads/flyer/Change-document-Stop-Request-Buttons-seriesSR_EN_v2026.pdf#page=1) show two chevrons facing the control. The playable bus uses passive yellow chevrons and a separate emissive red lens. Its graphite clasp fits the game’s 45 mm square pole and closes the previous 4.5 mm gap between housing and pole.

## Reproduction

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds all six solids from [bus_request.pipe](../../tools/bus_request.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/request.glb tools/bus_request.pipe
bob render --size 400x420 --spp 22 --out /tmp/request.png tools/bus_request.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_bus_request.py
~~~

Each solid is watertight with positive volume. A surface contact check connects all six. Increasing the radial clearance from 0.3 to 1.8 mm removed a proximity warning between the bezel and cap. The assembly uses 1,136 triangles, three housing surfaces and one lens surface.

Blender 5.3.1 game QA passed for the source and GLB reimport with zero measured UV overlap. The origin lies at the control centre, placing the lower edge 61 mm below zero. Reimport also reports 357 housing and 80 lens vertices duplicated at seams, with zero loose vertices. Six random-colour and wireframe angles were inspected. Disabling even thickness on the review modifier eliminated stray wire extensions at narrow triangles.

## Passenger reach

The first close view showed the wrist reaching the button. The fingertip extended about 94 mm through the lens plane. Moving the pole straight ahead would put it through the next seat. Turning the arm 0.25 radians toward the aisle moves the pole clear. The new mount uses the hand bounds, the lens depth and 4 mm of additional fingertip projection measured at that angle. The lens remains fixed and lights up with the stop request.

An isolated import and the six-stop route passed on Godot NG a1e61e917 with three fare receipts. The test checks the mount against the rail, the saved signal and the closest fingertip vertex within 3 mm of the flat central lens face during the press. X11 captures covered the unlit switch, the [extended hand](../verification/bus-request-20261219.png), a side view at rest and the active signal in daylight and at night. The capture sets the arm and request state directly. The route test drives the normal reach and release.
