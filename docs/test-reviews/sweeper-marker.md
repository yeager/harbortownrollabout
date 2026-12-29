# Clear leaf pickup marker

[Four in-game views](../verification/sweeper-marker.jpg) compare 5817d931 on the left with the new marker on the right. The luminous 32 cm wide, 1.1 m high beacon covered the leaf pile and cast a shadow across the pickup area. The sweeper now uses just the existing ground ring and translated label. Other vehicles retain the beacon. The shared arrival ring keeps 64 divisions around its circumference and uses eight instead of 32 around its thin tube. Its inner and outer radii and gameplay checks are unchanged.

Pinned Godot NG 26443087b on Linux Compatibility, llvmpipe with eight workers, 960 × 760. Paused daylight views at 39° with a 40 m far plane showed two fewer draws and 3,096 fewer submitted primitives each. The ring accounts for 3,072 of these. The sweeper scenario passed both patrol lanes, twelve piles, checkpoint and single reward. Swedish, French and English captions, phone and playback passed. The marking truck retained its beacon through the crosswalk, centerline and divider tasks.

[Isolated ring crops](../verification/mission-ring.png) show original and revised at three scales. Each timing block settled six frames and then moved the camera through a one-radian arc over 48 frames. The camera height was half the horizontal radius. A uses the original tube and B the revision. Values are mean milliseconds per rendered frame in an otherwise empty viewport.

| Ring scale X/Z | Camera radius | ABBA BAAB A → B | BAAB ABBA A → B | Changed pixels in final frame |
|---|---:|---:|---:|---:|
| 0.65 / 0.65 | 1.6 m | 1.191 → 0.978 | 1.134 → 0.888 | 165 |
| 1 / 1.4 | 4 m | 1.165 → 0.879 | 0.973 → 0.784 | 112 |
| 4 / 4 | 9 m | 1.260 → 1.061 | 1.071 → 0.787 | 35 |

The edge pixels differ slightly. The thin rear edge can alias in both versions. These timings isolate the marker and cannot establish city FPS or Windows performance.
