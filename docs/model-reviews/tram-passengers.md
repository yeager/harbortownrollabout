# Tram passengers and platform edges

## Seated passengers

![Original on the left and revised on the right](../verification/tram-lap.jpg)

The [A35 interior](https://commons.wikimedia.org/wiki/File%3ATv%C3%A4rbanan_2013a.JPG) informs seat spacing and sight lines. The resting posture is an original choice. Previously both hands hung past the knees. Both elbows now bend and the fingers rest on the trousers. In-game fit improves from an estimated 50 to 70. The provisional overall score is 60/100. All riders still share one pose, with smooth fabric, simplified faces and static fingers.

Rebuild with `blender -b --factory-startup --python-exit-code 1 -P tools/build_tram_sleeve.py`. Blender and Bob verified a closed sleeve with 890 vertices and 1,776 triangles, down from 4,480 triangles per arm. Godot generates distance levels. Each rider shares the mesh and mirrors one sleeve. A triangle check in Blender on one assembled rider found contact at both cuffs and thighs, with about 1 mm of sampled finger penetration. The existing hand geometry showed a small self-intersection and eight unmatched edges after welding the runtime export at 1 µm. This check cannot establish whether the edges originated in the source or export.

The full-length startup test checks all 36 hand poses against the trouser meshes. Passenger and street tests cover 63 free and nine occupied seats per tram, boarding, saved seats, 20 route poses and all four stops.

## Platform warning strips

![Two rows of studs beside the tram](../verification/tram-strip.png)

Compare the exposed tops on [Wausau Tile's truncated domes](https://wausautile.com/Products/Truncated-Dome-ADA-Pavers.cfm). This is a shape reference only. The strip remains low contrast with no surface wear, provisionally 60/100. Each base sits 0.5 mm inside the strip. Omitting eight hidden triangles per stud saves 8,064 source triangles per stop across two strips of 504 studs. Six views matched pixel for pixel when changing only the caps. Reducing passenger detail globally changed 25,121 pixels in a close view and was discarded.

## Paired rendering checks

Linux Godot NG 26443087b, Compatibility, llvmpipe under Xvfb, 960 × 760, paused day, seed 74, 52° field of view and 18 m far plane. Switch both sleeves and caps together. Each block settled for four frames and timed five. Values are median milliseconds per frame over four blocks per version, old → new. Run one used ABBA BAAB and run two reversed the order.

| Camera | Run one | Run two | Rendered primitives |
| --- | ---: | ---: | ---: |
| Västra torget bench | 235.13 → 214.62 | 180.92 → 178.80 | 401625 → 392865 |
| Right | 190.79 → 177.76 | 140.10 → 141.27 | 196909 → 195053 |
| Left | 142.43 → 138.18 | 143.17 → 143.88 | 208779 → 208905 |
| Chest | 131.48 → 124.19 | 133.30 → 134.25 | 167724 → 171688 |
| Rows | 135.01 → 135.65 | 145.21 → 143.75 | 246728 → 244408 |
| Hands | 196.52 → 203.42 | 175.00 → 168.99 | 301107 → 290047 |
| Strip | 155.50 → 156.52 | 119.92 → 117.49 | 355933 → 342067 |

Only the bench view improved in both orders. The chest view added four draws and the strip saved five. Concurrent test activity and software rendering limit interpretation. These results establish neither city-wide FPS improvements nor Windows performance.
