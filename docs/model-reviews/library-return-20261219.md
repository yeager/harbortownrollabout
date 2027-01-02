# Main library book return · 19 December 2026

[Abax’s book return chute on catalogue page K26](https://www.abaxkf.com.au/wp-content/uploads/Library-SCLD-V1_18-R2.pdf#page=28) shows a folded metal hood projecting from a wall plate. The [American Security Cabinets through-wall return](https://americansecuritycabinets.com/product/through-wall-interior-book-media-library-return-hsu/) has a [wide hinged flap and a lock below the slot](https://americansecuritycabinets.com/wp-content/uploads/2023/05/Book-HSU.png). The game retains the brass finish and open-book motif, with curved page edges, a sloping hood, return lip and four dark fasteners. The flap is static.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) builds the geometry in [library_return.pipe](../../tools/library_return.pipe). With Bob on PATH, run from the project root.

~~~sh
bob eval --json --scene --out /tmp/return.glb tools/library_return.pipe
bob render --size 400x420 --spp 22 --out /tmp/return.png tools/library_return.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_library_return.py
~~~

All 17 solids have positive volume and form one connected assembly by surface contact. Extending the recess backing further into the plate removed 17 overlapping triangle pairs. The model uses 680 triangles and four surfaces. Six random-colour and wireframe angles were inspected. Blender 5.3.1 game QA passed on source and GLB reimport with zero measured UV overlap. The wall anchor sits halfway up the plate, placing the lower edge 200 mm below zero. Reimport also reports 565 duplicate vertices at split seams and no loose vertices.

The original plate floated 22.5 mm ahead of the brickwork. The new seal meets the wall at local Z 6.35 m. The 740 × 400 mm plate centre remains 1.20 m above ground and 2.34 m from the entry axis. The new ledge projects 115 mm. An isolated Godot NG a1e61e917 import, street address test and building occlusion test passed. The address test measures wall contact in library coordinates and checks clearance from the street number. X11 verification inspected all seven library instances and confirmed that only the main library has a return. The [front view](../verification/library-return-20261219.png), side and entrance views show the folded hood and unobstructed door. The pale symbol stays visible at night while the brass and flap have less contrast.

## Brushed steel hood

[City comparison, original left](../verification/library-return-steel.jpg). The [through-wall stainless return](https://lockingsecuritymailbox.com/products/stainless-steel-through-wall-book-return-drop) and [hinged return photograph](https://americansecuritycabinets.com/wp-content/uploads/2023/05/Book-HSU.png) guided the cool sheet finish and the contrasting lock. The hood, cheeks and plate now use a shared runtime override. The horizontal brush pattern follows the fold. The normal, roughness and metallic maps use the mesh UVs. The brass lip, enamel book and keyway retain the authored materials. The source GLB remains unchanged.

My assembled assessment is S75 D70 C70 M60 L65 I70, minimum 60, previously 55. The day and midnight views show a distinct folded edge and a legible book symbol. The repeated streaks and absence of local wear at the lip still limit the material score. The warm trim and static slot differ from the reference.

Godot NG 26443087b on Linux Compatibility through llvmpipe. The street address scenario checked the three textures, unchanged adjacent surfaces, wall contact and plaque clearance. At 960 × 760, five settling frames and ten measured frames per block in original/revised/revised/original order gave the following two-block means. These paused close-ups have substantial timing noise. No FPS improvement is established. A trial visibility cutoff made no difference to draw counts at the obstructed distant viewpoint and was discarded.

| View | Original ms | Steel ms | Draws both |
|---|---:|---:|---:|
| Day close | 111.18 | 103.76 | 114 |
| Day oblique | 140.44 | 134.37 | 135 |
| Midnight close | 96.90 | 107.75 | 146 |
| Midnight oblique | 163.74 | 149.92 | 167 |

## Fold and flap wear

[Six city comparisons](../verification/library-return-grain.jpg) show the previous return on the left and the revised steel on the right, first at noon and then at midnight. The [manufacturer's brushed stainless through-wall unit](https://americansecuritycabinets.com/product/through-wall-interior-book-media-library-return-hsu/) informed the grain and contrast. Wear along the bottom of the flap and hood is an artistic interpretation. All seven library entrances now share the finish. Brass trim, enamel, lock, geometry and wall placement are unchanged.

The horizontal repeat now exceeds the width of the plate. A small horizontal offset between bands breaks vertical repetition across the fold. For the front view at 960 × 760, subtract a 15 × 15 Gaussian blur with sigma 2 from grayscale pixels. Compare the strip x 216–341, y 192–262 against copies shifted right by 330–409 pixels. The highest Pearson correlation dropped from 0.862 to 0.090 at noon and 0.790 to 0.087 at midnight. Both old peaks occurred at 376 pixels. This measures repetition within the plate, not resemblance to the photograph.

The new lossless 128 × 128 return_nrm.png packs machined_normal.png red and green followed by machined_rm.png green and blue. Godot reconstructs normal Z. The alpha channel holds metallic data. Keep alpha border repair off and generate mipmaps. All four values matched their source channels at every base-level texel after import. One packed lookup replaces two.

On Linux Radeon Compatibility 26443087b compare against c49ff4b6 at 960 × 760, 55° vertical FOV. Frame the isolated plate from (0, .05, .69) and (.53, .19, .54) with ambient energy .66 and directional light rotated (−44°, −36°, 0°). Alternate materials and reverse initial order on the second launch. Discard one warm-up pair per view, settle eight frames per block and take the upper median of 60 frames. Eight pairs per view gave these median paired changes.

| View | GPU time, two launches | Frame time, two launches |
| --- | ---: | ---: |
| Front | +0.29%, +0.50% | −1.31%, −1.16% |
| Oblique | +0.62%, +0.83% | +0.88%, +1.26% |

The first fragment-based wear trial cost about 6% more GPU time. One intermediate run stalled after logging and was stopped. Both final runs completed with four draws and 680 triangles. The full city used six settling frames and ten measured frames per block in ABBA order. Day and night results varied by angle. No consistent FPS benefit was measured.

Rating S75 D70 C70 M65 L65 I70, overall **65/100**. The folded edge reads more clearly at night. The flap is still static and the polish is uniform across its lower edge. The brass trim differs from the commercial reference.

The street address and library approach scenarios passed with 26443087b and 84f437b4b. The main entrance test checks the two bound textures, wall contact, address clearance and unchanged adjacent materials. The six western libraries check the same steel material by identity.
