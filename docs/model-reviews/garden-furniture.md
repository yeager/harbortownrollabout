# Western garden furniture

[Before and after](../verification/garden-furniture.jpg), with the original on the left. The gardens are original designs. References guided proportions, function and planting.

- **Reading garden 55/100**. The two rows and rain cap recall the [Little Free Library two-storey cabinet](https://shop.littlefreelibrary.org/collections/all-products/products/amish-two-story). The cabinet now clears the planting. Each book rests on its shelf. The open front lacks weather protection and the spines need more variation.
- **Herb garden initially 50/100**. The lower shelf follows the [Forest potting bench](https://www.forestgarden.co.uk/product/potting-bench/). The four legs now reach the lawn and the five pots touch the worktop. The original tops looked solid and lacked soil and seedlings.
- **Rain garden initially 50/100**. Compared with [RHS gravel planting](https://www.rhs.org.uk/plants/for-places/gravel-gardens), the repeated planting rows look too uniform. This is a dry landscape model without simulated drainage. Eight stones now rest on the ground. The cross path meets both adjacent sections without overlap.

The access test checks both feet on all 14 infill benches against the appropriate ground, deck or paving level. Twelve needed height corrections. It also checks each pot and stepping stone, fixture clearance, and overlapping paving including pairs with identical finishes. All 39 destinations and 28 path sections passed.

## Measurements

Godot NG 26443087b on Linux Compatibility, eight llvmpipe workers at 960 × 760 under Xvfb with fresh XDG paths. The isolated rain lot used the [pavilion comparison procedure](north-pavilion.md#local-measurements) against a68c51c4. A shared six-segment bloom with one intermediate ring replaces the leaf sphere on small flowers. Larger foliage remains unchanged. The lot fell from 11,784 to 9,224 triangles. Draw counts remained 33, 25 and 42. Mean frame times fell from 9.87 to 9.56, 13.31 to 13.16 and 12.60 to 12.08 ms. The revision was faster in 22 of 24 paired blocks.

In separate city launches with six settling and twelve timed frames, overview and close-up means in ms were 57.76 → 57.83 and 50.55 → 50.01 for reading, 66.81 → 62.17 and 42.63 → 49.69 for herbs, 38.93 → 37.84 and 41.21 → 41.17 for rain. The herb close-up needs a controlled follow-up. No citywide speedup established.

## Herb seedlings

[Original left and revision right](../verification/herb-pots.jpg). The [RHS basil guide](https://www.rhs.org.uk/herbs/basil/grow-your-own) informed the potted herb treatment. Five solid, wood-textured caps became clay pots with turned lips, soil recessed 23 mm, and stems with alternating pairs of leaves. The local geometry test checks each base on the worktop, soil height, stem contact and foliage above the rim. Bench and pergola boards now use box UVs for detail. The broad oval leaves still lack veins and the five plants have the same leaf count. Provisional **55/100**.

A temporary paused-city comparison used the Linux setup above. Three ABBA rounds per view, four settling and twelve timed frames per block. The camera looked at local (−1.3, 1.25, −2.5) from offsets (3, .1, 3), (1.4, .51, 1.12) and (.96, .25, 1.3). The last view used midnight lighting. An initial run had mismatched paving shadows and was discarded. After matching the shadow settings, a68c51c4 → b177b8f1 took 38.90 → 38.78 ms in the original close-up and 36.45 → 37.61 ms at the closer angle. The earlier 7 ms slowdown did not repeat.

Comparing b177b8f1 with the planted version, mean frame times changed from 39.13 → 38.60, 35.07 → 34.49 and 41.40 → 40.80 ms. Draws changed from 405 → 405, 542 → 544 and 343 → 344. These small differences cover static software-rendered views only.

## Rain garden sedges

[Original left and revision right](../verification/rain-sedge.jpg). Following the RHS gravel planting reference above, the two stone beds now hold 72 irregularly spaced clumps directly in the gravel. Golden seed heads, tapered blades and shaded roots replace repeated balls in timber boxes. Detail and reference fit rise to 55, setting a provisional 55/100. The repeated blade profile and lack of a visible water inlet remain limitations.

The plant batch uses vertex colors for blades and seed heads. Gravel detail uses the box atlas with 1.5 repeats per metre on top. Godot NG 26443087b passed city_infill_access including plant bounds, triangle budget, 39 destinations, 28 paths and four trees.

Linux Compatibility, 960 × 760, eight llvmpipe workers against ec9d3dd2. With shadows, the isolated lot went from 9,224 to 7,864 triangles. Four ABBA passes per view with five settling and 24 timed frames per block gave the following means.

| View | Draws before → after | ms before → after |
| --- | ---: | ---: |
| Overview | 43 → 33 | 10.95 → 9.74 |
| Close | 20 → 16 | 19.91 → 14.21 |
| Dim | 44 → 33 | 11.68 → 9.78 |

City comparison used three ABBA passes, four settling and twelve timed frames per block. The first planting version with triplanar gravel regressed in both city views. Final overview averaged 54.22 → 50.66 ms and close-up 57.74 → 58.98 ms. City timings varied considerably. The isolated gains do not establish citywide or Windows performance.

## Folded basil leaves

[Original left and revised right](../verification/basil-leaves.jpg). The [basil seedling reference](https://www.gardeninginsteps.com/article/when-to-start-basil-seeds-indoors-in-5-simple-steps) and RHS guide above informed the opposite pairs and narrowing upper growth. Each folded blade arches along its midrib and dips at the tip. Five seedlings now carry four, six, four, eight and six leaves. The access test checks contact between every leaf and its stem, pot placement and soil height.

Godot NG 26443087b reports 36 submitted triangles per original sphere and 12 per folded leaf. Total leaf triangles fell from 1,080 to 336. The thin blades share a two-sided material separate from the closed planter shapes. This adds three scene draws per tested view.

The paused Linux Compatibility comparison against 9c98f9b3 used llvmpipe at 960 × 760. Three ABBA rounds per view, four settling and twelve measured frames per block. The camera aimed at local (−.36, 1.27, −2.2) from offsets (3, .1, 3), (.38, .31, .76) and (.1, .18, .52). The third view used midnight lighting.

Mean frame times changed from 67.73 to 69.55 ms, 71.78 to 72.84 ms and 76.84 to 76.08 ms. Both daylight views slowed slightly. No FPS gain established. Revised herb garden score 60/100. Shape 65, detail 65, color 65, material 60, likeness 60 and integration 65. The large planter foliage remains simplified and the blades lack secondary veins.

## Glazed book cabinet

[Original left and revision right](../verification/reading-cabinet.jpg). The [Exchange book stop](https://www.theexchangeerith.com/news/little-book-stop-with-a-big-purpose) informed the framed clear door and visible hardware. The old books extended 55 mm past the shelf and 5 mm into the back. A thinner back and staggered spines now leave at least 72 mm between labels and glass. The door is static. The two rows still repeat cover colors and the labels have no text. Revised reading garden score 60/100. Shape 65, detail 65, color 65, material 60, likeness 60 and integration 65.

The initial close-up slowed with solid label boxes. Flat labels and mesh UV detail on the wood, trim, steel and cap brought the revised lot from 1,718 to 1,558 triangles versus 1,440 originally. Glass adds one draw. The Linux software setup above compared 9e7fe7fd and the revision at local (−.65, 1.22, −1.92) from offsets (.1, .12, 1.45), (1.5, .4, 1.45) and (−1, .4, 3) with dim lighting in the last view. Each view used four alternating ABBA rounds of five settling and 24 timed frames per block.

The first run averaged 24.77 → 22.90, 24.09 → 21.26 and 17.18 → 13.92 ms. Its startup overlapped a preliminary test. A separate reverse-order run averaged 19.36 → 18.47, 16.27 → 14.25 and 15.57 → 12.91 ms. This comparison covers only the isolated lot, without terrain or neighboring buildings.

## Tapered sedge spikes

[Before left and after right](../verification/rain-spikes.jpg). The [Burke Herbarium Carex stipata photographs](https://burkeherbarium.org/imagecollection/taxon.php?Taxon=Carex+stipata) informed the narrow blades and tapered seed clusters. The two beds now mix three blade profiles without moving roots. The 72 seed heads lean outward and transition from brown bases to straw tips. Provisional rain garden score 60/100. Shape 65, detail 60, color 65, material 60, likeness 60 and integration 65. The blade bends remain angular and the gravel bed still lacks a visible inlet.

The new spikes use eight triangles each instead of twenty. The sedge batch fell from 4,464 to 3,600 triangles and the isolated lot from 7,864 to 7,000. Linux Godot NG 26443087b Compatibility with eight llvmpipe workers at 960 × 760 compared 498bbe63 against the revision. Camera offsets from local (4.4, .74, −1) were (2, 2, 4), (−.6, .47, 1.45) and (−2, .4, 8). All views used ambient fill and directional shadows with dimmer direct light in the third. Four ABBA rounds per view, five settling frames and 24 timed frames per block. The isolated test excludes city terrain and paths.

Mean frame times in ms changed from 27.07 to 26.45, 32.07 to 30.64 and 11.70 to 11.14. Startup overlapped the preceding prototype test. A separate BAAB run gave 38.85 to 38.14, 48.24 to 46.15 and 18.42 to 18.39. Both close-ups improved by about 4%. The dim result was inconclusive. All views retained 31 draws. The city access test passed for 39 destinations and 28 paths.
