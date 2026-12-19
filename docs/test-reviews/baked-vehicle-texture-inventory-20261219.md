# Baked vehicle image text: external image inventory (AMD, 19 December 2026)

This is an inventory of external images for the open vehicle-marking item in `docs/Arbetslista.md`; it does not mark the full item complete. The source list is `git ls-files vehicles environment characters | rg '\.(png|jpe?g|webp)$'`: 77 tracked image files at game revision `a24119a5`. All 77 were opened for visual inspection. The earlier name filter (`thumbnail`, `menu`, `reference`, `study`) excluded 38 images; those are now included. The exact file list appears below.

## Images inspected visually

| File | Visible content | Localization decision |
| --- | --- | --- |
| [`a_traktor_a_traktor_plate.png`](../../vehicles/a_traktor_a_traktor_plate.png) | Swedish-style registration `AXL 30A`, country mark `S` | Vehicle identity; keep stable across languages. |
| [`ambulance_ambulance_front_plate.png`](../../vehicles/ambulance_ambulance_front_plate.png) | Registration `AXL 310`, country mark `S` | Vehicle identity; keep stable. |
| [`sprintera_kebab_sprintera_plate.png`](../../vehicles/sprintera_kebab_sprintera_plate.png) | Registration `KEB 315`, country mark `S` | Vehicle identity; keep stable. |
| [`shopping_trike_Rear registration plate artwork.png`](../../vehicles/shopping_trike_Rear%20registration%20plate%20artwork.png) | Registration `SHP 073`, country mark `S` | Vehicle identity; keep stable. |
| [`shopping_trike_Norrsjö Shoppa rear badge artwork.png`](../../vehicles/shopping_trike_Norrsj%C3%B6%20Shoppa%20rear%20badge%20artwork.png) | `NORRSJÖ SHOPPA` | In-world model name; confirm intended naming policy before changing it. |
| [`porsje_917_Porsje 917 nose number 17.png`](../../vehicles/porsje_917_Porsje%20917%20nose%20number%2017.png) , [`porsje_917_917 flank racing paint.png`](../../vehicles/porsje_917_917%20flank%20racing%20paint.png) and [`porsje_917_917 fern green enamel.png`](../../vehicles/porsje_917_917%20fern%20green%20enamel.png) | Racing number `17` | Number, no translation. |
| [`merseda_maybar_Maybar digital instrument cluster graphics.png`](../../vehicles/merseda_maybar_Maybar%20digital%20instrument%20cluster%20graphics.png) and [`merseda_maybar_Maybar portrait centre display graphics.png`](../../vehicles/merseda_maybar_Maybar%20portrait%20centre%20display%20graphics.png) | Dial ticks, bars and route-like symbols; no readable words | No text to translate in these two images. |
| [`ambulans_9310.png`](../../vehicles/ambulans_9310.png) | Rendered ambulance with `AMBULANS` on its side | This image itself is Swedish. No direct source reference to this filename was found with `rg` outside import metadata and documentation; an embedded use still needs checking. |

## Additional external images

The remaining 67 files were opened at their native image resolution. Most are surface patterns, normal/roughness maps, landscape artwork or vehicle previews without readable words. [`vehicles/menu_thumbnails.png`](../../vehicles/menu_thumbnails.png) is an exception: its fixed atlas contains visible Swedish emergency and service markings, including `AMBULANS`, `POLIS` and `SJÖSTADEN`. [`scripts/main.gd`](../../scripts/main.gd) assigns this atlas to gallery buttons as 256 × 128 tiles. The separate [`vehicles/sandcat_thumbnail.png`](../../vehicles/sandcat_thumbnail.png) also visibly reads `POLIS` and is assigned as a gallery icon. [`vehicles/police_motorcycle_thumbnail.png`](../../vehicles/police_motorcycle_thumbnail.png) has small police lettering that needs an in-game legibility check. These are candidates for a locale-aware gallery image treatment; the translated button label does not change text baked into its icon. No gallery image was changed in this inventory.

The other inspected thumbnails, `mower_menu.png` and `luxury_suv_reference_study.png` had no clearly readable instruction or service word at the displayed image resolution. `town-map-aerial.jpg` and `vehicle_preview.png` similarly showed no readable wording at their native image resolution. Small decals visible only when rendered at a different scale or angle need a game-view review.

The live marking test in [`tests/vehicle_localization.gd`](../../tests/vehicle_localization.gd) already checks ambulance, police and other separate lettering meshes in seven languages, including their width on playable, parked and traffic models. This inventory does not repeat that runtime test or imply that all baked art is localized.

## Remaining work

