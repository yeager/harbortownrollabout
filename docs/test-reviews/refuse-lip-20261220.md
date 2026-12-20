# Refuse bin lifting lip

The [detail photograph of the reinforcing ribs](https://image.made-in-china.com/365f3j00EwaHPNyGgFUY/Eco-Friendly-Waste-Segregation-Plastic-Trash-Bin-for-Home-Use.webp) informed the three tapered supports beneath the rim. The game retains the original 560 mm width and outer reach of 363.5 mm from the bin centre. The design keeps the rail on the hinge side to match the collection route.

In the [original close view](../verification/refuse-lip-before.png), the edge looks like a separate strip and the supports end abruptly. The [new close view](../verification/refuse-lip-close.png) shows a continuous bevel above three sloping webs. At [street distance](../verification/refuse-lip-street.png), the rim catches light on all three colours, while the narrow ribs disappear in shadow. Whole-bin assessment remains open.

Rebuild with Bob on PATH and Blender 5.3.1 using `blender -b --factory-startup -P tools/build_refuse_lip.py`. Blender game QA found one closed island, no warnings, no errors and no UV overlap. Solid and wireframe views were inspected. The OBJ receives its finish from the bin in Godot.

Godot NG a1e61e917 on AMD Raphael rendered the X11 comparisons. All 14 bins share the same single-surface mesh. Each bin uses one mesh instance for the lip in place of five, with 60 full-detail triangles in either case. This is a geometry comparison only. Headless checks passed for `tests/refuse_route.gd` at fixed 30 FPS and `tests/bin_audio.gd` at default timing. The route covers interrupted lifts, collection and unloading. Its clearance checks test walls against the teeth and lid, leaving exact lip-tooth contact unmeasured.
