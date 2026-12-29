# Warehouse exterior

The [Hörmann loading dock photographs](https://www.hormann.nl/industrie-handel-en-overheid/industriedeuren/dockequipment/) show repeated bays with dark perimeter seals, buffers and a continuous wall above the doors. The game has an open loading apron, numbered raised shutters, guide rails and rubber buffers. Its simplified rigid frames lack the flexible seals and weathering of the reference. Repetitive plain cladding and flat glazing remain visible from the street.

[Previous left and revised right](../verification/warehouse-lintels.jpg). The two headers ended 90 cm short of the adjoining piers, leaving openings to the roof and unsupported vertical seams. Each now spans from 2.60 to 9.10 m from the centreline. The underside stays at 4.58 m. No ground-level clearance was removed. The eight opaque walls and two pitched roof sheets now hide geometry only within inset boxes. Both gables and moving parts remain independent.

The loading test exercised forklift controls, pallet handling, unloading, rewards and truck return. The building test checked both bay openings, panel opacity and containment against the wall and roof triangles.

## Camera sweeps

Godot NG 26443087b on Linux, Mesa llvmpipe with eight workers, Compatibility at 960 × 760, paused simulation, 55 degree field of view, 80 m far plane. One warm traversal, then four passes with twelve settling frames and 49 timed positions each. Only the ten warehouse occluders change between timed passes. Every sixth frame was captured outside the timer.

The west sweep entered the restaurant and was excluded. The initial east sweep at world x = −420 was partly obscured by a truck. It dropped from 6,321 to 3,840 draws with 18 exact RGB pairs, but is a close obstruction test. Before extending the lintels, the avenue sweep with off/on/on/off passes reduced mean draws from 5,577 to 5,083 and measured 8.18 to 8.63 FPS. The first and last baseline passes varied widely.

With both lintels repaired, the camera moved along world z = 35 from x = −455.5 to −419.5 at height 2.6 m. On/off/off/on passes measured 10.89 → 11.76 FPS with 5,581 → 5,084 mean draws and 549,663 → 504,676 primitives. All 18 paired RGB captures matched. This measures occlusion on the repaired building, with no hardware GPU or Windows claim.

Provisional scores are shape 70, detail 65, color 65, material 55, likeness 60 and in-game fit 70. Flat clerestory panels and uniform metal finish limit the minimum to 55.
