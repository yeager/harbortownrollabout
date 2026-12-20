# Volva Flakväx 460 rear lamps · 20 December 2026

The original lamp blocks sat 60 mm above the rear underrun beam without supports. Both housings now have integrated feet seated in the beam. The inner clear, central red and outer amber lenses use raised vertical ribs. The layout follows the [FH/FM V1 right lamp](https://www.truckchocdiscount.com/feu-arriere-droit-volvo-fh-fm-v1-8191748/) and [FH/FM combination lamp with mounting studs](https://everestled.com/product/volvo-fh-fm-rear-lamp-20892384-20892389/). The lamps are static. No new braking, reverse or signalling behaviour is included.

![Bracket and ribbed lenses in Godot](../verification/hooklift-tail-20261220.png)

## Verification

Run in a disposable copy with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1.

```sh
mkdir -p source_blender
blender -b --factory-startup --python-exit-code 1 -P tools/build_hooklift_truck.py
blender -b source_blender/hooklift_truck.blend -P .agents/skills/blender-asset-qa/scripts/qa_check.py -- \
  --objects "Rear lamp housings" "Tail lenses" "Reverse lenses" "Indicator lenses" "Rear underrun beam" --profile game
XDG_DATA_HOME="$(mktemp -d)" godot-4.8 --headless --import
for t in hooklift_drive hooklift_clearance hooklift_delivery; do
  XDG_DATA_HOME="$(mktemp -d)" godot-4.8 --headless --script "res://tests/$t.gd"
done
```

Two builds produced identical GLBs. Mesh count fell from 354 to 352 and triangles rose from 123,064 to 123,560. Bob reported two closed components per part. Its two 12 mm gap warnings correspond to deliberate strips of dark housing between colours. Blender game QA passed for housings (200 triangles), red (400), clear (272), amber (272) and beam (108). The selected parts start at 0.355 m because the wheels are outside the selection. Random-colour and thin-wire sheets showed both supports.

Pinned Godot NG a1e61e917 passed all three scenarios, including recovery from the intentional save failure. The first import and graphical run logged cache path errors with a profile path containing a parent-directory segment. Both ran cleanly with fresh absolute paths. Daylight X11 views on AMD showed the mounts and ribs in close-up and the distinct colours across the rear and from further away. The wider vehicle review remains open.
