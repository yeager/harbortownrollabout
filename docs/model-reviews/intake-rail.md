# Wall protection in the ambulance bay

The old wall bars extended through both bollards and the upright door tracks. The [double-D wall guard with fixings](https://plasticsco.co.uk/products/double-d-section-wall-guard-with-fixings) informed the two rubber lobes and the 150 × 55 mm profile. The [Biri wall protector photograph](https://birigroup.ca/cdn/shop/files/wall-guard-black.webp?v=1741171784&width=1445) and [installation examples](https://birigroup.ca/products/40-rubber-wall-protector-ae12102) informed the recessed yellow stripe. The game uses 1.10 m sections with two hexagonal fasteners. The stripe has no emission.

Five sections on each wall span 5.54 m including four 10 mm joints. They run from 0.15 to 5.69 m along the bay, leaving 190 mm before the bollard body and 794 mm before the shutter foot. The new profile projects 55 mm from the wall, 50 mm less than the visible portion of the old bar. The collision shapes, lighting and helipad are unchanged.

## Build and verification

With Bob 0.1.5 on PATH, run the [builder](../../tools/build_intake_rail.py) from the project root.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_intake_rail.py
```

Astra 6.3 modeled the [section](../../tools/intake_rail.pipe) in Bob. The builder checks three closed solids with positive volume and bakes the three colors into one surface. Blender 5.3.1 measured 100 triangles, one UV set, one color attribute and no loose vertices in both the [source](../../source_blender/IntakeRail.blend) and reimported [GLB](../../environment/intake_rail.glb). The 56 source vertices split into 168 on export. Both meshes passed the manifold check after welding the GLB seams. Godot draws all ten sections in one MultiMesh with shadow casting off.

The isolated 08c73bfd archive used Godot NG build 2 (26443087b) with fresh profiles. Headless checks passed for hospital_handoff, hospital_helicopter, ambulance_fittings, ambulance_seating, ambulance_wheels and walker_bounds_reuse. The handoff test checks walking access along both walls, the drive into the bay, a single patient handover and the closed ward. The graphical run also checked all ten instance transforms against the walls, joints and guard clearance.

AMD OpenGL views show the left bollard, street approach and handover doors by day and night. Traffic was hidden for this sheet. The mounting bolts resolve mainly at close range. Frame cost and Windows rendering were not measured.

![Bollard clearance, approach and transfer doors by day and night](../verification/intake-rail.jpg)
