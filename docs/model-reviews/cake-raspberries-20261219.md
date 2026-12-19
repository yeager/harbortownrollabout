# Birthday cake raspberries · 19 December 2026

The seven smooth, tapered cylinders on the birthday cake now share one Blender fruit mesh through a Godot MultiMesh. Each berry has a recessed centre and three staggered rows of small lobes. Vertex colours darken the grooves and centre. The fruit sits on the icing at 145 mm above the carton origin, reaches 159 mm and leaves a 1 mm gap under the closed lid. The centres retain their original 150 mm radius inside the piped border.

## Photo references

[Queenslee Appétit’s Vanilla Raspberry Cake](https://www.queensleeappetit.com/vanilla-raspberry-cake/) includes a [plate of berries beside the cake](https://www.queensleeappetit.com/wp-content/uploads/2018/04/Vanilla-Raspberry-Cake-4.jpg) and a [closer view into a berry](https://www.queensleeappetit.com/wp-content/uploads/2018/04/Vanilla-Raspberry-Cake-8.jpg). The rounded clusters and darker opening informed the model. The number of lobes and fruit size are simplified for the game. No photographs are packaged.

## Checks

- Rebuild with `blender -b --factory-startup -P tools/build_cake_raspberries.py`. Blender 5.3.1 game-profile QA passed on `source_blender/CakeRaspberries.blend` and `environment/cake_raspberries.glb`. The source has 218 vertices, 240 faces, one closed shell and no warnings. The GLB preserves the colour attribute. Its only warning is 174 duplicate vertices at split seams, with no loose vertices. Checked four views in random colours and wireframe.
- One fruit has 432 triangles, or 3,024 across seven instances. The material and mesh are shared. There was no frame-time measurement.
- In an isolated project, Godot NG 4.8 `a1e61e917` passed `tests/carton_audio.gd` for pickup, delivery, pause and lid movement. A Linux OpenGL Compatibility run checked the seven transforms, height and closed-lid clearance, then pickup, delivery, sound playback and alignment of fruit and bow through 90 lid animation steps. Screenshots use close inspection cameras. The host’s fingers still overlap the lid during opening.

![Birthday cake after delivery](../verification/cake-raspberries-20261219.png)
