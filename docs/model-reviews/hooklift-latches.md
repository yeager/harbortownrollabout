# Flakväx 460 toolbox latches

The [Ridgeview folding T-handle photographs](https://ridgeview-products.com/products/folding-t-handle-latch) guided the short pivot, broad grip and shallow pan. The dark surround separates the steel grip from the bright locker in daylight. In shade the bevel along the grip remains visible while the stem loses contrast. At yard distance the latch reads as a small centred fitting. The pan spans 158 × 126 mm and seats 12 mm into the existing locker. The folded grip stays inside the side rail's outer plane. These static fittings have no lock mechanism or interaction.

![Sunlit locker](../verification/hooklift-latches-near.png)
![Shaded locker](../verification/hooklift-latches-other.png)
![Yard view](../verification/hooklift-latches-yard.png)

## Verification

Astra 6.3, [Bob 0.1.5](https://github.com/Bndrwe/bob) and Blender 5.3.1, starting from 4a997baa. Rebuild with Bob on PATH in an isolated copy using `blender -b --factory-startup --python-exit-code 1 -P tools/build_hooklift_truck.py`. The two pans share 120 triangles and the two handles share 252. The GLB retains 346 meshes and increases from 123,320 to 123,476 triangles. Blender game QA passed for the two new meshes. The selected assembly starts 726 mm above the road as expected for locker hardware. Random-colour and wireframe checks showed separate pans and seated pivots.

Run `godot-ng --headless --import`, then use `godot-ng --headless --script res://PATH.gd` for each of `tools/check_hooklift_fit`, `tests/hooklift_drive`, `tests/hooklift_clearance` and `tests/hooklift_delivery` with fresh absolute XDG directories per run. All passed on pinned a1e61e917 including recovery from the intentional failed write. The images show the selected truck in the running game under X11 on AMD OpenGL. Full vehicle review, Windows rendering and frame cost remain open.
