# Volva Flakväx 460 front grille · 20 December 2026

The five bright, identical donor bars gave the cab little depth. The dark intake on the [FM 460 6×2 Hyva](https://img.youtube.com/vi/E8MNJ8hlIWg/sddefault.jpg) and the [FM 460 JOAB L20](https://www.truck1.fi/img/xxl/35137/Volvo-FM-460-JOAB-L20-Suomi_35137_2587744540805.jpg) informed the contrast and proportions. Four sloping graphite blades widen towards the top, seated in thirteen fins inside a brushed metal rim. In daylight the rim and blade edges remain distinct from the street. Individual fins are subtle even up close. The remaining cab, pillars, interior and hydraulic hoses still need review.

![Grille in daylight](../verification/hooklift-grille-near-20261220.png)
![Truck at street distance](../verification/hooklift-grille-road-20261220.png)

## Verification

Built twice from 4f2de776 using Blender 5.3.1 and [Bob 0.1.5](https://github.com/Bndrwe/bob) with matching GLB bytes. Blender game QA passed for cooling fins (280 triangles), surround (96) and louvres (80). The ground warning is expected because the grille alone starts 1.11 m above the road. Random colour and thin wire views showed the blade supports. The grille stays behind the bumper. No collision or animation changes.

Run in a disposable copy with fresh absolute XDG data, cache and configuration directories for each Godot invocation.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_hooklift_truck.py
blender -b source_blender/hooklift_truck.blend -P .agents/skills/blender-asset-qa/scripts/qa_check.py -- \
  --objects "Flakvax cooling fins" "Flakvax grille surround" "Flakvax grille louvres" --profile game
godot-ng --headless --import
for t in hooklift_drive hooklift_clearance hooklift_delivery; do
  godot-ng --headless --script "res://tests/$t.gd"
done
```

Pinned Godot NG a1e61e917 passed steering, rolling contacts, reversing, blocked loading, two deliveries and recovery after the deliberate save failure. The full GLB went from 352 meshes and 123,560 triangles to 349 and 123,512. In the running game on AMD OpenGL via X11, the same close camera saw 1,167 → 1,161 draws and 328,100 → 327,994 primitives. The street camera saw 1,294 → 1,290 draws and 294,724 → 295,014 primitives. These are individual whole-frame samples including variable HUD content. No frame-rate gain established.
