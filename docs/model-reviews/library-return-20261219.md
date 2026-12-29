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
