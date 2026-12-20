# Volva Flakväx 460 side guards · 20 December 2026

The [Camac side guard profiles](https://camac-cie.com/80-pare-cycliste) and [Truck and Trailer Spares rail](https://trucktrailerspares.com.au/products/underrum-side-guard-aluminium-rail-3500mm) informed the long pressed section and edge treatment. I adapted the channels for visibility in the yard. Each side keeps the previous 2.10 m length, 145 mm height, brushed steel finish and two carrier positions. Both grooves are 9 mm deep. They read as separate lines beside the locker up close and as a narrow strip at yard distance. The profile is a closed game mesh with no internal cavities.

![Side guard and locker](../verification/hooklift-rails-near-20261220.png)
![Flakväx in the yard](../verification/hooklift-rails-yard-20261220.png)

## Verification

Built twice from b9e1b003 with [Bob 0.1.5](https://github.com/Bndrwe/bob) and Blender 5.3.1 using the [truck build and test commands](hooklift-wings-20261220.md#verification). GLB exports matched byte for byte. Bob reported two watertight components with 120 triangles total. One shared mesh replaces two bevelled boxes. The complete GLB went from 346 meshes and 123,476 triangles to 345 and 123,380. Index and attribute buffers matched for all 344 other meshes.

Godot NG 4.8 a1e61e917 passed check_hooklift_fit, hooklift_drive, hooklift_clearance and hooklift_delivery with fresh isolated profiles, including two deliveries and recovery after a deliberate write failure. Both sides and a yard view were inspected in the running game on AMD OpenGL via X11. Frame time and Windows rendering remain unmeasured. The overall vehicle review stays open.
