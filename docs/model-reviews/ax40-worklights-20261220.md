# AX40 mirror work lights · 20 December 2026

The [Volvo CE A40J three-quarter photo at Swecon](https://www.swecon.de/contentassets/4dc29168a5654bd5b73847d53866ec41/volvo-find-articulated-hauler-a40j-1000x1000_.jpg) shows a pair of rectangular lights on top of each mirror support. The game's two 270 mm graphite housings each have two recessed lenses and eleven cooling grooves. The saddle fits the existing orange tube. Dimensions and rear detailing are estimates. The lenses use the existing LED finish and add no beam or switch.

![AX40 mirror bracket in Godot](../verification/ax40-worklights-20261220.png)

## Build and verification

Follow the [AX40 builder and collision bake](ax40-steps-20261220.md#reproduction-and-checks) with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1. Two builds produced identical GLBs. Bob reported a watertight case. Each side adds 332 triangles for the case and 108 each for two lenses and a saddle. The export has 85,524 triangles and still uses 82 mesh objects. Source and reimport passed Blender game QA with 418 and 157 warnings. The two new warnings cover ten planar n-gons per rigid housing that triangulate at export. Previous warnings for stacked paint UVs, internal contacts, planar faces and split seams remain. Random-colour and wireframe checks showed seated lenses and open rear grooves.

Godot NG 4.8 a1e61e917 passed the rig, collision model, compound collision, seating, playable and tipping scenarios in an isolated copy with fresh profiles. The rebake increased collision boxes from 246 to 250. All 6,370 rig poses and 91 steering angles passed. Reviewed 12 standard model views, the close-up above and 12 graphical playable captures on AMD via X11. The paired lenses are distinct up close and small at driving distance. Both cockpit views remain clear. No overall model score or frame-rate claim.
