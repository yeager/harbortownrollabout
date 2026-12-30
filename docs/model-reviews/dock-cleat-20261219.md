# Eastern pontoon cleats · 19 December 2026

For the current rope attachment and measurements see [Pontoon ends](deck-cleats.md#pontoon-ends). The following describes the original installation.

Fourteen dock cleats now share a single mesh. Two flared supports rise from a bevelled plate to a pair of tapered horns. The centre opens underneath the bar, and two washers and hex heads sit above the supports. The standing line ends 62 mm above the old plate centre, within the lower edge of the new bar.

## Reference

The [Dockmate galvanised open-base cleat](https://www.overtons.com/dockmate-galvanized-dock-cleat-10-314110.html) in [the product photograph](https://www.overtons.com/on/demandware.static/-/Sites-global-master-catalog/default/dwa5f81316/images/large/314110_1.jpg) has raised, tapered ends and two mounting holes above the open centre. The model retains the game's 280 mm span and shows installed fasteners. The finish is a single shared metallic material. No reference imagery was imported.

## Checks

- Rebuild with `blender -b --factory-startup -P tools/build_dock_cleat.py`. Blender 5.3.1 game-profile QA passed on `source_blender/DockCleat.blend` and `environment/dock_cleat.glb`. The source has 396 vertices and 760 triangles per cleat. The previous four boxes totalled 48 triangles. Material surfaces per cleat decreased from four to one. No frame-time comparison was made.
- The unchanged plate pivot puts the base at −20 mm in both QA reports. GLB reimport reports 344 duplicated vertices at split seams and no loose vertices. Neither check reported nonmanifold edges, degenerate faces or UV overlap.
- Godot NG 4.8 `a1e61e917` in a separate project copy passed `tests/mooring_anchor.gd` with zero anchor drift and `tests/ferry_passenger.gd` with all seven moorings checked across 58 wave samples and bridge passage in both directions.
- Four Blender views in random colours and wireframe showed the flared feet and bolt heads. A Linux OpenGL Compatibility run checked the shared mesh and all fourteen stern line endpoints across 60 wave updates. Maximum endpoint error was 0.009 mm. The rope still terminates at the centre of the bar without a modelled knot.

![Cleat above the pontoon boards](../verification/dock-cleat-20261219.png)
