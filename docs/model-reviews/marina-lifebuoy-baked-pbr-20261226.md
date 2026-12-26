# Marina lifebuoy baked PBR materials · 26 December 2026

The marina lifebuoy's four cream bands and braided grab line previously used two dedicated spatial shaders. On a focused AMD Linux Bakery route, their first use at frame 219 caused two long GLES3 shader binds. The static stripe colours, band roughness, rope colour and rope displacement are now baked to UV textures and a mesh. The scene uses two `StandardMaterial3D` finishes with the original pole and cradle geometry unchanged.

Independent visual references: [BLA's SOLAS-approved orange lifebuoy](https://bla.com.au/product/lifebuoy-solas-approved/) and [One Stop For Safety's lifebuoy with grab line](https://www.onestopforsafety.co.uk/products/solas-compliant-30-lifebuoy-orange-4-0kg-life-ring-with-solas-approved-tape-and-grab-lines). They show four reflective bands and a perimeter grab rope. All game textures and geometry here were generated from the existing in-game shader formulas; no reference image was copied into the game.

`tools/build_marina_lifebuoy_textures.py` generates the two ring PNGs and one rope PNG using NumPy and Pillow. `tools/build_marina_lifebuoy_rope.gd` applies the original rope vertex displacement to the 80×8 torus once and writes `environment/marina_lifebuoy_grab_line.res`. The three tested PNG imports use lossless texture compression and **mipmap generation disabled**. A separate mipmap trial reduced one 10 m camera-sweep flicker measure, but made the small bands less faithful to the original at 10–30 m; it was rejected. The generated PNGs total about 10 KiB. Bob and Blender were unnecessary because the original TorusMesh topology and UVs were retained; Astra 6.3 was unavailable locally.

![Original front view](../verification/marina-lifebuoy-control-front-day-20261226.png)
![Baked front view](../verification/marina-lifebuoy-baked-front-day-20261226.png)
![Original oblique reduced-light view](../verification/marina-lifebuoy-control-oblique-night-20261226.png)
![Baked oblique reduced-light view](../verification/marina-lifebuoy-baked-oblique-night-20261226.png)
![Original at 10 metres](../verification/marina-lifebuoy-control-10m-20261226.png)
![Baked at 10 metres](../verification/marina-lifebuoy-baked-10m-20261226.png)

## Verification and performance limit

An isolated exact-main `875ea758` control/candidate pair used pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` on the AMD desktop. Matched 960×540 close front and oblique views in daylight and reduced light retained the stripe, rope and colour detail: at most 1,358 of 518,400 pixels differed by more than 8/255 and at most 105 by more than 32/255. Both versions used six visible draws and 2,156 primitives. A graphical X11 equipment-warmup test passed ring and line coverage `3`, boat-ring coverage `3`, and zero retained warmup views; the menu image looked normal.

Two fresh-profile 240-frame Bakery control/candidate pairs ran A1/B1/B2/A2 without equipment warmup. Every route, focus, draw, primitive and graphics-setting CSV field matched. Frame 219 took **257.757/261.771 ms** in controls and **22.384/21.321 ms** in candidates; frames over 100 ms fell from eight to seven in both pairs. Median frame times were 18.980/19.339 ms for controls and 20.505/19.236 ms for candidates, so no general FPS improvement is established. The frame-152 buoy stall remains. The later fixed-traffic-paint control/no-mipmap/mipmap gate had 240 focused rows, exact non-timing CSV parity and byte-identical 960×600 endpoint PNGs across all three versions. An active-project fixed-paint route at `2a9e4967` also matched the isolated no-mipmap candidate in every non-timing CSV field and endpoint PNG byte, with frame 219 at 18.990 ms. Its private Weston compositor reported a VSync-setting warning; timing is not used as a new FPS comparison.

The current diagnostic engine did not emit per-material slow-bind records, and GLES3 cumulative pipeline counters reported zero, so a small new `StandardMaterial3D` variant compilation cannot be ruled out. No consistent new >100 ms frame was observed in the isolated pairs. Windows and macOS performance are unmeasured; the requested 99/100 model-quality target is not established by this material conversion. Full isolated logs, images and the rejected mipmap trial are under `/home/yeager/.cache/ht-lifebuoy-bake-20261226/`.
