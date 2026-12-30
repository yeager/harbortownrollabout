# Carrier headlamp shadows

Rejected trial on the pump truck. The four reflectors, seats and projectors received lighting without separate shadow passes. The gaskets and bezels still cast shadows. No mesh or light was removed.

[Original left and revised right](../verification/carrier-optic-shadows.jpg). One isolated pump truck on pinned Godot NG 26443087b, Linux Compatibility, 900 × 720, eight llvmpipe workers. A directional light with shadows at −38° pitch and 155° yaw lit the front. Toggle only the twelve casting flags in ABBA BAAB order. Each static block settled for four frames and timed eight. Pixel counts compare raw RGB captures using maximum absolute channel difference above 16.

| View | Draws | Mean ms | Changed pixels above threshold |
| --- | --- | --- | --- |
| Lamp | 420 → 408 | 48.86 → 47.30 | 9 |
| Front corner | 424 → 412 | 53.64 → 57.96 | 0 |
| Front quarter | 577 → 559 | 45.39 → 45.96 | 3 |
| Rear quarter | 422 → 410 | 37.33 → 38.97 | 0 |

The closest view shows subtle shading changes around the optics. The rear view matched exactly. Different sun angles can change the result.

The moving test followed a 12 m radius arc in front of the truck with the camera 5 m high. Each of eight blocks settled for ten frames and measured 96. ABBA BAAB averaged 46.28 → 45.48 ms. Reversing the path and order gave 45.24 → 48.57 ms. The result did not justify the shading changes. The container truck builds its own optics separately.

## Grouping fixed parts

Keep the shadows. Combine only the gaskets, reflectors and optic seats with the existing fixed cabin assembly on marking, vacuum, timber, pump and bucket trucks. Leave the projectors, transparent covers and indicators separate for the lighting controls.

[Same four views with the original on the left](../verification/carrier-optic-group.jpg). Switch between the two assembled pump trucks using the previous camera and light settings. Both have 91,294 layer-enabled triangles. Small differences in edges and shading remain.

| View | Draws | Mean ms | Changed pixels above threshold |
| --- | --- | --- | --- |
| Lamp | 420 → 413 | 48.49 → 56.85 | 0 |
| Front corner | 424 → 415 | 49.64 → 46.88 | 71 |
| Front quarter | 577 → 560 | 42.74 → 44.17 | 55 |
| Rear quarter | 422 → 408 | 34.81 → 37.98 | 1 |

The lighting test checks that ten fixed components per affected truck leave the individual render layers. It also checks the four active projectors, dipped beam origins, high beam restoration, indicators and roof beacons on all six models including the container truck.

The same moving arc averaged 50.89 → 48.23 ms and 45.76 → 45.41 ms in reverse order and direction. Retained for fewer draw calls. Run variation and slower static views preclude a general FPS claim. Cab fit, native LOD reuse, lighting and cold versus cached assembly checks passed. Windows and hardware rendering remain untested.
