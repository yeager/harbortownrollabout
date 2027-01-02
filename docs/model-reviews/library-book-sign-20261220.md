# Main library book sign · 20 December 2026

The [Sigo double-sided library sign](https://sigosigns.com/library-projecting-sign-double-sided-si-7667) suggested a light symbol against blue, perpendicular to the wall. The [open book illustration](https://commons.wikimedia.org/wiki/File:Open_book_nae_02.svg) and [existing return slot](library-return-20261219.md) informed the two curved page blocks and central crease. The new sign uses a shaped navy cover, pale luminous pages and a vermilion bookmark, with a braced arm fixed to the brick pier. No text or external artwork is embedded.

## Rebuild and checks

Run from the project root with [Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) on PATH and Blender 5.3.1.

~~~sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_library_book_sign.py
~~~

[Bob source](../../tools/library_book_sign.pipe) builds nine closed solids. The joined mesh has 316 triangles and three materials. Blender game QA passed for the source and GLB reimport with no floating parts, overlapping UVs or coplanar faces. Both report a low point 0.36 m below the origin because the origin is on the wall at book height. Reimport also reports 276 duplicate vertices along split seams. The source has none. Four angles were inspected in solid and wireframe views.

The 1.16 m book hangs 3.28 m above the base of the library, projecting over the sidewalk. The bracket extends 1.62 m from the wall. Only the main library receives the sign, with a 48 m visibility range and 4 m margin. The pages use constant emission without an additional light. Godot NG a1e61e917 passed street_addresses, including wall contact, height and address clearance, and building_occlusion.

The Radeon X11 close-up showed the bracket on the brick pier. The [midnight view](../verification/library-book-sign-20261220.png) showed both pale pages above the address. A tree and a street sign obstructed two more distant approaches. Two closer sidewalk views in llvmpipe showed the book and bookmark from opposite sides. The pinned editor logged two 349524-byte GL texture leaks at llvmpipe shutdown after saving those views. The Radeon run had no such messages.

## Opal page lighting

[Before and after, both directions in daylight and at midnight](../verification/library-opal.jpg). The [Lito book light](https://kanademono.design/products/dsl-125) informed the variation between the crease and the open leaves. The existing double-sided sign and book illustration references above informed the silhouette. No external artwork was added.

The first version rendered too gold under Compatibility. The final shader reads the imported opal and emission colors as source colors. It shades the fold and outside curl with a brighter centre on each leaf. The two lower edges follow the page contour and fade as their spacing approaches the pixel scale. The effect is shading on a raised acrylic surface. Individual leaves still lack physical depth. The navy bracket and bookmark retain their imported materials.

The assembled sign now scores S75 D65 C75 M60 L60 I70, minimum 60. Material rises from 55 for the visible crease and readable edges. The custom book shape remains a loose interpretation of the flat library blade reference. The overall building ratings are unchanged.

All seven libraries share one page material and one steel return material. The latter previously used seven separate instances. The library approach test verifies shared instances, imported colors, original surrounding materials and placement at all seven sites. The street address scenario also checks clearance from address plaques. All 244 GLB cache records matched across test and active workspaces.

Godot NG 26443087b on Linux Compatibility with llvmpipe, 960 × 760, paused city. The core sign alternated original/revised/revised/original with five settling and ten measured frames per block. Mean block times in ms for close and oblique views were 113.28 → 112.09 and 106.82 → 114.70 by day, 126.05 → 117.49 and 114.13 → 100.31 at midnight. Draw counts remained 154, 144, 169 and 171 respectively. Timing varied substantially and the daylight oblique view was slower. No FPS gain is established.

## Printed pages

[Both sides at noon and midnight, previous sign on the left](../verification/library-ink.jpg). The [open book with text](https://lucide.dev/icons/book-open-text) suggested short, curved marks with rounded ends. [Translucent sign film](https://www.3m.com/3M/en_XW/p/d/b00045818/) informed the satin surface. These are original procedural marks. The film colour and transmission are estimates.

The seven signs use one shared page shader. Four strokes follow each leaf. Two end early to leave the red bookmark clear and the last row is shorter. Ink raises roughness by 0.22 and passes 23% of the original emission at full coverage. Stroke coverage fades with pixel footprint. The original 316 triangles, three surfaces, lights and visibility ranges are unchanged.

The first 24 mm strokes looked heavy. A second trial inverted the coverage mask and was discarded. Final 19 mm strokes passed a connected component check on the 960 × 760 frames. Count regions over 100 pixels where the original minimum channel exceeds 95 and the RGB mean falls by over 65. All eight close comparisons had eight regions. Minimum distance to the red ribbon was 13 and 8.6 pixels from the two viewpoints, day and night.

Linux Radeon Compatibility, Godot NG 26443087b, paused city, seed 74, 52° camera, 55 m far plane. Swap all seven page materials in ABBA BAAB order and its reverse. Each block settled for eight frames and measured 24 moving frames. Median block means in milliseconds follow. The first launch exceeded the 135 s timeout on shutdown after writing all 40 blocks and 16 screenshots. No consistent frame rate improvement is established.

| View | Original / printed | Reverse order, original / printed |
| --- | ---: | ---: |
| Noon 1.4 m | 14.272 / 14.300 | 14.126 / 12.938 |
| Noon 4.5 m | 14.588 / 14.131 | 13.192 / 13.342 |
| Noon 12.2 m | 18.880 / 18.918 | 18.759 / 18.852 |
| Midnight 1.4 m | 20.744 / 20.687 | 21.225 / 21.216 |

Provisional **65/100** for the projecting sign. Shape 75, detail 70, colour 75, material 65, reference fidelity 65 and game fit 70. The printed and bare regions now have different finishes and the symbol reads from either side. The bracket lacks visible fasteners, the leaves have no separate thickness and tree cover still limits the long approach.
