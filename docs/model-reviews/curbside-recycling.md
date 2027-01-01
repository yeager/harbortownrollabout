# Curbside recycling bins

[In-game comparison](../verification/curbside-recycling.jpg). Left is the original model and right is the first printed-label revision. The rows show both villa street approaches, front, rear quarter and night. Both columns use the same camera transforms, time of day and vehicle positions in each row.

[Swedish sorting signs](https://www.happyprint.se/images/zoom/miljoskyltar_standard-43424.jpg) informed the light silhouettes on colored fields. The [mobile recycling set](https://www.topbins.com.my/images/uploads/product/202/MF_240l-mobile-garbage-recycle-bin-2-wheel-3-in-1-cw-turbo-lid.jpg) illustrates how grouped bins are distinguished at a distance. The game retains the blue, ochre and green waste streams and familiar tub, bottle and paper shapes. These are original text-free drawings. The [hinged cover](../test-reviews/refuse-lid-20261220.md) and [molded rim](../test-reviews/refuse-rim.md) have separate geometry reviews.

## Whole-bin assessment

| Axis | Original | Revised | Evidence and remaining work |
| --- | ---: | ---: | --- |
| Shape | 60 | 60 | The cover has a usable grip and a curved rim. The body still has straight sides and square corners. |
| Detail | 60 | 65 | A folded page, bottle highlight and tapered tub replace stepped boxes. The two wheels have tread and hubs. |
| Color | 65 | 70 | The high-contrast shapes stay distinct on the shaded side and at night. |
| Material | 55 | 60 | The former paper mark protruded 30 mm from the wall. The new label reads as print. The plastic still lacks fine surface variation. |
| Design fidelity | 55 | 60 | The new signs have a consistent border and silhouettes. Repeating the same print on four faces favors gameplay. |
| Integration | 70 | 75 | The graphics follow each movable bin. The test covers all four faces and every pickup, including a save during a lift. |

The weakest axis rises from 55 to 60. The two route bins and twelve villa bins share one eight-triangle mesh. Each has one opaque material selected by waste stream. Mipmaps filter the icons at a distance. Only the bin casts a shadow. The villa labels alone used to take 240 boxes or 2,880 triangles. They now take 96 triangles.

## Verification

Godot NG 26443087b and 28e967b39 on Linux. The refuse route test checks texture selection, orientation, winding, area and placement, recovers an interrupted lift and completes the collection route. The bin audio test checks stream-specific sounds. The road rebound test checks that a hit moves the bin without stopping the vehicle and that it lands at ground height.

On the integrated AMD Radeon, run the Compatibility renderer at 960 × 760 with seed 74 and a 95 m far plane. Freeze the city after startup, hide the HUD and alternate the old geometry and the new labels under the same bin roots. For each street direction, start with a warm-up pair and then use ABBA BAAB, reversed in the second process. Each block settles for eight frames and measures 24 with a repeating 0.32 m camera movement. Values below are medians of four block means per condition. A is original and B is revised.

The longer runs repeat ABBA BAAB BAAB ABBA twice with 48 measured frames per block and 16 blocks per condition after warm-up. The longer pinned run overlapped a local build. Compare A and B within each run. [Block measurements](../test-reviews/curbside-recycling.csv) include the two warm-up blocks per direction.

| Run | Godot NG | East ms A → B | West ms A → B | East draws A → B | West draws A → B |
| --- | --- | ---: | ---: | ---: | ---: |
| binAB | 26443087b | 13.20 → 13.22 | 15.77 → 14.69 | 2630 → 2223 | 3473 → 3100 |
| binBA | 26443087b | 12.23 → 13.00 | 14.24 → 13.14 | 2631 → 2222 | 3476 → 3097 |
| binLong | 26443087b | 14.03 → 13.66 | 14.94 → 14.81 | 2631 → 2222 | 3475 → 3098 |
| binLatest | 28e967b39 | 13.70 → 13.58 | 13.76 → 13.77 | 2631 → 2222 | 3475 → 3098 |

Both approaches consistently save about 370–410 draw calls per frame. Median frame times on the latest build changed by less than 1% in either direction. The two street views matched the pinned build pixel for pixel for each label type. These local Linux results do not establish a general frame rate improvement or Windows performance.

## Tapered shell and wheel clearance

[Before and after](../verification/curbside-tub.jpg), original left, revision right. The [yellow two-wheel bin](https://www.tandmore.de/virtual_image.php?img=1173472_67cebed6e1b2e.jpg&w=500) informed the narrowing body and the exposed rear wheels. The [open bin](https://stowers.co.nz/product/240l-wheelie-bin-base-kit-dark-green/) informed the mouth. The game keeps its existing rim, lid and lifting lip. The dimensions below are game measurements.

Build with Bob 1.3.1 and Blender 5.3.1 using `blender -b --factory-startup --python-exit-code 1 -P tools/build_refuse_tub.py`. The [loft](../../tools/refuse_tub.bob) replaces the four walls, two internal wheel housings and base. Each shell adds 200 triangles at full detail and removes six mesh instances. A single MultiMesh per bin groups the 15 fixed fittings, saving another 14 instances. The 14 bins share one imported mesh and three plastic finishes with grain normals and roughness. The Blender source and reimported OBJ both had 144 vertices, 426 edges, 284 triangles, consistent winding and no open or non-manifold edges. Positions matched to five decimal places in metres.

The shoulder rises above the 210 mm tyre crown before flaring to the rim. The shell clears the inside of each tyre by 3 mm at the widest point. Front pads and axle supports move inboard. The sloped panels preserve 3 mm of horizontal print clearance. The side labels are 430 mm wide because the bottom corners of 440 mm prints crossed onto the rounded edges. The front and rear prints retain their original width.

| Axis | Previous | Revised | Reason |
| --- | ---: | ---: | --- |
| Shape | 60 | 75 | The lower body now fits between the wheels and the corners turn gradually. |
| Detail | 65 | 70 | The rear ribs follow the wall and the floor stiffeners fit inside the shell. Feet are still square. |
| Color | 70 | 70 | The three stream colors remain legible under both light levels. |
| Material | 60 | 65 | The polymer has fine surface variation. The axle looks too bright and the feet lack wear. |
| Design fidelity | 60 | 70 | The taper and wheel recess read more like the reference. The oversized graphics still favor readability. |
| Integration | 75 | 75 | The pickup geometry keeps the existing hinge and truck interface. |

The lowest axis moves from 60 to 65. The rating is a visual estimate.

### Geometry and timing checks

The tyre helper extends each endpoint by 3 mm. The route test reads the resulting mesh bounds and casts rays into the imported shell, including both lower corners, the floor and every print vertex. The lid and all sixteen comb teeth are checked against the entire tub envelope during lifting and lowering. The headless renderer returns identity transforms for MultiMesh parts. A separate Compatibility run checked both pad transforms on the GPU renderer. Each pad is 12 mm thick and centered 6 mm above the pavement.

Linux, integrated AMD Radeon, Godot NG 28e967b39, 960 × 760 Compatibility on a private Weston display. Early full-city timing attempts stopped at the 4 GiB available memory reserve. The measurements below isolate the bin assembly code on level ground with the same four groups of three villa bins and a directional light rotated (−44, −36, 0) degrees. The baseline uses the box walls and existing prints at b4235c26. The alternative uses the tapered tub and grouped fittings. The lid, wheels and hinge tubes are common to both.

Use a 55° field of view and 95 m far plane. Relative to the first villa’s middle bin at 0.52 m above ground, look from (−6, 2.1, 3.8) towards (10, 0, 0), then from (60, 2, 3) towards (46, 0, 0). Move 8 cm per frame along X and back in an eight-frame cycle. Allow eight settling frames. Discard a warm-up pair and compare eight pairs of 48 frames in alternating order. Repeat with the order inverted. All 16 source and revised captures matched their counterparts from the other run pixel for pixel.

| Approach | Draw calls per frame | Paired median wall time change | Reverse order |
| --- | ---: | ---: | ---: |
| East | 1,357 → 708 | +36.2% | −7.8% |
| West | 982 → 519 | −17.6% | −28.8% |

Draw calls fell 47–48% in isolation. Primitive counts rose 11–13%. Only the west approach consistently improved in wall time. The east results varied under concurrent workstation load. No overall FPS or Windows claim follows from this test.

The full-city refuse route passed on Linux with both the pinned 26443087b build and local 28e967b39 build. Both restored an interrupted lift, collected all twelve villa bins and completed collection, unloading and payment. The local build also passed bin_audio for all three streams and road_rebound for impacts, continued movement and protection of people and riders.

### Full city follow-up

Both orders subsequently completed with the same memory reserve. [Five street views](../verification/curbside-tub-street.jpg) show the original on the left and the updated bins on the right. All 16 captured frames matched their corresponding reverse-order frames pixel for pixel. Each approach used eight pairs of 48-frame movements after warm-up.

| Approach | Median paired draw reduction, both orders | Median wall time change, first order | Reverse order |
|---|---:|---:|---:|
| East | 18.88%, 18.91% | −7.73% | +3.70% |
| West | 12.46%, 12.44% | −10.34% | +0.85% |

The full city submitted about 1% more primitives. The wall time changes reversed sign, so these runs establish a draw call reduction only.
