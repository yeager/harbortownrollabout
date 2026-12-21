# Motorboat lower unit, 21 December 2026

The old rectangular block under the cowling ended at the propeller hub. The new leg narrows towards a rounded shaft housing. A thin anti-ventilation plate sits above the blades and a swept skeg extends below them. The steering and propeller pivots are unchanged.

The [Suzuki DF115Z gear case drawing, figure 42](https://www.czmarine.cz/rozkresy_suzuki/DF90%2801-09%29100%2809%29115%2801-09%29.pdf#page=52) and [DF115/140 lower unit photographs](https://www.ebay.com/itm/127409087866) informed the profile. The model uses original geometry and the boat's existing white finish.

![Motorboat at its berth](../verification/motorboat-lower-unit-berth.png)

The inspection camera also showed the assembly with the hull raised 1.2 m for a clear view of the submerged parts. This adjustment was confined to the review session.

![Propeller and lower unit above water](../verification/motorboat-lower-unit.png)

## Verification

Rebuild from the project root using Bob 0.1.5 on PATH and Blender 5.3.1.

```sh
PYTHONHASHSEED=0 blender -t 1 -b --factory-startup --python-exit-code 1 -P tools/build_motorboat.py
```

The leg has 188 triangles, the plate 92, the shaft housing 156 and the skeg 124. Blender game QA passed for these four parts in the source and GLB. The skeg reaches 0.445 m below the water reference by design. Raw GLB import reports coincident vertices at shading and UV seams. Reimport with vertex merging confirmed closed geometry without duplicates. Colour and wireframe sheets showed connected parts.

The first shaft nose crossed the transom plane. After shortening the nose and moving the leading edges aft, a sweep of the exported vertices from −0.52 to +0.52 radians in 0.001-radian steps found at least 12.4 mm of clearance behind the transom plane at Blender Y = 2.12 m.

Pinned Godot NG 4.8 build 26443087b passed import, `boat_helm_fit`, `boat_steps`, `boat_wakes` and `gamepad_controls`. X11 and OpenGL on AMD showed the moored boat and raised assembly at neutral and full steering lock in one direction. Windows and frame rate were outside this check.
