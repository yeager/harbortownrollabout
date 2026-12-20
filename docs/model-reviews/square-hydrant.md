# Town square training hydrant

The [Mueller Super Centurion 250 product photo](https://www.muellercompany.com/en-ca/water-works/hydrants/fire-hydrants/super-centurion-250/) informed the domed bonnet, flange and pentagonal operating nut. The game keeps its paired side outlets and existing collision box. The right outlet previously sat 70 mm below the hose origin. Both outlet axes are now 560 mm above the foot, so the existing hose begins inside the coupling. The nozzle, spray, and mission logic are unchanged.

[Daylight comparison in the running game](../verification/square-hydrant.jpg) shows the former hydrant above the new one at street distance, up close and with the hose attached. Converting the enamel and iron colours to linear values restored the original red and dark trim after a pale first export.

## Build and checks

With [Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) on PATH, run the following from the project root.

~~~sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_square_hydrant.py
~~~

The [Bob source](../../tools/square_hydrant.pipe) builds eight closed solids. Blender 5.3.1 game QA passed for the source and GLB, with 572 triangles and no measured UV overlap. The source had no warnings. The GLB reimport had 338 coincident vertices at export seams, accepted because the source is closed and the import has no loose vertices or degenerate faces. Random-colour and wire views were reviewed from four angles.

Godot NG a1e61e917 reported one mesh with two surfaces and 572 triangles, down from six mesh instances with six surfaces and 708 triangles. The model measures 425 × 908 × 400 mm and fits the original 440 × 1,100 × 400 mm walking obstacle. No FPS gain was measured. Isolated checks covered AMD X11 gameplay, the fire engine driver test and the fire engine stops in the mission resume test.
