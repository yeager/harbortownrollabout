# Everyday hood and fender joins

[Front corners before and after](../verification/hood-comparison.jpg) in road ID order 66–75, two pairs per row. [Final daylight street views](../verification/hoodtown.jpg) show the occupied cars with the existing lights and registration plates. The [compact car photographs](https://autodr.it/panda-8272) and the [individual body references](everyday-cars.md) informed the transition between the hood and wheel arch.

Bob 1.3.1 and Blender 5.3.1 reproduced all ten previous GLBs byte for byte. Hiding the separate front shoulders exposed the leading edge of the side pressing. Tapering the shoulders alone left triangular seams. The revised Bob profile lowers the pressing at the nose. The hood now rolls over the sides and replaces both front shoulder pieces. Extending the bumper return closed a narrow gap visible side-on on ID 67. The footwell end wall also moves forward 4 mm to separate coincident faces from the floor pan.

The Blender game profile passed on all ten editable sources and all ten imported exports. [Random colors and wireframes](../verification/hood-mesh-check.jpg) cover the exported parts. Retained warnings include duplicate vertices at exported UV and normal seams, 15–26 opposing fitting contact pairs per car, and four glass and enamel contacts on ID 70. These contacts preserve closed parts. No coincident same-facing pairs were reported. The panels still have angular transitions and simplified lamps. Ratings remain provisional and unchanged.

## Triangles by object

The editable and reimported object totals matched. Tire counts apply to each of four wheels. The [mesh register](../ModelRegister.md) counts shared geometry once. Each model loses 184 triangles, or 1,840 combined. This is a geometry reduction with no measured FPS claim.

| ID | Enamel | Fittings | Headlight | Reverse lamp | Tire and alloy | Glazing | Steering rim | Tail lamp |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 66 | 2444 | 8132 | 88 | 40 | 860 | 512 | 416 | 64 |
| 67 | 2544 | 7988 | 152 | 40 | 880 | 512 | 416 | 88 |
| 68 | 2680 | 7368 | 88 | 40 | 900 | 512 | 416 | 88 |
| 69 | 3028 | 6896 | 88 | 40 | 920 | 512 | 416 | 64 |
| 70 | 3028 | 7076 | 104 | 40 | 860 | 512 | 416 | 184 |
| 71 | 3028 | 6992 | 64 | 40 | 960 | 512 | 416 | 64 |
| 72 | 3028 | 7036 | 104 | 40 | 960 | 512 | 416 | 176 |
| 73 | 1960 | 8688 | 216 | 40 | 920 | 512 | 416 | 88 |
| 74 | 2444 | 7816 | 104 | 40 | 860 | 512 | 416 | 104 |
| 75 | 2444 | 8620 | 216 | 40 | 880 | 512 | 416 | 64 |

Pinned Linux Godot NG 26443087b passed everyday_cars and everyday_traffic in the active checkout. Both driver fits passed. Moving and parked overlap were zero with 16,000 bridge contact samples. The final runs logged no errors or warnings. Graphical checks used Xvfb and software OpenGL.

## Mini hatchback reflector

[Before and after](../verification/mini-reflector.jpg) with revised random and wireframe checks inset. The [round lamp reference](https://eurowagens.com/daytime-running-light-drl-led-right-renault-twingo-mk3-14-17/) informed the recessed metal surround. The old thin ring exposed an orange crescent beside the lens from above. The new faceted lip covers it and leaves room below centre for the [street indicator](../verification/mini-street.jpg). The flat central lens and prominent black housing still limit realism. Road ID 67 remains at a provisional 55.

Bob and Blender regenerated all ten cars. Only ID 67 changed in GLB form. Its 20 by 5 surround retains the previous triangle count and materials. The register is unchanged. Blender game checks passed for source and imported GLB with the existing seam and closed fitting warnings above. Godot NG 26443087b passed everyday_cars including the centre and four corner contact samples per indicator. Linux Compatibility captures used llvmpipe. No frame rate claim.
