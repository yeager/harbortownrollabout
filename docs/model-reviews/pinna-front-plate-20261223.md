# Small hatchback 66 — front registration orientation

The original shared generator put the registration's blue strip at the observer's right when looking at the front. It also mirrored all stroke groups. The [2015 front view](https://commons.wikimedia.org/wiki/File%3A2015_Fiat_Panda_Cross_TwinAir_900cc_Front.jpg) and [2015 brochure](https://autocatalogarchive.com/wp-content/uploads/2016/12/Fiat-Panda-2015-UK.pdf#page=4) informed the visual review. The in-game rear plate remains the reference for the fictional registration.

In the private generator only the Pinna front stripe and 32 letter/digit strokes are translated laterally after unwrapping. Each box retains its winding. Bob's everyday.bob is unchanged, and Blender 5.3.1 still builds the editable source and the runtime GLB. The rejected optical experiment is excluded. No scripts governing save IDs, selection, driving or collision changed.

The verify.py binary comparison checks all JSON and all bytes outside the Fittings position accessor. Only 792 split vertex X coordinates differ within the front plate. All UV data, normals, topology, materials, bounds and node transforms match exactly. Both GLBs have 11 instantiated surfaces and 15,100 base triangles.

## Final QA

Blender source_check.py confirms 264 original vertices moved only in X, with matching UVs and faces in the Fittings mesh. Pinned Godot NG build2 26443087b imported the final GLB (matching source MD5 in .godot/imported). final.gd compares the real main.tscn player in city with the imported variant substituted in process only. Private local evidence is under `/home/yeager/.cache/ht-pinna-plate-20261223/` (`final.log`, `hashes.txt`, `compare.png`, `pixel.log`). The comparison places the original left and the private correction right. Each group shows rear/day, front/day, rear/night and front/night.

At 832×468, the close-up and the 6.3 m horizontal camera distance (34° vertical field of view) show the same six existing segmented glyphs left to right on both ends with blue strip at left. The distant front plate occupies roughly 86×18 pixels. The glyphs are small and the existing seven-segment lettering remains ambiguous, especially at night. No glyph redesign. Front differences are confined to the plate. Rear close views are pixel-identical. Distant rear plates are identical, with a 1×4 pixel difference elsewhere near the image top in each rear view.

At a fixed isolated 640×360 viewport and 5 m camera position, both versions measured 11 visible draws and 14,620 visible primitives at the selected automatic LOD. In-city total scene counters fluctuate, so these checks establish unchanged model geometry and isolated draw cost only. No FPS or 99/100 quality claim.

After copying the source and GLB into the clean main checkout, pinned Godot NG reimport exited successfully. `tests/vehicle_gallery_drive.gd` exited zero from a fresh absolute profile: all 77 road selections started, moved, steered, braked and reversed, and the special gallery activities still launched.
