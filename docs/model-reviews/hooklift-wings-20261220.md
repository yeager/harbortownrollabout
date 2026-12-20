# Volva Flakväx 460 rear mudguards · 20 December 2026

The flat plates above the rear wheels left a large opening between the tyre and the mudflap. The [Rodoplast moulded truck wing](https://www.rodoplast.com.br/uploads/img_produtos/20230605_152526_012189.jpg) and a [single-axle arch](https://image.made-in-china.com/365f3j00YlMbHRQIVrpS/Heavy-Industry-Tractor-Tractor-Pump-Transit-Truck-Mixer-Truck-Rear-Axle-Semi-Circular-Fender.webp) informed the short shoulders and curved ends. The new guards keep the original width and dark rubber finish. Shorter hangers meet the descending edges. In the yard the four arches separate the wheels from the chassis. The facets catch the light up close. The remaining truck still needs a full review.

![Mudguard shoulders and flaps in daylight](../verification/hooklift-wings-near-20261220.png)
![Truck viewed from the yard](../verification/hooklift-wings-yard-20261220.png)

## Verification

Built with [Bob 0.1.5](https://github.com/Bndrwe/bob) and Blender 5.3.1 from 9e56318b. One rubber mesh contains four watertight shells with 240 triangles total. The complete GLB went from 349 meshes and 123,512 triangles to 346 and 123,320. No frame-rate change was measured.

The isolated shells register as separate islands. Blender game QA passed with the four mounting brackets, four hangers, both longitudinal beams and Chassis crossmember.002 included. The only warning was expected because the selected chassis assembly starts 0.64 m above the road. Random-colour and wireframe views showed four matching arches. The maximum measured rear wheel radius was 510 mm, with approximately 58 mm to the nearest sampled guard edge. Wheel pivots, collision and hydraulics are unchanged.

Run in a disposable copy with fresh absolute XDG directories per Godot invocation.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_hooklift_truck.py
godot-ng --headless --import
for t in tools/check_hooklift_fit tests/hooklift_drive tests/hooklift_clearance tests/hooklift_delivery; do
  godot-ng --headless --script "res://$t.gd"
done
```

Pinned Godot NG a1e61e917 passed all four checks, including loaded deck alignment, six rolling wheels, blocked loading and two deliveries with recovery from the intentional save failure. Both game views were checked under X11 on AMD OpenGL.
