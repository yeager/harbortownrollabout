# Traffic moped rider geometry

Keep the original geometry. A reduced palm and forearm produced dark flecks at the cuff in the 1.4 m view. Both use a 52 mm radius and their independently sampled surfaces meet along the wrist. A future revision should fit a distinct cuff and hand around the grip and verify the joint while steering.

![Original wrist at left, reduced mesh at right](traffic-moped-wrist.png)

The three-quarter view used a 65° vertical field of view, looking at a point 0.95 m above the rider origin from the normalized local direction (0.9, 0.2, −0.55). Compared at 960 × 760, the two versions differed at 39,833, 7,473, 1,365, 310 and 69 pixels at 1.4, 2.5, 5, 10 and 20 m respectively. The player was unchanged.

## Moving comparison

On c8da7ded, use the [junction protocol](junction-tree-lod.md) and swap only the traffic rider's eight capsule meshes and two palms before each settling frame. Each capsule went from 3,456 to 480 triangles with 16 radial segments and four rings. Each palm went from 4,224 to 256 triangles with 16 segments and seven rings. Retain the same positions, scales, radii, lengths, materials and shadow settings.

| Order | Original mean ms | Trial mean ms | Original p95 ms | Trial p95 ms | Faster pairs | 95% interval for mean ms saved |
|---|---:|---:|---:|---:|---:|---:|
| AB BA BA AB | 183.18 | 182.43 | 211.50 | 212.01 | 42/72 | −2.77 to 4.20 |
| BA AB AB BA | 171.60 | 167.07 | 202.33 | 197.34 | 45/72 | 2.36 to 6.91 |

Both Linux llvmpipe runs saved a median of 63,488 submitted primitives across the visible and shadow passes with no median paired draw change. Position and speed matched within each pair. The second run had about 110 fewer draws in both variants, so compare only within runs. Only the reverse run clearly improved timing. The close-up defect makes this unsuitable for an unconditional replacement. No hardware GPU or Windows results are implied.
