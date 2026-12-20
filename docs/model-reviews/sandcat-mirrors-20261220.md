# SandCat door mirrors · 20 December 2026

The game’s black blocks now have a taller housing, a bent arm on a door pad and a separate inward-facing pane. The visual references were [James Holm’s Göteborg photographs](https://feber.se/bil/art/153852/polisens_sandcat/) and [Albin Olsson’s front three-quarter view](https://commons.wikimedia.org/wiki/File:Sandcat_Polisen_G%C3%B6teborg_2009-06-24_1.jpg). The outline, arm bends and 18° angle are estimates. Both panes use the existing satin metal and show environment lighting. They do not provide a rear camera view. The mirror tips moved inward by about 10 mm per side after calibration. Collision and driving code are unchanged.

![Driver-side mount and silvered pane in Godot](../verification/sandcat-mirrors-20261220.png)

## Reproduction

Use an isolated project copy with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1 on PATH. The builder calls Bob on the paired mirror assemblies and checks their closed geometry, component counts and width before joining the existing trim and steel meshes.

```sh
mkdir -p source_blender
touch source_blender/.gdignore
blender -b --factory-startup --python-exit-code 1 -P tools/build_sandcat.py -- --qa-scripts .agents/skills/blender-asset-qa/scripts
XDG_DATA_HOME="$(mktemp -d)" godot-ng --headless --import
XDG_DATA_HOME="$(mktemp -d)" godot-ng --display-driver x11 --rendering-method gl_compatibility --audio-driver Dummy --script res://tools/render_sandcat_thumbnail.gd
XDG_DATA_HOME="$(mktemp -d)" godot-ng --headless --import
for t in sandcat_model sandcat_drive sandcat_yard_exit sandcat_gallery_locales; do
  XDG_DATA_HOME="$(mktemp -d)" godot-ng --headless --script "res://tests/$t.gd"
done
```

Two builds produced byte-identical GLBs with 75,734 triangles (+216), 26 meshes and 35 primitives. The merged trim and steel have 23,112 and 3,232 triangles respectively. Source and GLB game QA passed with 43 and 48 warnings. Stacked UVs serve constant colours, split vertices retain sharp edges, rigid n-gons triangulate on export, covered contact faces remain at joints and the steering rim sits inside the cabin bounds. The four-view random-colour and wire sheets were inspected with thinner wire overlays for the small parts.

Godot NG a1e61e917 on AMD passed all four headless scenarios and the graphical model scenario. The imported GLB and icon hashes matched the generated files. The close-up uses the model test camera at (2.22, 2.05, −0.62) facing (1.12, 1.8, 0.8). Front, rear, cockpit, city and blue-light views were inspected. The graphical drive with image capture reached its gameplay assertions but reported two 349,524-byte GLES texture leaks at shutdown, also previously recorded in the ladder review. This run is not a clean graphical pass. An earlier setup attempt using a missing Blender ignore file and unnormalised profile paths was discarded before reimport.
