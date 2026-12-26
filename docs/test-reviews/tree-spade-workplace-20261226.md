# Tree-spade workplace

The tree-spade truck starts at a dedicated plot. Reverse the rear carrier around a marked tree, stop and press E to dig. Drive to that tree's marked planting hole, stop and press E to plant. Controller users can press A. The blades and stabilizers move during the operation. Completing all three trees awards points once.

## Verification

- Bob 1.2 generated the rounded cab roof. Reference links and rebuild instructions are in the [model review](../model-reviews/tree-spade-20261226.md).
- The focused job regression checks selection, digging, reverse driving, planting, one-time rewards, carried-tree restoration and reset.
- The workplace selection and fresh-process resume regressions cover the new activity alongside existing sites.
- AMD OpenGL close and overview renders were inspected. An initial site overlapped existing scenery and was moved before verification. The menu image is cropped from the final in-game render.
- Localization checks cover all six translated catalogs.

Comparative city frame cost and Windows performance remain unmeasured.
