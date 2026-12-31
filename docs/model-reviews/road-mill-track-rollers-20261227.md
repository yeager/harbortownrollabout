# Road milling machine crawler roller finish · 27 December 2026

An actual-city low-angle view showed a row of bright, near-white support rollers beneath each crawler. They read as exposed balls instead of part of the track undercarriage. The [official Wirtgen W 100 Fi series brochure, undercarriage photo on page 8](https://www.wirtgen-group.com/binary/full/o229540v77_W_brochuredatasheet_W100FiW130Fi_0922_V1_EN.pdf#page=8) provided an independent reference for a darker crawler assembly. The playable vehicle remains a generic design.

The five lower support rollers in each of the four crawler pods now use the existing dark frame finish. The rollers, shoes, end sprockets, animation pivots, collision and job behavior retain their geometry and positions. The exposed end hubs remain light steel, preserving axle legibility. This is a material assignment change in `environment/work_vehicle_yard.gd`; no new mesh or material was added.

| View | Before | After |
| --- | --- | --- |
| Low side daylight | ![Before, daylight](../verification/road-mill-track-rollers-control-day-20261227.png) | ![After, daylight](../verification/road-mill-track-rollers-candidate-day-20261227.png) |
| Low side night | ![Before, night](../verification/road-mill-track-rollers-control-night-20261227.png) | ![After, night](../verification/road-mill-track-rollers-candidate-night-20261227.png) |

The paired actual-city 1280×800 AMD OpenGL Compatibility captures used the pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`, the same fixed camera and fresh absolute XDG profiles. The support-roller row is less visually dominant while the track loop and end hubs remain readable. Day and night captures retained 11,971/9,079 draw calls and 1,430,415/1,069,307 submitted primitives, respectively. These counters do not establish frame-time or Windows performance.

The pinned `road_milling_resume` scenario completed the eight-metre job, track-wheel motion in both directions, checkpoint resume and reset. `steering_rake` also passed. Broader material realism and a current six-axis quality reassessment remain open.

## Roller clearance and bearing caps

A closer view after the [belt animation change](../test-reviews/road-mill-belts.md) revealed 52 mm of overlap between adjacent 272 mm rollers. The [manufacturer’s track roller guide](https://parts.wirtgen-group.com/en-gb/parts-guide/wirtgen/undercarriage-crawler-drive/track-rollers/) shows separate lower rollers with inset faces and lighter axle caps. The illustrations guide appearance. The dimensions below fit the game crawler.

Five 150 mm rollers on 160 mm centres leave 10 mm between neighbours and just over 5 mm to the nearest end sprocket. Their rolling circles meet the inner shoe plane. Each mounting boss extends 6 mm into the frame. The animation uses the revised radius. The driven and parked versions share the same mesh.

![Original on the left and revised on the right, with daylight and night crops](../verification/road-mill-roller-clearance.jpg)

Rebuild from the checkout with Bob 1.3.1 on PATH and Blender 5.3.1.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_road_mill_roller.py
bob inspect environment/road_mill_roller.glb
```

A second build matched byte for byte. Bob reported a closed solid. Blender game QA passed after UV unwrapping. The exported 348-triangle roller has one surface. Accepted warnings cover 200 coincident vertices at shading and UV seams and a −21 mm lower bound along the axle in Blender. The pivot belongs at the axle. Random-colour and wireframe checks showed a continuous lip and recessed seal.

On Linux Godot NG 26443087b with AMD Compatibility, compare the original cylinders and replacement rollers in the same paused game at 960 × 760. Hide the mission marker in both variants. Use a 52° camera, 45 m range and ABBA order with eight settling frames. Draws matched in all six views at 4178, 1260, 5582, 4463, 1314 and 2566. Submitted primitives increased by 3120–6300 per frame. No FPS improvement claimed. The end hubs still have flat faces and the seals lose contrast at night. Detail rises from 70 to 75. Material response keeps the overall score at 60.

The road milling scenario checks the imported radius, track contact, outward orientation, clearances and all 28 rotating wheels through forward and reverse travel.
