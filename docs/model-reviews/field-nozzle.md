# Fält fountain outlet

[Thomas Nordström's installation photographs and description](https://tno.nu/portfolio/hammarby-sjostad-2003/) informed the black basalt finish, green tile grid and seasonal use. [Hammarby Sjöstad's local newspaper](https://www.tidningenhammarbysjostad.se/konst-i-sjstan) shows the dome silhouette and spacing. The recessed stainless flange and its dimensions are an interpretation. Neither source establishes the exact fitting.

The shared stone has a 918 mm footprint. Its recessed seat holds a turned, open insert with a 52 mm throat. The lip reaches 460 mm above the slab at the original emitter height. Each outlet uses one shared mesh with two surfaces. The existing light ring, winter cover, spray timing, audio and driving surface remain in place.

## Reproduction

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_field_nozzle.py` with [Bob](https://github.com/Bndrwe/bob) 0.1.5 on PATH. The script reads `tools/field_nozzle.pipe` and writes the editable Blender file and GLB. Bob reported two closed components with no boundary or nonmanifold edges. The stone has genus zero and the insert genus one.

After import, run `tests/field_nozzle.gd` and `tests/weather_transition.gd` with Godot NG headless. Both passed on a1e61e917. All sixteen emitter positions agree with the top centres of the imported bounds within 1 mm. This check covers placement, not contact physics.

[Graphical review](images/field-nozzle-20261220.png) shows the idle outlet, spray, square and winter cover in the AMD OpenGL renderer.

Set NOZZLE_OUT to an existing absolute output directory and run `godot-ng --display-driver x11 --rendering-method gl_compatibility --resolution 1152x720 --windowed --script res://tools/review_field_nozzle.gd`. In the AMD OpenGL city view the inactive fitting has a visible dark centre, active droplets emerge through the lip and the cover encloses the fitting. The square view retains the four rows. The tool switches the fountain alone for the winter check. The translucent cover differs from the white hoods in the reference description, and the spray still uses visibly separate drops. Full model review remains open.
