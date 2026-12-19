# Swedish police SandCat front end · 19 December 2026

[Albin Olsson’s photograph in Göteborg, 24 June 2009](https://commons.wikimedia.org/wiki/File:Sandcat_Polisen_G%C3%B6teborg_2009-06-24_1.jpg) shows three broad horizontal grille ribs, slim vents, outboard rectangular lights over amber indicators and two round driving lights with guards. The bumper corners turn towards the wings. The game now uses these forms and an exposed winch drum with a four-roller fairlead. The winch is decorative. Proportions are estimates from the photograph. The blue grille modules remain separate so the existing light banks still alternate.

A first Godot close-up showed daylight above the lamp pockets. Folded panels now close both gaps beneath the bonnet. The new turned profiles share rings around the cable grooves, light buckets and rollers. The revised model has 75,518 triangles, up 2,276 from 73,242, across the same 26 meshes. Each auxiliary lens has 188 triangles. Each main lamp and grille light has 108. The gallery thumbnail was rendered from the model.

## Verification

Blender 5.3.1 game QA passed with zero errors and 42 source and 48 reimport warnings. The rigid planar polygons triangulate at export. Stacked UVs are used with solid colours. Split vertices preserve hard edges and UV seams. Hidden mating faces remain in the assemblies and the steering rim sits inside the combined cabin bounds. The four-view random-colour and wireframe sheets were inspected.

An isolated copy of the game used pinned Godot NG a1e61e917 with a fresh data profile per test. The imported GLB checksum matched the Blender export. Model, driving and police yard exit tests passed headlessly and on X11 with OpenGL Compatibility. The tests cover localised markings, four wheel pivots, both drivers, two dipped beams, four high beams, warning banks and driving through the gate. The close-up, front, rear and gate views were inspected. No frame-rate change was measured.

![SandCat grille, light guards and winch in Godot](../verification/sandcat-nose-20261219.png)
