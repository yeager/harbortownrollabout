# Volva Flakväx 460 door mirrors · 20 December 2026

The tipper donor supplied a single opaque block on a short bracket on each side. The hooklift now has a tall main pane above a shorter secondary pane, a swept tubular arm and two mounting feet per side. The housings turn inward by 12°. The static silvered material has no live rear camera. The two outer edges stay within the former 3.10 m mirror span. The tipper itself is unchanged.

The split faces and bracket layout draw on the [left Volvo FM/FH replacement assembly](https://www.truckpartswarehouse.com.au/products/mirror-assembly-left-hand) and [right assembly with flat glass](https://truck-accessories.com.au/products/r-h-volvo-mirror-assembly-with-flat-glass-suits-fh-and-fm-models_334707398922_). Placement and dimensions fit the fictional cab.

![Upper and lower glass and mounting feet in Godot](../verification/hooklift-mirrors-20261220.png)

## Reproduction and review

Use [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1 in a disposable copy.

```sh
mkdir -p source_blender
blender -b --factory-startup --python-exit-code 1 -P tools/build_hooklift_truck.py
blender -b source_blender/hooklift_truck.blend -P .agents/skills/blender-asset-qa/scripts/qa_check.py -- \
  --objects "Split mirror housings" "Split mirror glass" "Cab windscreen surround" --profile game
XDG_DATA_HOME="$(mktemp -d)" godot-4.8 --headless --import
for t in hooklift_drive hooklift_clearance hooklift_delivery; do
  XDG_DATA_HOME="$(mktemp -d)" godot-4.8 --headless --script "res://tests/$t.gd"
done
```

Two builds produced byte-identical GLBs. Bob verified two watertight assemblies and four closed panes. Blender source QA passed for the housings (1,392 triangles), panes (240) and windscreen surround (224). The selection begins at 2.025 m because it only covers the upper cab. Random-colour and thin-wire views showed the two assemblies. Total exported triangles rose from 121,864 to 123,064 and mesh count fell from 356 to 354.

Pinned Godot NG a1e61e917 passed all three scenarios. Delivery deliberately tests recovery after a failed save. X11 on integrated AMD graphics showed both mounts seated from front and rear angles and distinct panes from behind in daylight. Wider cab refinement, Windows and performance testing remain open.
