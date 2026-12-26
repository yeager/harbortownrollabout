# Mobile wood chipper discharge duct · 26 December 2026

## Reference and geometry

The [Ufkes Greentec truck-mounted chipper](https://www.ufkes.net/index.php/machine/greentec-952-mega-truck-body/?lang=en) documents an adjustable Venturi discharge pipe and electric deflector. The [Tajfun CUBE](https://tajfun.com/chipper-cube) provides another official view of a curved chip outlet. These guided an original, generic duct shape; no reference images or manufacturer marks are in the game.

The prior five-ring square tube had striped normal shading along its bend. Bob 1.3.1 now authors a nine-section, eight-corner loft with a 35 mm wall and a cut through the outlet. Rebuild the delivered mesh with:

```sh
bob eval --strict tools/wood_chipper_duct.pipe --out vehicles/wood_chipper_duct.glb
```

The strict Bob mesh is watertight. Blender 5.3.1 reimported a single named `Duct` mesh with 348 triangles. The pinned Godot NG importer delivered one surface and 348 triangles, replacing the 32-triangle procedural tube. The existing enamel material, swivel, yellow deflector, feed/discharge markers, truck envelope and controls remain in place. The outer duct bounds differ from the original by less than 0.2 mm vertically and 0.1 mm in depth. A ray through the outlet centre travels 1.215 m before hitting an inner bend; the original open tube gave 1.270 m, whereas an earlier capped trial hit at 0.206 m and was rejected.

## Graphics and runtime check

Matched 1280 × 720 AMD Linux OpenGL Compatibility yard views were inspected in daylight and at night. The revised elbow reads more smoothly and removes the original striped shading. The outlet remains visually open beneath the deflector. A private isolated model view kept **54 draws** and changed from 16,388 to 16,704 submitted primitives, exactly the 316 added duct triangles. Whole-city draw counters varied across launches and are not used as a cost comparison.

![Original day duct](../verification/wood-chipper-duct-before-day-20261226.png)

![Revised day duct](../verification/wood-chipper-duct-after-day-20261226.png)

![Original night duct](../verification/wood-chipper-duct-before-night-20261226.png)

![Revised night duct](../verification/wood-chipper-duct-after-night-20261226.png)

The pinned `wood_chipper_job` scenario passed driving, feeding, discharge, restore and reset after final import. The shell still uses an artistic enamel finish without dedicated normal/roughness maps. No timed frame-rate gain, native Windows/macOS result or 99/100 likeness score follows from these checks.
