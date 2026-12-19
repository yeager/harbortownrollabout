# Baked vehicle image text: initial inventory (AMD, 19 December 2026)

This is a scoped inventory for the open vehicle-marking item in `docs/Arbetslista.md`. It does not mark the full item complete. The source list is `git ls-files vehicles environment characters | rg '\.(png|jpe?g|webp)$'`: 77 tracked image files at game revision `a24119a5`. Excluding paths containing `thumbnail`, `menu`, `reference`, or `study` leaves 39 candidates for model/material images. These name filters are only a way to narrow inspection; they do not prove that excluded images lack text.

## Images inspected visually

| File | Visible content | Localization decision |
| --- | --- | --- |
| [`a_traktor_a_traktor_plate.png`](../../vehicles/a_traktor_a_traktor_plate.png) | Swedish-style registration `AXL 30A`, country mark `S` | Vehicle identity; keep stable across languages. |
| [`ambulance_ambulance_front_plate.png`](../../vehicles/ambulance_ambulance_front_plate.png) | Registration `AXL 310`, country mark `S` | Vehicle identity; keep stable. |
| [`sprintera_kebab_sprintera_plate.png`](../../vehicles/sprintera_kebab_sprintera_plate.png) | Registration `KEB 315`, country mark `S` | Vehicle identity; keep stable. |
| [`shopping_trike_Rear registration plate artwork.png`](../../vehicles/shopping_trike_Rear%20registration%20plate%20artwork.png) | Registration `SHP 073`, country mark `S` | Vehicle identity; keep stable. |
| [`shopping_trike_Norrsjö Shoppa rear badge artwork.png`](../../vehicles/shopping_trike_Norrsj%C3%B6%20Shoppa%20rear%20badge%20artwork.png) | `NORRSJÖ SHOPPA` | In-world model name; confirm intended naming policy before changing it. |
| [`porsje_917_Porsje 917 nose number 17.png`](../../vehicles/porsje_917_Porsje%20917%20nose%20number%2017.png) and [`porsje_917_917 flank racing paint.png`](../../vehicles/porsje_917_917%20flank%20racing%20paint.png) | Racing number `17` | Number, no translation. |
| [`merseda_maybar_Maybar digital instrument cluster graphics.png`](../../vehicles/merseda_maybar_Maybar%20digital%20instrument%20cluster%20graphics.png) and [`merseda_maybar_Maybar portrait centre display graphics.png`](../../vehicles/merseda_maybar_Maybar%20portrait%20centre%20display%20graphics.png) | Dial ticks, bars and route-like symbols; no readable words | No text to translate in these two images. |
| [`ambulans_9310.png`](../../vehicles/ambulans_9310.png) | Rendered ambulance with `AMBULANS` on its side | This image itself is Swedish. No direct source reference to this filename was found with `rg` outside import metadata and documentation; a generated preview or embedded use still needs checking. |

The live marking test in [`tests/vehicle_localization.gd`](../../tests/vehicle_localization.gd) already checks ambulance, police and other separate lettering meshes in seven languages, including their width on playable, parked and traffic models. This inventory does not repeat that runtime test or imply that all baked art is localized.

## Remaining work

Inspect the other tracked image assets, including thumbnail/menu images excluded by the name filter, and textures embedded inside GLB models. Check small decals and instrument faces in actual game views at each supported language, since a file-name scan cannot find text baked into a GLB or drawn by geometry. Record any readable instruction or service word that remains fixed to one language, then replace that specific marking with a localized mesh or locale-specific image and run the relevant visual and localization tests.
