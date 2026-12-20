# Sjömacken wash columns · 20 December 2026

The [3B Industries Tower Blaster photograph](https://3bindustries.com/2023/06/tower-blaster/) shows individual blue feed hoses at each swivel and a dark base under the cabinet. The [Hanna Water Wizard arch, equipment guide page 27](https://www.professionalwash.net/cmsAdmin/uploads/2/hanna_equip_guide.pdf#page=27) shows the stacked inward-facing outlets against a reflective upright. Sjömacken keeps its two freestanding blue columns. Each has a water drop on both approach faces, a stainless faceplate, three pressure lines and recessed outlets.

The old columns floated 20 mm above the forecourt. The rubber feet now sit at road height, with a 2 mm raised stripe. Blender places three attachment points at the measured centres of the outlet rims. The six Godot emitters previously started 20 mm beyond the hardware. They now follow those points at the original heights of 0.42, 1.05 and 1.75 m. Turning the second column through 180 degrees aims its spray into the lane. There is 3.48 m between the tips. As before, vehicle sweeps use each 240 × 360 mm cabinet footprint and exclude protruding fittings. The nozzles are fixed and the wash still uses the existing stopped-vehicle trigger, droplets and audio.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the geometry from [wash_tower.pipe](../../tools/wash_tower.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/washer.glb tools/wash_tower.pipe
bob render --size 400x420 --spp 22 --out /tmp/washer.png tools/wash_tower.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_wash_tower.py
~~~

Bob produced 34 closed solids with positive volumes. A surface intersection check linked every component to the shoe. Moving the lower trim clear of the inlet removed eight back-to-back triangle pairs. Blender 5.3.1 game QA passed for the source and GLB with four surfaces, 2,004 triangles and no measured UV overlap. The source had no warnings. The GLB reimport reported 1,541 split seam vertices and no loose vertices. Six wireframe and random-colour views were inspected.

Godot NG a1e61e917 passed the pump display and wash audio tests in an isolated project. Coverage includes contact with the asphalt, six outlet locations and spray directions, clearance on foot, removal of dirt and both sound sources. The bumper contact test now drives a loaded tow truck through the actual bay at x = −132 m as well as the earlier recovery route at x = −146.07 m. Both passed. A two-metre forward sweep from one metre away detected each cabinet face within 1 mm. X11 inspection covered the [daytime column](../verification/wash-tower-20261220.png), a close view of the hose connections, both approaches, spray in the empty bay and night lighting.
