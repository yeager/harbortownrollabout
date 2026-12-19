# Lost umbrella canopy · 19 December 2026

The lost umbrella is returned at the ferry. The bright hem makes the moving edge easier to follow as the umbrella opens. A single Blender mesh replaces the runtime fabric triangles. The eight ribs, strap, handle, rain response and sounds still belong to the game.

## Photographs

Wielkopolanin’s [red Oxford walking umbrella](https://wielkopolanin.com.pl/en/produkt/red-oxford-umbrella-with-trim/) shows a contrasting curved edge in the [side view](https://wielkopolanin.com.pl/wp-content/uploads/2026/09/Oxford-czerwony-z-biala-lamowka-1-.png) and light lines radiating across red fabric in the [upper view](https://wielkopolanin.com.pl/wp-content/uploads/2026/09/Oxford-czerwony-z-biala-lamowka-2-.png). The game uses ivory piping, a scalloped edge and its original eight directions. The widths and shell thickness are visual choices. No photo textures were used.

## Geometry and checks

- Rebuild with `blender -b --factory-startup -P tools/build_umbrella_canopy.py`. Blender 5.3.1 produced `source_blender/UmbrellaCanopy.blend` and `environment/umbrella_canopy.glb`. The cloth has 768 triangles and two materials, up from 144 triangles and one material. The binding shares the fabric mesh.
- Game-profile QA passed on both files. The source has 386 vertices and 448 faces in one closed shell. No nonmanifold edges, loose vertices, degenerate faces or UV overlap were reported. The low point warning on both files is intentional. The origin is at the moving crown, 0.283 m above the underside of the open hem. GLB reimport reports 362 duplicate vertices at split seams and no loose vertices. Checked four views in random colours and wireframe.
- Godot NG 4.8 `a1e61e917` imported the candidate in a separate project copy. `tests/umbrella_audio.gd` and `tests/weather_transition.gd` passed. A Linux OpenGL Compatibility run at the ferry exercised pickup, handover, opening and closing. The local test checked the strap and a fabric vertex within 1 mm of each of the eight tip positions in canopy coordinates over 81 sampled poses. The screenshot uses a close inspection camera and forced rain intensity.

In the first close-up the lower ribs crossed the outer seams. Lowering the elbows by 5 mm and seating the ends 16 mm inside the tip fittings cleared the seams. The final check used a fresh save because the first run had already completed the quest. The original scaling animation still compresses the seams to subpixel widths when fully closed.

![Open umbrella at the ferry](../verification/umbrella-canopy-20261219.png)
