# Equipment covers and exhausts

[Six daylight comparisons](../verification/machine-enamel.jpg) show 3d7bd374 on the left and the revision on the right. The three machines use plain enamel colours with projected normal and roughness maps on the curved covers. A first pass using a repeating colour texture left visible bands across the hoods and was discarded. Local projection compensates for the scaled bale chamber and hinged gate. The open exhausts have rolled rims and inner walls extending 2.5 radii down the pipe. The original shared cylinders remain available for closed parts.

## References and assessment

- [Forestry equipment photograph](https://www.truck1.cz/lesni-technika/harvestory/john-deere-1170-g-a8832967.html) and [earlier articulation review](forestry-harvester-20261226.md). The hood has more varied highlights. Direct sun still washes out the lime finish and the hydraulic runs remain sparse.
- [Baler chamber and pickup](https://www.krone-agriculture.com/en/products/round-balers/bellima), [tractor exhaust examples](https://www.ihcubcadet.com/threads/stacks.57/) and [axle review](round-baler-20261226.md). The stack has a visible opening and the pressed covers share consistent grain. The gate needs more panel depth.
- [Groomer body design](https://www.pistenbully.com/fr/news/2023/30-jahre-pistenbully-design) and [running gear review](snow-groomer-20261226.md). The red engine housing now responds to light independently of the plain fittings. The track cleats still look too uniform.

Material estimates increase from 55 to 60 for these three assemblies. Other axes remain unchanged. The improvement is subtle at driving distance.

## Checks

The pinned Linux editor 26443087b rendered the assembled machines in an isolated area of the running scene using Compatibility and llvmpipe. Draws stayed at 109/149 for the harvester, 74/86 for the tractor and baler and 147/150 for the groomer. The new geometry and texture sampling have a cost that draw counts alone cannot measure. No FPS or Windows claim follows.

The three job scenarios and the harvester model check passed. The baler test checks projection density and texture presence on all three covers. The stack test checks triangles for degeneracy and casts segments through the opening, rim and inner wall.
