# Curbside recycling bins

[In-game comparison](../verification/curbside-recycling.jpg). Left is the original model and right is the current one. The rows show both villa street approaches, front, rear quarter and night. Both columns use the same camera transforms, time of day and vehicle positions in each row.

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
