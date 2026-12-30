# East quay mooring buoys

[Six in-game views](../verification/buoy-loops.jpg) show the same splice from both sides, above and along the eye, followed by two wider views. The metal eye swivels toward the bow cleat. The rope pivots about the centre of the eye so the bend travels around the steel as the boat pitches. Each of the seven assemblies uses the same 640-triangle rope and 864-triangle eye meshes.

The [New England Ropes pendant photograph](https://www.boatid.com/new-england-ropes/3-4-d-x-12-l-polyester-nylon-3-strand-mooring-line-mpn-539k62400012.html) informed the long paired legs and tapered splice. The [manufacturer's example](https://www.neropes.com/product/3-strand-mooring-pendants/) uses a metal thimble at the buoy. This game depicts a soft eye threaded directly through the ring as requested. The braid is shaded and the throat still has a visible seam. The buoy shell and red finish are clean and uniform. Provisional 65/100 for the complete assembly.

## Motion and geometry

Bob reported two closed loops with 1,504 triangles and no boundary or non-manifold edges in the runtime triangle buffers. Blender checked the two meshes after merging seams within one micrometre. Each had zero self-intersections. The first fixed-side attachment clipped during pitch. The final concentric pivot had no rope–ring intersections in 121 poses at one-degree intervals from −60° through +60°.

Six 58-second ferry cycles at 60 Hz reached 23.84° of absolute pitch. The old splice origin drifted up to 1.45 mm in buoy space. The new origin stayed at the eye centre and the largest measured gap at the bow cleat was under 0.011 mm. The passenger scenario checks that each rope crosses the eye plane once inside the hole and once outside the metal. It also checks the standing line endpoints at 58 wave poses.

## Wake bounds

The CPU and shader use the same rectangle to skip water outside the wake. Each directional packet now covers the sternward span and the outer five band widths on both sides. The inverse projection accounts for non-unit courses. Circular waves retain their previous radius.

On pinned NG 26443087b under Linux, the surface scenario matched 343,220 samples. Extra probes check the four cardinal headings and both outer wings through a twelve-packet turn. For the live ferry, reset the motion replay, then step 3,480 frames at 60 Hz. The number of queries entering the packet loop fell from 29,183 to 18,682. The ferry, launches, moored boats, buoys and lines produced the same transform digest across both sets of 17 runs with the revised rig.

[Four water views](../verification/stern-bounds.jpg) compare the old and new wake bounds on the same paused scene before the rope revision. RGB matched in both orders at 960 × 760 with Compatibility and llvmpipe. These are median block times in milliseconds per frame, old → new. Each block used four settling frames followed by 12 or 18 measured frames. The second pass reversed the order.

| Ferry clock | 12 frames | 18 frames |
|---|---:|---:|
| 17 s | 82.64 → 92.71 | 106.22 → 103.10 |
| 24 s | 129.44 → 130.59 | 134.40 → 138.34 |
| 46 s | 115.38 → 124.54 | 153.89 → 144.25 |
| 49 s with a turning launch wake | 160.60 → 139.68 | 155.05 → 152.82 |

With no other game tests running, median CPU time per mooring update fell from 94.35 to 91.84 microseconds in ABBA BAAB order and from 95.66 to 90.61 in reverse order. Each block covered a full cycle after a separate validation pass. Concurrent game tests produced mixed results (117.96 → 130.05 and 116.54 → 114.27 microseconds). Rendered frame times were mixed too, including a slowdown at 24 seconds in both orders. These measurements establish no overall FPS or Windows gain.