Inspect textures embedded inside GLB models, small decals and instrument faces in actual game views at each supported language. Verify the gallery atlas and separate police thumbnails in-game at non-Swedish locales, then decide whether locale-specific icons or text-free renders are appropriate. Record any further readable instruction or service word that remains fixed to one language. The external-file review does not cover geometry-generated text or embedded GLB art.

## Exact external image files opened

All 77 paths below were viewed. They are listed for auditability; this is a visual screen, not proof that every small decal is legible in-game.

```text
environment/bredkronigt_lovtrad_distance.png
environment/cloud_density.png
environment/gran_distance.png
environment/lovtrad_distance.png
environment/rymdhamnen_Orbiter ceramic tile pattern.png
environment/town-map-aerial.jpg
vehicles/a_traktor_a_traktor_plate.png
vehicles/a_traktor_tractor_seat_corduroy.png
vehicles/adrio_matrex_thumbnail.png
vehicles/airstrim_globetour_thumbnail.png
vehicles/ambulance_ambulance_front_plate.png
vehicles/ambulans_9310.png
vehicles/articulated_dumper_thumbnail.png
vehicles/asphalt_paver_thumbnail.png
vehicles/aventaro_thumbnail.png
vehicles/bentli_continentale_thumbnail.png
vehicles/bucket_truck_thumbnail.png
vehicles/bulldozer_thumbnail.png
vehicles/chevray_g20_Canyon.png
vehicles/chevray_g20_thumbnail.png
vehicles/concrete_mixer_thumbnail.png
vehicles/concrete_pump_thumbnail.png
vehicles/container_truck_thumbnail.png
vehicles/doctor_suv_thumbnail.png
vehicles/farm_tractor_Dust on tread crowns.png
vehicles/farm_tractor_Weathered sidewall.png
vehicles/foord_t_thumbnail.png
vehicles/gullwing_thumbnail.png
vehicles/harly_thumbnail.png
vehicles/heavy_recovery_thumbnail.png
vehicles/hooklift_truck_thumbnail.png
vehicles/ladder_truck_thumbnail.png
vehicles/luxury_suv_reference_study.png
vehicles/menu_thumbnails.png
vehicles/merseda_maybar_Maybar digital instrument cluster graphics.png
vehicles/merseda_maybar_Maybar portrait centre display graphics.png
vehicles/merseda_maybar_thumbnail.png
vehicles/mower_menu.png
vehicles/multum_Multum woven seat insert.png
vehicles/peterbild_379_peterbild_intake_screen.png
vehicles/peterbild_379_peterbild_road_tread_normal.png
vehicles/peterbild_379_peterbild_tread_normal.png
vehicles/peterbild_379_thumbnail.png
vehicles/police_motorcycle_thumbnail.png
vehicles/porsje_911_turbo86_thumbnail.png
vehicles/porsje_917_917 concentric brake disc finish.png
vehicles/porsje_917_917 fern green enamel.png
vehicles/porsje_917_917 flank racing paint.png
vehicles/porsje_917_917 rear tread relief.png
vehicles/porsje_917_917 rear tread rubber.png
vehicles/porsje_917_Porsje 917 nose number 17.png
vehicles/porsje_917_thumbnail.png
vehicles/rally_coupe_Kvattro charcoal seat weave.png
vehicles/rally_coupe_Kvattro seat thread normal.png
vehicles/refuse_truck_Hopper directional wear.png
vehicles/road_marker_thumbnail.png
vehicles/road_mill_thumbnail.png
vehicles/sandcat_thumbnail.png
vehicles/shopping_trike_Rear registration plate artwork.png
vehicles/snow_blower_thumbnail.png
vehicles/sprintera_kebab_Repeating graphite seat weave.png
vehicles/sprintera_kebab_sprintera_plate.png
vehicles/street_sweeper_thumbnail.png
vehicles/teslo_sybertrak_Fine orbital stainless roughness.png
vehicles/teslo_sybertrak_Fine orbital stainless tangent normal.png
vehicles/teslo_sybertrak_thumbnail.png
vehicles/timber_truck_thumbnail.png
vehicles/tipper_Tailgate aggregate abrasion.png
vehicles/tipper_thumbnail.png
vehicles/tractor_snow_blade_Mouldboard directional wear.png
vehicles/tractor_snow_blade_Rubber edge road abrasion.png
vehicles/tram_saloon_Stockholm moquette.png
vehicles/vacuum_truck_thumbnail.png
vehicles/vehicle_preview.png
vehicles/viarello_huntsman_thumbnail.png
vehicles/willis_jip_thumbnail.png
vehicles/work_carrier_wheels_peterbild_road_tread_normal.png
```
