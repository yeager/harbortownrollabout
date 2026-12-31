# Street oak

The [Woodland Trust leaf photographs](https://www.woodlandtrust.org.uk/trees-woods-and-wildlife/british-trees/a-z-of-british-trees/english-oak/) show rounded lobes and continuous shading across each side of the main vein. The [whole tree photograph](https://it.yougardener.com/cultivars/quercus-robur) shows an irregular, spreading crown. At the clinic, the original mesh showed triangular patches of light around each leaf centre.

| Revision | Shape | Detail | Color | Material | Likeness | In game | Minimum |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Flat leaf triangles | 65 | 60 | 65 | 55 | 60 | 70 | 55 |
| Shared leaf normals | 65 | 60 | 65 | 65 | 60 | 70 | 60 |

The highlights now follow the curl. The regular spacing of branches, oversized leaves and sparse lower crown still limit likeness. The next review should check how the clusters connect to their twigs.

## Verification

Blender 5.3.1 reproduced the original and revised GLBs with seed 158 and spread 1.32. Bob reported 15,102, 16,044 and 4,422 triangles on the three leaf surfaces. Expanding the glTF indices confirmed identical positions, both UV sets and colors in triangle order. The shader receives the same positions and leaf base coordinates for wind. Godot NG 26443087b retained the bounds and 46,704 full-detail triangles. The generated distance levels differ and still need checks at other resolution scales.

Each of 5,928 leaves now shares seven vertices across six triangles. Leaf vertices fell from 106,704 to 41,496. GLB size fell from 6,992,308 to 3,601,480 bytes and imported scene size from 2,180,264 to 1,914,552 bytes. The oak detail test rejected the old import and passed the new one. Linden and spruce checks also passed.

Linux Compatibility, Mesa llvmpipe with eight workers, 960 × 760. The running game alternated meshes on 34 trees with fixed camera, sun and wind per view. Five views showed the crown, including a reverse-lit view near 29 m. A sixth view faced a building and was excluded. OpenCV found 54,912 pixels with a channel change above 10 in the closest view. Visual inspection showed softer leaf faces and no obvious crown loss.

| Visible timed view | Original → revised median ms | Reverse order repeat ms |
| --- | ---: | ---: |
| Clinic, 10 m | 143.9 → 152.0 | 160.3 → 154.1 |
| Shop, 20 m | 275.3 → 312.7 | 378.9 → 382.6 |

Each cell compares four blocks of twelve frames per mesh after five settling frames per block. Draw and primitive counts matched within each pair. The shop view ran slower in the first pass under variable CPU load. These software measurements establish no FPS gain. Hardware and Windows performance remain unverified.
