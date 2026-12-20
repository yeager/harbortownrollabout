# Volva Flakväx 460 roof lightbar · 20 December 2026

The previous tray started at 3.487 m above the vehicle origin. Even the highest point of the cab roof was only 3.315 m. The new tray stands on two open trapezoidal feet with broad pads seated into the curved roof. The 1.16 m width and the two mesh names used by the game are retained. The six central lenses and two wraparound ends share the existing amber shader.

Visual references were the [ECCO ER0002 mounting feet](https://www.eccoesg.com/us/en/products/accessories/Ecco.Service.CMS.Models.Type/er0002) and the [ECCO 12+ amber lightbar photos](https://lumen.no/products/ecco-12-varsellysbjelke-122-cm). Dimensions, openings and lens count are an interpretation for the fictional cab.

![Rear view of the mounted lightbar in Godot](../verification/hooklift-lightbar-20261220.png)

## Reproduction and review

Run in a disposable project copy with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1 on PATH.

```sh
mkdir -p source_blender
blender -b --factory-startup --python-exit-code 1 -P tools/build_hooklift_truck.py
blender -b source_blender/hooklift_truck.blend -P .agents/skills/blender-asset-qa/scripts/qa_check.py -- \
  --objects "Cab roof beacon base" "Amber roof lightbar" "Cab roof fairing" --profile game
export XDG_DATA_HOME="$(mktemp -d)"
godot-4.8 --headless --import
for t in hooklift_drive hooklift_clearance hooklift_delivery; do
  XDG_DATA_HOME="$(mktemp -d)" godot-4.8 --headless --script "res://tests/$t.gd"
done
```

Two clean Blender runs produced byte-identical GLBs. The tray with feet and lid has 430 triangles and the lenses have 448. The vehicle has 121,864 triangles, up 662. Vertex attributes and index buffers matched the original for the other 354 mesh objects.

Bob reported closed solids with two through holes in the tray assembly. Blender game QA passed for the lightbar and roof together in the source and after GLB reimport. The 3 m ground warning is expected for a roof selection. Reimport also reports duplicate vertices at split normal and UV seams on all three meshes. The source has no open edges, duplicate vertices, detached parts or z-fighting. Random-colour and wire views showed continuous supports and separated optics.

Pinned Godot NG a1e61e917 passed the three scenarios above with isolated profiles. Delivery deliberately triggers a failed write to check recovery. X11 on integrated AMD graphics showed both mounts seated in daylight and darkness. The game applied its beacon shader to the lens mesh. The forward spotlights obscure the bar from directly ahead. The wider cab review, Windows testing and performance measurements remain open.
