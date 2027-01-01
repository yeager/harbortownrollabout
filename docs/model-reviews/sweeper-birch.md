# Sweepable autumn leaves

[Matched views](../verification/sweeper-birch.jpg) show the original on the left and the new shapes on the right, from above, near the ground, at the brush and along the service path. The [Woodland Trust silver birch guide](https://naturescalendar.woodlandtrust.org.uk/what-we-record-and-why/species-we-record/trees/silver-birch/) and [illustrated field guide](https://www.woodlandtrust.org.uk/media/1168/twigged.pdf#page=5) informed the wide base, pointed tip and golden autumn palette. The procedural model uses a folded blade, two edge notches, a short brown stalk and warmer shading across the central fold.

The original rectangular blocks scored S20 D15 C50 M30 L15 I70, overall 15. The revised estimate is S70 D60 C70 M55 L60 I70, overall 55. The silhouette is still coarse. The shared matte material lacks transmitted light and fine veins. Leaves stand out less at driving distance. Check contrast against wet pavement before raising integration.

Each blade uses 12 triangles, the same count as the original box. The 44 loose leaves remain independently collectible. Each of the 12 piles combines six blades into one surface. Removing 60 mesh instances retains the same seeded offsets, headings and interaction origins. The street sweeper scenario passed both 22-leaf lanes and the twelve-pile job with checkpoint, marker and single payout. In the brush view only the innermost of three test leaves disappeared after one pass.

Pinned Godot NG 26443087b on Linux Compatibility, llvmpipe, 960 × 760, daylight, simulation held and mission marker hidden. Baseline 584a2bd7 and revised code used the same cameras at 39° and 40 m far clip. The overhead, low and approach views recorded 1,154 → 1,104, 618 → 587 and 887 → 812 draws. Primitives stayed at 255,451 and 207,630 for overhead and approach. The low view rose from 89,480 to 89,588 with coarser pile culling. Frame rate was not measured.

## Blade veins

[Matched views](../verification/sweeper-veins.jpg) compare the previous material on the left with the new one on the right. From top to bottom the views show blade detail, low angle, overhead dry and wet pavement and the wet approach. The [silver birch reference](https://www.woodlandtrust.org.uk/media/1168/twigged.pdf#page=5) informed the narrowing midrib and ascending lateral veins. Local coordinates rotate with each leaf, including all six in a pile. The stalk retains its brown finish. Fine colour and roughness variation fades with distance.

Detail rises to 65 and material to 60, overall **60/100**. The repeated vein pattern is stylized, the outline remains angular and there is no transmitted light. Wetness was applied to the pavement only. Integration remains 70.

Pinned Godot NG 26443087b on Linux Compatibility with llvmpipe at 960 × 760. Switching only the leaf finish kept whole-view draws at 897, 587, 1104, 1104 and 812. Geometry remains twelve triangles per blade. No timing claim. Only the closest of three leaves disappeared in the brush probe. The sweeper scenario passed both 22-leaf lanes, all twelve piles, restored checkpoint and single reward, with new coordinate checks for all 116 blades.

## Serrated margins and pile spacing

[Flora Catalana photographs](https://floracatalana.cat/flora/vasculars/taxons/VTax1645) informed the tapered tips, toothed edges and branching veins. Varying blade curl, age and pigmentation breaks up repeated spots. The revised 65/100 still reflects stylized translucency and limited surface response to rain.

![Close, low and overhead comparisons](../verification/sweeper-margins.jpg)
![Wet approach and two reserved views](../verification/sweeper-approach.jpg)

The same seed and seven fixed views retained all twelve pile transforms. A triangle intersection probe found 17 touching blade pairs before and zero after. The same one of three contact probes swept the pile. The street sweeper scenario checks 116 blades, distance indices, restoration and scoring.

Linux NG 26443087b, Radeon Compatibility at 960×760. The 22-triangle near mesh replaces 12 triangles per blade and drops to eight at distance. The wet driving approach fell from 200,030 to 199,662 primitives at 784 draws. Near the ground the count rose from 229,614 to 230,002 at 883 draws. Alternating 72-frame blocks after settling gave median frame times of 6.04 to 5.91 ms on approach and 7.87 to 8.15 ms close up. A reverse-order run overlapped other rendering and changed the direction of both results. Shorter close runs also showed a cost. Treat this as a visual change with a possible close-up penalty.
