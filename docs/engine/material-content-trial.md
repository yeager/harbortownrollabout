# Trial: group Compatibility materials by content

Not adopted. Recorded so the next attempt starts from the blocking problem.

Imported models bring their own copies of common materials. In four Harbortown views, 3,398 to 5,140 visible material objects held only 831 to 1,371 different contents. The scene renderer compares material objects, so it binds equal uniforms and textures again.

Two variants gave each scene material a group id from its shader, uniform bytes and textures, compared in full. Both were measured against `262b13d9`, game `0d13439b`, with empty GL draw calls on two cores. Median frame times from two runs per engine in ABBA or BAAB order, 90 frames per view and run:

| View | Skip equal binds only | Also sort by group |
| --- | ---: | ---: |
| Spawn street | +3.9% | −3.1% |
| West avenue | +6.4% | −6.8% |
| Tram station | −2.8% | −9.7% |
| Practice yard | +3.7% | −8.0% |

Equal materials are rarely neighbours in the present order, so skipping binds alone gave nothing above the noise. Sorting by group helped, but it also changed the order of opaque surfaces. An orange marking on the front of a concrete mixer disappeared, most likely because it lies in the same plane as the cab and relied on being drawn later. A probe with separate materials that were equal, changed, freed and recreated had matching images in both engines, so the grouping itself was not at fault.

## Before trying again

- Find the game's coplanar surfaces and give them a small offset or render priority. Compare many views in one process, because traffic and passenger colours differ between launches.
- The same order would let equal meshes draw as instances. Counting equal mesh and material contents, groups of four or more could remove an estimated 2,900 to 5,700 of 8,300 to 10,400 visible surfaces. That estimate ignores LOD, mirroring and per-instance lights.
- Measure on a GPU. Driver cost of binds and draws is not included here.
