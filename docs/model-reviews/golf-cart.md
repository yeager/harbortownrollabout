# Electric golf cart

Road ID 76 has stable key `golf_cart`. Its Leisure vehicles picture follows the ten everyday cars, using the same dynamic road-to-card mapping after the workplaces. The cart has a parking bay but does not join through traffic. Existing road IDs 0–75 and their keys are unchanged.

## Shape and source

The [Club Car two-seat gallery](https://www.clubcar.com/en-us/personal/golf-carts/onward-2-passenger) informed the open sides, nose, windscreen and four roof posts. Its [specifications](https://www.clubcar.com/en-us/personal/golf-carts/onward-2-passenger/specifications) informed the short wheelbase. A [green and white cart photograph](https://commons.wikimedia.org/wiki/File%3AClub_Car.png) informed the colour split. The game uses an original body with a 1.77 m wheelbase, a raised cream canopy and two bags with clubs. The image on the card comes from the game.

Run from the project root with Bob on PATH and the shared specialist geometry helpers available.

```sh
blender -b -t 3 -P tools/build_golf_cart.py
python3 tools/build_golf_drive.py
python3 tools/build_horns.py golf_cart
godot-4.8 --import
godot-4.8 --resolution 832x468 --script res://tools/capture_golf_cart.gd
```

Bob lofts the canopy, battery tub, rear wing and cowl. Blender 5.3.1 assembles the controls, open footwell, fittings and four wheels sharing a mesh. Only Cart enamel is paintable. The exported model has 12,228 full-detail triangles across 11 single-material mesh instances, counting every wheel. These are geometry counts, not frame timings.

## Checks

* Blender game-profile QA passed with no errors or warnings. Random-colour and wireframe sheets were inspected from four directions. The new foot deck ends 279.5 mm behind the front axle and the bumper starts 292.5 mm forward. The maximum longitudinal reach of the tyre profile is under 261 mm, including steering to 33 degrees.
* Pinned Godot NG build 2 ran the normal road loop. The 415 kg cart has a 4.8 kW electric profile with an original motor loop, horn and shared pedestrian alert. The golf_cart test measured 3.6 m/s gentle, 5.5 m/s normal and 1.65 m/s reverse after brake release. The alert played in both modes.
* The everyday_cars test checks both avatars at their walking scales, hips within 1 mm of the seat and palms within 2 mm at three steering positions. Seated crown heights of 1.914 m and 1.796 m leave 108 mm and 226 mm below the conservative 2.022 m roof line. The same test checks paint isolation, driving, checkpoint restore by key, exit and reboarding.
* vehicle_gallery_drive, checkpoint_vehicle_ids, vehicle_audio and fleet_home_registry cover the expanded 77-road-vehicle registry. everyday_traffic retains the ten ordinary models. The six translated catalogues passed localization checks.
* Software OpenGL captures show both seated players from front quarter, side and rear quarter. Set EVERYDAY_REVIEW to a writable directory to retain these six views when capturing the card.

## Molded canopy edge, 2026-12-26

The [Club Car Onward two-passenger product page](https://www.clubcar.com/en-us/personal/golf-carts/onward-2-passenger) and [brochure](https://www.clubcar.com/en-us/onward-2-passenger-interactive-brochure) independently informed a shallow raised perimeter lip and inside gutter on the original cream canopy. Bob 1.3.1 lofts the new section with tapered front and rear stations. The `specialist_parts.py` Bob call now requests `--full` JSON metadata so its existing closed-mesh checks continue to work with Bob 1.3.1; this flag alone reproduced the previous GLB byte for byte in the isolated control.

The rebuilt Blender source and delivered GLB preserve eight meshes, six materials and eight draw primitives. The canopy adds 144 triangles; no new material or draw primitive is introduced. Bob reports one watertight component with no boundary or non-manifold edges. The isolated candidate passed pinned Godot NG import and both golf-cart driving and everyday-car avatar seating scenarios. The final V2 shape was inspected in six matched in-game software OpenGL views for Axel and Alma against the original. The taper removes the protrusion visible at the V1 roof corners; the driver remains under the roof. The earlier V1 also had six AMD OpenGL views, but its final V2 AMD capture timed out under concurrent GPU load. These checks do not establish an FPS gain, native Windows/macOS appearance or a 99/100 model score. Isolated evidence: `/home/yeager/.cache/ht-golf-canopy-2e932551/RESULT.md`, `control-software/images/` and `candidate-v2-software/images/`.

After copying the exact candidate into active `main`, pinned Godot NG import, `tests/golf_cart.gd` and `tests/everyday_cars.gd` exited 0 with fresh XDG paths. Six active software OpenGL views completed, had no script errors, and each PNG matched the corresponding isolated V2 PNG byte for byte. Active evidence: `/home/yeager/.cache/ht-golf-canopy-active-6ba/`.

## Canopy and bumper

Using the Club Car gallery above, the posts now turn into the roof and the bumper wraps around the nose. The closed windshield culls back faces to avoid applying tint twice. [Matched Godot views](../verification/golf-cart-curves.jpg) show the original on the left. The dark underbody and simplified seat still need work. Score unchanged.

Blender source and GLB reimport passed game QA. Both have 6,542 triangles for body and fittings, 438 for enamel, 12 for glazing, 524 for steering, 1,228 per wheel and 152 per lamp group (headlight, tail and reverse). The register counts shared meshes once. The additional 512 triangles stay in the existing body. Export warnings for coincident vertices were accepted as attribute splits after checking the clean source, matching triangle counts, wireframe and shaded views.

Pinned Godot NG on Linux, Compatibility, 960×760 capture, eight llvmpipe workers, ABBA BAAB with four settling and twelve measured frames per block. Mean frame times in ms for the four rows went from 22.65 to 23.32, 23.70 to 22.82, 17.67 to 16.25 and 21.02 to 21.35. Draw counts remained 22, 22, 10 and 22. Mixed results do not establish an FPS improvement. Both driving modes passed the golf cart scenario and all 244 GLB imports verified.

## Upholstery and materials

The [two-passenger reference](https://www.cartsgonewild.com/Pre-owned-Inventory-2020-Club-Car-Golf-Cart-Onward-2-Passenger-Hp-Lithium-Carts-Gone-Wild-14468736) and [two-tone seat photo](https://golfcartsearch.com/repair/coast-to-coast-golf-carts) informed the rounded bench and separate backrests. [Original left, revised right](../verification/golf-cart-finishes.jpg). The seat stays at 770 mm. A single embedded 64 × 32 texture now separates rubber, alloy, vinyl, canopy, bags, controls and trim by roughness and metallic response. Detail rises to 70 and materials to 65, setting the provisional score at 65. The upholstery lacks fine grain, the underbody is dark and the mirror remains a static surface.

The builder checks for closed, consistently wound meshes before enabling backface culling. Simplifying the 14 footboard ribs freed more triangles than the new seat required. The body now has 6,182 triangles, down 360. Blender QA passed for the source and reimported GLB with only attribute splits on export. Pinned Godot NG verified the texture channels and sampled wheel and upholstery UVs. Both driving modes passed, as did everyday_cars and the 114-surface culling check. [Six street views](../verification/golf-cart-seating.jpg) show both drivers.

Linux Godot NG 26443087b Compatibility, llvmpipe with eight workers, 960 × 760. Alternate the standalone GLBs from 0b12c2a8 and this revision in ABBA BAAB BAAB ABBA order, then reverse the order. Aim a 39° camera at (0,1,0) from offsets (4.4,1.81,5.48) and (−3.9,0.55,−5.7) scaled by 0.67. After four warm-up frames, time 15 frames per block. Median block means in milliseconds were 8.75 to 5.27 front and 9.80 to 7.46 rear. The repeat gave 10.32 to 6.74 front and 9.61 to 6.53 rear. Both versions drew 11 calls. This measures the combined changes on the isolated cart only. City, hardware GPU and Windows performance remain unverified.
