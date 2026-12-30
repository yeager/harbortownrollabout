# Fixed-camera vehicle review

Use the same pinned Godot NG build, renderer and imported scene settings for both captures. Keep the photographer's files and generated photo crops local. For the compact SUV, see the [source, framing and results](../../docs/model-reviews/road-fleet.md#compact-suv-roof).

Set up Python with numpy, Pillow and opencv-python-headless. The example uses an absolute local path in PHOTO. Run from the project root. For each revision, import the updated GLB in a scratch copy first. Use a fresh output directory for each capture so earlier evidence survives.

```bash
set -eu
qa=tools/visual_qa
config="$PWD/$qa/compact_suv.json"
run=$(mktemp -d "$HOME/.cache/vehicle-review.XXXXXX")
capture_vehicle_review() {
    local output="$run/$1"
    mkdir "$output"
    XDG_CONFIG_HOME="$output/config" XDG_CACHE_HOME="$output/cache" XDG_DATA_HOME="$output/data" \
      godot-4.8 --audio-driver Dummy --rendering-method gl_compatibility \
        --script "res://$qa/render.gd" -- "$config" "$2" "$output"
}
capture_vehicle_review before "$BASELINE_SCENE"
capture_vehicle_review after "$REVISED_SCENE"
python3 "$qa/compare.py" "$config" "$PHOTO" "$run/before" "$run/after" \
    "$run/review" --change "Lower greenhouse and taper rails"
python3 -B -m unittest discover -s "$qa"
```

Use absolute imported .scn paths or res:// paths for the scenes. On a headless Linux machine use Xvfb with a graphical renderer. The camera target, orthographic height, reference trace, two lighting setups and reserved angles are fixed before editing. The renderer saves the configuration with each capture. The comparator rejects mismatched configurations, changed photographs and clipped renders. It records available EXIF values. If the photo lacks a calibrated camera, document how it was approximated.

Trace the outline in reference pixels, excluding cast shadows. OpenCV refines a three-pixel band with GrabCut. A render alpha of 32 or higher includes tinted glass. Symmetric contour distance samples both edge sets, including holes. Red marks excess and cyan marks missing coverage. The three crops centre on the largest disjoint concentrations of mismatched pixels. A projected gap or overlap is a lead for inspection. Hidden intersections need a geometry test.

Review diagnostics.jpg and views.jpg per pass. Compare against the last accepted version. Require higher IoU, lower mean distance, no increase in the 95th percentile and visual approval across all views. Keep failed reports. Limit the compact SUV review to two candidate shapes. For the selected result repeat the comparison with a new output directory and --final to reveal holdouts.jpg under a second light. Reject visible regressions even if the numeric gate passes.
