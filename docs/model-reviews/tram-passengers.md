# Tram passengers and platform edges

## Seated passengers

![Original on the left and revised on the right](../verification/tram-lap.jpg)

The [A35 interior](https://commons.wikimedia.org/wiki/File%3ATv%C3%A4rbanan_2013a.JPG) informs seat spacing and sight lines. The resting posture is an original choice. Previously both hands hung past the knees. Both elbows now bend and the fingers rest on the trousers. In-game fit improves from an estimated 50 to 70. The provisional overall score is 60/100. All riders still share one pose, with smooth fabric, simplified faces and static fingers.

Rebuild with `blender -b --factory-startup --python-exit-code 1 -P tools/build_tram_sleeve.py`. Blender and Bob verified a closed sleeve with 890 vertices and 1,776 triangles, down from 4,480 triangles per arm. Godot generates distance levels. Each rider shares the mesh and mirrors one sleeve. A triangle check in Blender on one assembled rider found contact at both cuffs and thighs, with about 1 mm of sampled finger penetration. The existing hand geometry showed a small self-intersection and eight unmatched edges after welding the runtime export at 1 µm. The [import comparison](#imported-hands-and-trainers) below isolates and corrects this defect.

The full-length startup test checks all 36 hand poses against the trouser meshes. Passenger and street tests cover 63 free and nine occupied seats per tram, boarding, saved seats, 20 route poses and all four stops.

## Platform warning strips

![Two rows of studs beside the tram](../verification/tram-strip.png)

Compare the exposed tops on [Wausau Tile's truncated domes](https://wausautile.com/Products/Truncated-Dome-ADA-Pavers.cfm). This is a shape reference only. The original low-contrast surface scored 60/100 before the [panel update](#yellow-tactile-panels). Each base sits 0.5 mm inside the strip. Omitting eight hidden triangles per stud saves 8,064 source triangles per stop across two strips of 504 studs. Six views matched pixel for pixel when changing only the caps. Reducing passenger detail globally changed 25,121 pixels in a close view and was discarded.

## Paired rendering checks

Linux Godot NG 26443087b, Compatibility, llvmpipe under Xvfb, 960 × 760, paused day, seed 74, 52° field of view and 18 m far plane. Switch both sleeves and caps together. Each block settled for four frames and timed five. Values are median milliseconds per frame over four blocks per version, old → new. Run one used ABBA BAAB and run two reversed the order.

| Camera | Run one | Run two | Rendered primitives |
| --- | ---: | ---: | ---: |
| Västra torget bench | 235.13 → 214.62 | 180.92 → 178.80 | 401625 → 392865 |
| Right | 190.79 → 177.76 | 140.10 → 141.27 | 196909 → 195053 |
| Left | 142.43 → 138.18 | 143.17 → 143.88 | 208779 → 208905 |
| Chest | 131.48 → 124.19 | 133.30 → 134.25 | 167724 → 171688 |
| Rows | 135.01 → 135.65 | 145.21 → 143.75 | 246728 → 244408 |
| Hands | 196.52 → 203.42 | 175.00 → 168.99 | 301107 → 290047 |
| Strip | 155.50 → 156.52 | 119.92 → 117.49 | 355933 → 342067 |

Only the bench view improved in both orders. The chest view added four draws and the strip saved five. Concurrent test activity and software rendering limit interpretation. These results establish neither city-wide FPS improvements nor Windows performance.

## Imported hands and trainers

![Original on the left and full precision on the right](../verification/tram-seams.jpg)

The references for this repair are the original [hand](../../characters/RelaxedHand.obj) and [trainer](../../characters/Trainer.obj) meshes. Both were closed in Bob and Blender. Reimporting identical OBJ files with compression disabled removed eight unmatched directed edges per mesh and a triangle intersection at a fingernail. Blender also found zero open edges and zero self-intersections on both hands and both shoes exported from a seated rider after the fix. The palm and thigh contacts remained intact.

Only those two resources use the new import setting. Their combined imported size grew from 272,696 to 303,776 bytes. The [regression test](../../tests/character_mesh_seams.gd) checks exact reversed edge pairs across material boundaries for all 23 full-detail character OBJ meshes. It excludes generated trousers, lower detail levels and external GLBs. The full-length tram startup and quay walker scenarios passed.

Substituting each old resource independently reproduced the expected test failure. A second graphical check switched both meshes on all 18 seated riders using the BAAB ABBA sequence above. Changed RGB pixels out of 729,600 were 3,765 at the shoes, 90 at one hand, 63 on the lap, 11 at the right shoulder and zero in both the row and bench views. Draw and primitive counts matched throughout. Median frame times were mixed (146.62 to 120.74 ms at the shoes and 180.53 to 221.78 ms at the shoulder). This correction earns no FPS or rating increase. At this stage the shoes still lacked upper stitching and laces.

## Passenger trainers

![Original on the left and new passenger shoes on the right](../verification/passenger-trainers.jpg)

The [two-tone canvas trainer reference](https://www.keds.com/product/keds-center-iii-two-tone-textile-lace-up/8200000000611711) informed the contrasting laces, stitched eyestays and layered rubber sole. The existing [player trainer](../../characters/Trainer.obj) sets the size and silhouette. The new shared mesh and maps apply to the 36 seated passenger shoes only.

![Top, outsole and side in Godot](../verification/passenger-trainer-angles.jpg)

The passenger footwear merits a provisional 65/100. The previous plain uppers lacked fastenings. Five pairs of eyelets, crossing laces, a toe seam and tread now read at close range. The tongue still merges with the upper and the laces have no physical loops. The entire passenger remains at 60/100 because the clothing and faces still need work.

Run Blender 5.3.1 with `-b --factory-startup --python-exit-code 1 -P tools/build_passenger_trainer.py`, followed by `python3 tools/build_passenger_trainer.py` with NumPy, SciPy and Pillow. A repeat build produced identical OBJ and PNG bytes. The top has separate UVs to prevent pinching around the laces. Three shared 512 × 512 maps supply base colour, tangent normals and roughness. The three imported textures add about 550 KiB on disk.

Bob and Blender checked the 649-vertex, 1,294-triangle export. All sampled vertices lay within 0.43 mm of the other mesh in both directions. The original has 2,944 triangles. Blender found no open edges or self-intersections on either shoe exported from the running game. The seam test checks 24 OBJ files. The full-length startup test checks shoe resources, triangle count and floor placement within 5 mm. Boarding, seat selection, checkpoint recovery and alighting passed.

### Rendering checks

Run `godot-4.8 --rendering-method gl_compatibility --script res://tools/benchmark_passenger_trainers.gd` with a graphical display and isolated profile. On Linux llvmpipe the 36-shoe grid dropped from 108 to 36 draws. Each block settled for six frames and measured 20. Median milliseconds per frame over four blocks per version follow.

| Distance | ABBA BAAB | BAAB ABBA | Primitives |
| --- | ---: | ---: | ---: |
| 2 m | 27.20 → 8.22 | 33.72 → 9.72 | 47,616 → 23,256 |
| 6 m | 10.11 → 3.15 | 10.33 → 3.98 | 20,448 → 11,592 |
| 12 m | 8.95 → 3.54 | 5.40 → 2.47 | 15,976 → 5,760 |

For the in-game check, the same seeded tram scene as above switched all 36 shoes between the original walker materials and the new resource. Four settling draws preceded each five-frame sample. The first wrapper exited with signal 15 after recording all 40 blocks. The reverse order ran separately and exited successfully. Each version reproduced its five screenshots exactly across orders.

| Camera | BAAB ABBA (ms) | ABBA BAAB (ms) | Draws |
| --- | ---: | ---: | ---: |
| Low front | 166.97 → 143.21 | 139.26 → 135.02 | 985 → 977 |
| Overhead | 159.82 → 146.96 | 142.04 → 129.84 | 1,862 → 1,826 |
| Shoulder | 174.64 → 181.49 | 133.57 → 128.51 | 816 → 816 |
| Seats | 160.37 → 161.69 | 165.40 → 153.21 | 834 → 810 |
| Platform bench | 175.45 → 160.35 | 237.49 → 248.38 | 1,056 → 1,032 |

Both close views improved in both orders. The other three views had identical before and after pixels with mixed timings. Concurrent activity and software rendering limit the results to these tests. No city-wide or Windows performance gain is established.

## Yellow tactile panels

[Metrolinx platform photograph](https://www.metrolinx.com/en/discover/4-ways-metrolinx-makes-transit-easier-for-those-with-vision-loss) shows separate yellow panels against pale paving. [TacPro stud close-up](https://www.tacpro.com.au/products/yellow-polyurethane-tactile-warning-stud) shows the lighter tops of individual domes. These are colour and surface references. The game keeps its two-row geometry and does not reproduce an accessibility standard.

A single shared material covers both edges at all four stops. It reuses the mineral texture, fine-grain normal and roughness maps. A joint falls between every sixth pair of studs. Contact shading tapers off at distance. The first pass drew dark rings in close views, so the final pass narrows the shading from 10 mm to 7 mm beyond the stud base and reduces its strength. The domes keep their eight-sided silhouette. The material still lacks local scuff marks and changing wetness.

[Original, revised and amplified absolute differences](../verification/tram-yellow-panels.jpg) use the same six 960 × 760 cameras on both Linux Radeon renderers, seed 74, 52° field of view, 18 m far plane, with seven settling frames per material. The first three rows show Compatibility and the final three Forward+. A bench partially blocks the far platform edge in the fourth view. The last two views use night lighting.

For the second, near-overhead view, aim at station 2 local (1.69, .31, −1.6) from offset (.16, .76, .01). In OpenCV convert float sRGB to CIELAB and compare mean colours at x [365,660) on the strip y [346,415) and adjacent paving y [533,604). Their Euclidean distance increased from 26.82 to 63.57 on Compatibility and from 29.03 to 50.36 on Forward+. This measures local colour separation only. Draw counts matched in all 12 final comparisons. No frame rate claim.

Godot NG 26443087b passed the 36 cases in `tests/tram_platform_alignment.gd` both headless and graphically. The graphical run also checked all 504 studs against each station's strip origin, stud pitch and physical edges. The revised provisional score is 65/100.

## Seated jackets

![Jersey before, then windowpane and ripstop on the same two passengers](../verification/tram-jackets.png)

Compare the check spacing in [Blank Label's tailoring examples](https://blanklabel.squarespace.com/blog/small-scale-patterns-versus-large-scale-patterns) and the finer reinforcement grid in [B&J's ripstop swatch](https://www.bandjfabrics.com/fabric/waterproof-nylon-ripstop-olive-drab). Each group of three passengers now wears a checked jacket, a slightly glossier ripstop jacket and plain jersey. Both sleeves share the torso material. Darkening the patterned base colours compensated for the brighter textile maps. In three fixed views, the largest channel change compared with plain jersey fell from 62 to 23 after that adjustment. Materials and overall quality rise from 60 to 65/100. The repeated sitting pose and simple faces remain visible.

The seated leg builder uses the walking rig to locate the hips. Once it has made both seated legs, clear the duplicated shoe surface overrides before fitting the single-surface trainers, then free the two unused walking pivots and their four children. This removes 108 nodes across 18 permanent passengers. The exchanging rider keeps the walking rig.

Linux Godot NG 26443087b on Ryzen 9 9950X3D, Compatibility at 960 × 760, seed 74. Three identical cameras on isolated passengers produced byte-identical PNGs with and without the walking rig when jacket finishes were held fixed. The full-length startup and passenger scenarios passed, including train replacement, hand and foot placement, nine occupied seats per train, boarding, checkpoint restoration and alighting.

A separate headless probe paused the world and moved six groups of three riders by 1 mm and 0.0001 radians per frame. A retained the hidden pivots and B detached them. Each block measured 900 frames after one settling frame. Median elapsed time per frame fell from 26.54 to 24.13 µs over ABBA BAAB BAAB ABBA and from 25.98 to 24.90 µs with the order reversed. The probe reported three leaked objects on shutdown. These timings isolate CPU work and cannot establish city FPS or Windows performance.
