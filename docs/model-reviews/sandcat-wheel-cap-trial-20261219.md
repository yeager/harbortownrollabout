# SandCat inboard wheel-bolt cap trial — 2026-12-19

[Feber's 2009 Swedish police SandCat photographs](https://feber.se/bil/polisens-sandcat/153852/) and [Albin Olsson's Göteborg photograph](https://commons.wikimedia.org/wiki/File:Sandcat_Polisen_G%C3%B6teborg_2009-06-24_1.jpg) remain the exterior references for the playable development model. The candidate changed only the interior end face of each of the ten bolts around each wheel rim; that face lies behind the rim surface. This was an isolated Blender 5.3.1 build in cache. The active generator, editable source and GLB were not replaced.

The candidate GLB has 73,274 indexed triangles versus 73,514 in the active GLB, exactly 60 fewer per wheel and 240 fewer overall. All other imported mesh triangle counts match. Pinned Godot NG a1e61e917 imported both assets in a detached local checkout; the `sandcat_model` scenario passed graphically with both. Front and rear review images at 1874 × 972 were pixel-identical before and after, and the candidate front view was inspected.

The generator's mandatory Blender Asset QA gate rejected both the unchanged source and the candidate source with the **same 40 errors** for detached instrument pieces in `Sandcat_fixed_02`, `_03` and `_04`. Those errors are unrelated to the wheel caps but are still unresolved. The candidate was therefore not published. Resolve the merged instrument geometry or its QA representation, then rerun source and imported-asset QA plus playable driving and city views before considering this optimization. No FPS gain is claimed. Linux images do not verify Windows behavior.

Private build, import, QA and image evidence: `~/.cache/harbortown-sandcat-bolt-candidate/`. The detached checkout was removed after comparison.
