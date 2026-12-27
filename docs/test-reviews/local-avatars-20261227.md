# Local player models and clothing cache review

Godot NG 26443087b on Linux. Each player can have a fitted static head (Name-lod.glb), a skinned walking body (Name-outfit.glb) and a transparent menu icon (Name-portrait.png) in user://portraits. Replace Name with Axel or Alma. Keep personal files outside the repository. Restart after changing files. Move the directory aside to restore stock models.

The body meshes came from separate Tripo generations. The fitting pass removed a duplicate figure, repaired the adjoining hand, trimmed the old collars and bound the clothes and limbs to an eleven-bone skeleton. Reference for [standing proportions](https://commons.wikimedia.org/wiki/File:Jookpub_pose_reference_-_Standing_136.jpg) and [weight painting](https://docs.blender.org/manual/en/3.5/sculpt_paint/weight_paint/usage.html).

Run tests/local_portraits.gd headless with isolated user data both with and without the assets. Both configurations passed repeated profile changes. With fitted assets, player_gait, ferry_walk_avatar_change and weather_transition passed. Software OpenGL checks covered menu icons, faces, walking poses and isolated seated heads. Vehicle operators keep their seated bodies and grip logic. The initial baked outfits lacked jacket colour options. See the fitted jacket review below.

## Weather clothing

The pinned engine's meshoptimizer reorders generated garment indices once. Comparing the same meshes with a simulated 16-entry cache gave 410 to 246 vertex transformations for the scarf, 1552 to 967 for the knit cap, 492 to 324 for the rain hat and 246 to 164 for the storm collar. Non-index attributes, oriented triangle multisets and paired winter and rain images matched. These are simulated cache results, with no measured FPS gain or Windows claim. The dirt course was excluded because the original and reordered versions both failed initial wheel contact at -0.120 m.

## Walking rig cache

Compared with 989f683b using the same fitted skeleton in one headless process on Linux. For Axel, Alma and Axel again, all joint transforms matched exactly across 120 gait updates per selection. Across 24 alternating-order pairs of 3,000 pose calls the median dropped from 6.44 to 5.22 microseconds per call. This measures script cost only. Both profile tests passed. All 16 non-menu PNGs matched byte for byte in software OpenGL. The menu captures differed across the frame but visual review found no change to the profile controls.

## Repeat character switches

The walker retains up to two fitted bodies until teardown. After both profiles have been used, one extra mesh, skeleton and its textures stay resident. The inactive body is hidden with processing disabled. Initial loading still imports each GLB once.

On Linux with Godot NG 26443087b, start on foot in a fresh profile with both fitted bodies. Disable game processing and alternate Axel and Alma 16 times. Time only the call to `_apply_player_appearance()` with `Time.get_ticks_usec()`. Excluding the first pair, the median fell from 51.25 ms at 2e506bae to 0.32 ms across 14 switches per build. This measures a headless CPU pause during selection. It does not measure continuous gameplay FPS.

The local portrait test passed with both bodies, neither portrait installed, and both heads with only Axel's fitted body. It checks reuse, inactive visibility and processing, fallback clothing and knee motion.

Linux software OpenGL produced byte-identical PNGs for six repeat walking views and two seated views at 900 × 760. Draw counts matched for these views. The startup menu captures differed before switching profiles. The same controls and portraits were visible in both.

## Walking joint references

Reuse the gait's torso, pelvis, limb and shoe references once the gait exists. Before the first step, resolve the same nodes directly. The fitted skeleton now uses the same thigh and shin lengths as the walking solver.

Compared with 9b1648c6 on the same actor in one Linux headless process, all bones matched exactly over 120 steps each for Axel, Alma and Axel again (0.042 m per step at 60 Hz). For each selection, alternate the order of eight pairs of 3,000 pose calls. The new path was faster in 24 of 24 pairs. Median time per call fell from 5.09 to 4.69 microseconds. The small CPU saving applies to fitted players on foot. It does not establish a frame rate change.

The local portrait, gait and ferry avatar change tests passed with fitted profiles. All six walking and two seated software OpenGL images matched byte for byte at 900 × 760.

## Fitted jacket colours

An optional Name-jacket.png under user://portraits identifies dyeable cloth. It must match the outfit's albedo UV layout and dimensions. White selects the outer garment, black protects skin, undershirts, denim and shoes. Replace or remove the mask when changing bodies. The two local masks were generated from rest-pose UV regions and fabric colour separation, then checked against the actual game models. Personal files stay outside Git. The shader supports a single surface with a normal map and packed roughness and metallic channels. No selection restores the imported material. The seated models retain their existing wardrobe logic.

The first yellow sweater test exposed trouser bleed. Tightening cyan selection and applying a smooth threshold to the filtered mask reduced it. Stock lapels are hidden on fitted walking bodies. The rear view exposed an opening under Axel's jaw. A scaled copy of the stock neck follows the walking pivot to fill the gap. The [ribbed collar reference](https://www2.hm.com/es_es/productpage.1238951003.html) informed the inspection of the neckline. The join still shows a skin-tone seam at close range.

Godot NG 26443087b on Linux software OpenGL, 900 × 760. Tested both boutique colours and all three bench colours for both players. Viewed yellow from the side and rear. Resetting returned byte-identical front images. Each front colour kept the same total draws as its default (Alma 1037, Axel 1064). The neck insert added two front draws compared with 1062 before the fix. Dye adds a filtered mask sample and retains one cached mask per dyed body. No FPS gain is claimed.

The local portrait test passed with stock models, fitted bodies without masks and fitted bodies with masks. Player gait and shopping centre checks also passed.

## Walking neckline

The [Velasca Atzara crew neck](https://eu.velasca.com/products/atzara-gc) provided a visual reference for where fabric meets skin. No reference pixels or private models are distributed. Removing the insert revealed a hole at the back. Rounded capsule trials covered it but bulged under the jaw. A smooth tapered insert on the original pivot now covers the angular patches across the nape and sides. Its skin material is independent of the stock figure. A thin line under the jaw and a small patch of the original outfit skin remain visible at extreme close range.

Godot NG 26443087b on Linux with llvmpipe, 900 × 760, 32 degree field of view, camera radius 0.68 m. Matched rear, right, front and left captures reported 177, 86, 346 and 280 draws both before and after. This checks draw counts only.
The local portrait checks passed with and without private models, including profile changes. The player gait test passed.
