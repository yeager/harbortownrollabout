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
