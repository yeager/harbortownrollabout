# Midsummer pole foliage at the junction

At step 300 of the [junction drive](junction-tree-lod.md), the three anonymous meshes under the pole at (30, 0.03, 16) accounted for 54,846 visible and 54,846 shadow primitives. Hiding them for three renders and restoring for three returned the counters exactly to baseline. The [pole frame](../model-reviews/midsummer-frame.md) and flag are separate.

The new index buffer uses six triangles per distant leaf instead of sixteen. It keeps both sides of the raised midrib, the widest point and the outer shoulder. The frame, flowers, ties, twig stems, wind motion and material are unchanged. Godot selects the indices using projected error (0.032), with no new per-frame script or draw call.

## Verification

The full arrays matched the originals on all three meshes. The main spray drops from 41,736 to 16,716 triangles and the two wreaths from 6,540 and 6,570 to 2,540 and 2,570. The extra index buffers occupy 130,956 bytes combined.

![Original at left and candidate at right, crops at 6, 14, 20, 28 and 40 metres](midsummer-lod.png)

At 960 × 760 and 65° vertical field of view, 6 m and 14 m matched pixel for pixel. At 20, 28 and 40 m the leaf edges changed while the open wreath centres, outline, bindings and flag remained legible. The isolated visible and shadow submissions together dropped by 66,040 primitives at all three distances.

## Moving comparison

Follow the linked junction protocol on 2d5f4f65, replacing the tree bias toggle with swaps of the three foliage meshes on the existing animated nodes. Use one settling render per swap. The hidden donor stays in the scene for both variants. Each run compares 72 positions with matching speeds and positions. The second run reverses the order within each pair. The final script produced identical serialized mesh surfaces to the timed prototype.

| Order | Original mean ms | New mean ms | Original p95 ms | New p95 ms | Faster pairs | 95% interval for mean ms saved |
|---|---:|---:|---:|---:|---:|---:|
| AB BA BA AB | 160.93 | 155.36 | 186.26 | 186.84 | 45 | 1.97–9.76 |
| BA AB AB BA | 157.59 | 152.95 | 185.10 | 182.45 | 50 | 1.31–7.86 |

Both runs saved a median 66,040 primitives with zero median paired draw change. In both runs RGB matched at samples 0, 24 and 48. At 71 the differences fit inside a 5 × 6 pixel rectangle. The reciprocal mean frame times improved by 3.6% and 3.0% on this Linux software route. The p95 result was mixed. Hardware GPU, other routes and Windows remain unmeasured.
