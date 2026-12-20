# Lotten galvanised fittings spatial-cell trial, AMD Linux

A clean `git archive` of game main `8c26a61a` with pinned Godot NG `a1e61e917` was tested in `~/.cache/harbortown-lotten-cells/`. The active game and engine files were untouched. The published one-mesh batch already saves 0.45–0.48 ms paired median in a ferry-visible warm ABBA, but raises drawn primitives because its bounding box covers many small fittings. This trial asked whether four longitudinal mesh cells would recover culling.

A cache-only variant of `tools/build_lotten_batch.gd` assigned each of the same 296 Galvanised fittings meshes to one of four ferry-local Z cells, preserving the material, transforms, UVs and shadow setting. Cell triangle counts were 4,448 / 23,468 / 15,748 / 4,448, summing to the original 48,112. The isolated `ferry_passenger` scenario exited 0.

The same 120-frame ferry-following bakery route was run once with the published one-mesh batch and once with the four-cell variant under X11/OpenGL Compatibility, safe render thread, X3D affinity and matching graphics settings. Both runs exited 0. Median draw calls were **1,459** for one mesh and **1,465** for four cells. Drawn primitives were **270,252 in both** at the sampled frames. End images differed in only **7 of 576,000 pixels**. The seeded shader cache changed in both runs, so their frame times are not comparable FPS evidence.

The four cells add submissions without reducing the observed primitive count. Their part geometry still spans overlapping cell bounds in this view. A warm ABBA or product change is not justified by this result. Two- and eight-cell variants were not run after the four-cell counter showed no culling recovery; another layout would need an AABB analysis that predicts a primitive reduction before GPU measurement. The published batch and engine pin remain unchanged. Linux results do not establish Windows performance.

Private evidence: `~/.cache/harbortown-lotten-cells/{build-z.log,ferry_passenger.log,short-series.log,short/c0,short/c1}` and cache-only scripts in its `project/` directory.
