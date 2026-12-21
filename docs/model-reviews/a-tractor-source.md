# A-tractor source rebuild on AMD

At 53bcce8a, a clean Git archive failed at line 509 of `tools/build_a_tractor.py`. Blender could not open `source_blender/a_traktor_plate.png`. Restore the plate from the byte-identical tracked `vehicles/a_traktor_a_traktor_plate.png` (SHA-256 `46c76162717bc727cb9067b4d1cda87e5cf488735ba62bc4db596150b4c14a8f`). The source directory is ignored by Godot. This repair adds a build input only.

Run in a disposable checkout, since the script replaces both the GLB and the Blender scene.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_a_tractor.py
```

The historical Blender file has 395 objects, including 30 individual **Headlight glass flute** parts. The builder starts from an empty scene. It makes 45 ribs per lamp and joins each side under **Headlamp optical flutes**. Both assemblies already exist in the shipped GLB. The [1989 Volvo 740 front reference](https://www.classic.com/a/hh-auctioneers-uk-pavilion-gardens-2023-2-8pJaqLW/lots/1989-volvo-740-se-estate-n1kqyGp/) is retained for comparison.

Six Blender 5.3.1 exports preserved all 523 node records, vertex positions, 521 meshes and 38 materials. The GLBs varied in bytes even with one thread. Mesh datablock names differed by locale. UV differences reached 1.20e-7. Tow-ball triangle indices varied and two normal components differed by up to 9.35e-5. The fourth export used for graphical review matched all baseline indices and normals. No runtime replacement or byte-stability claim is warranted.

The game-profile Blender check on the first rebuild reported 17 errors and 301 warnings, including wheel-arch UVs, a degenerate arch face and overlapping bed trim. Each joined optical assembly has 1,980 triangles, 45 islands and no degenerate faces. The checker flagged 104 back-to-back pairs per lens against the glass. Keep the generated scene as an investigation artifact pending separate geometry review. The source PNG alone changes no mesh.

Pinned Godot NG 26443087b ran in X11 Compatibility with the safe render thread on AMD. The running game showed both lamps off by day and illuminated at night. Corresponding 3840 × 1080 captures had zero changed RGB pixels in the two lamp rectangles (1370,500)–(1640,690) and (2190,515)–(2480,705) at either time. HUD and some other pixels outside those regions differed. The plate and seat PNGs embedded in all six rebuilds match the committed GLB byte for byte.

The headless headlight_flash, vehicle_gallery_drive and steering_rake scenarios exited successfully against the fourth export on the same pin.
