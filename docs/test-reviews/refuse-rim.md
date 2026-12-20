# Refuse bin rim

The [open Stowers 240 L bin](https://stowers.co.nz/product/240l-wheelie-bin-base-kit-dark-green/) informed the continuous molded edge and clipped corners. The game retains the three stream finishes and the original 685 × 604 × 43 mm outer envelope. The separate lifting lip, its three webs, four walls and moving lid are unchanged.

Run `blender -b --factory-startup -P tools/build_refuse_rim.py` with Bob 0.1.5 on PATH. Blender 5.3.1 game QA found one closed island, 112 triangles, no UV overlap and no warnings or errors. The four former boxes used 48 triangles. Each bin gains 64 full-detail triangles and loses three mesh instances. No frame times were measured.

An offline check projected the rim and cover OBJ vertices onto the YZ plane and tested the two convex hulls for separation every 0.1° from 0° through 95°. The smallest sampled separating-axis gap was 1.44 mm or more. The 602 mm throat also leaves a nominal millimetre either side of the two 600 mm underside braces. The cover sweep excludes the separately modeled hinges and braces.

Pinned Godot NG a1e61e917 passed `tests/refuse_route.gd` at fixed 30 FPS and `tests/bin_audio.gd` at default timing. The route covers interrupted lifts, collection and unloading. Its clearance assertions concern the four walls. Exact comb contact with the rim was not measured.

The Blender random-color and wireframe sheets show a continuous loop. In matched X11/OpenGL views on AMD Raphael, the [original square opening](../verification/refuse-rim-before-open.png) becomes a [beveled opening](../verification/refuse-rim-after-open.png) with a continuous inner highlight. In the [closed view](../verification/refuse-rim-after-closed.png) the corner follows the lid, and the lifting lip remains visible below. At street distance the change is subtle. The game used one shared, single-surface rim mesh across all 14 bins. Whole-bin assessment remains open.

## Exact-main export check

Commit `a9700dd4` was archived into a clean project with fresh XDG paths. Pinned Godot NG imported it, reran the fixed-30-FPS refuse collection and bin-audio checks, and exported Linux locally. PCK SHA-256 was `87ff613c451527df5c82991aec93a2ffce0e8ce78d2ae47d72cb7f0162f915ef`; executable SHA-256 remained `ec55948e254bec1f41a0644c8d070c8fda3521af67b67439a0abd69244cb0010`. The exported Linux game started under X11/OpenGL and reached the main menu and speedometer checks. No Windows run or frame-time change was measured.
