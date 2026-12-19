# Tvärbanan platform clocks · 20 December 2026

[Bysmon’s photograph of Alviks strand](https://commons.wikimedia.org/wiki/File:Alviks_strand%2C_h%C3%A5llplats_p%C3%A5_Tv%C3%A4rbanan%2C_2013b.jpg) shows a round, light-coloured clock above the shelter at the end of the platform. [MOBATIME Flex Outdoor, page 1](https://resources.mobatime.com/wp-content/uploads/2022/07/LE-801123.23-FLEX-OUTDOOR-Analoguhr.pdf#page=1) informed the bold rectangular hour indices and black hands. The game places a dark case on a flanged foot between the standing seams at the ramp end of each of the four roofs. The red centre cap stays fixed. The game omits seconds and minor tick marks for readability from the approach.

## Rebuild and inspection

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the stationary double-sided case from [tram_clock.pipe](../../tools/tram_clock.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/clock.glb tools/tram_clock.pipe
bob render --size 400x420 --spp 22 --out /tmp/clock.png tools/tram_clock.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_tram_clock.py
~~~

Bob produced 23 watertight solids, each with a single component and positive volume. A surface intersection check connected all parts to the foot. The twelve indices project 4 mm from both sides of the dial. Blender 5.3.1 game QA passed for the source and GLB with 1,224 triangles, three surfaces and no measured UV overlap. The source had no warnings. Reimport reported 860 split seam vertices and no loose vertices. Six random-colour and wireframe angles were inspected.

Godot adds the moving hands at the spindle. All four stations share one MultiMesh of four hands, with the reverse pair turned 180 degrees to read clockwise from the other approach. The hands follow the school clock and have no independent timer. The fixed case casts shadows. The moving hands do not.

The isolated Godot NG a1e61e917 street tram test passed all four stops on the 683.5 m circuit. The weather transition test verifies that every station uses the same four hands. The headless renderer returns identity for all instance transforms, so directional checks ran under X11. Both headless and X11 weather runs passed.

The [Verkstadstorget approach](../verification/tram-clock-20261220.png) and the opposite face both showed 14:50 under X11. The night view showed 21:15. The dial remains readable under ambient light without adding another lamp.
