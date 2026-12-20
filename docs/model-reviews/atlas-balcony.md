# Atlasgårdens gatubalkonger

Bildreferenser för puts, smide och fönsterindelning var [Atlasgatan 3](https://historiskahem.se/objekt/sald-stockholm-vasastan-atlas-atlasgatan-3-obj18440_2133711318/) och [Norrbackagatan 24](https://historiskahem.se/objekt/sald-stockholm-vasastan-birkastan-norrbackagatan-24-OBJ18440_2031078217/) hos Historiska Hem. Modellen innehåller inga externa bilder.

Atlasgårdens mittaxel har fått tre balkonger över porten på fyravåningshusen. De avfasade stenplattorna är 2,56 m breda. Räckenas 25 ståndare går 10 mm ned i stenen och överliggaren går 30 mm in i fasaden. De glasade pardörrarna följer husets befintliga fönsterbelysning. Sten, räcken och dörrar ingår i husets befintliga materialytor. Lägsta undersida är 2,89 m över husets nollplan. Inga nya kollisioner eller ändrade gångvägar. Balkongerna är inte spelbara.

## Bygge och kontroll

Kör från projektroten med [Bob](https://github.com/Bndrwe/bob) 0.1.5 och Blender 5.3.1. Skriptet kombinerar profilerna i [atlas_balcony.pipe](../../tools/atlas_balcony.pipe) med ståndarna, bygger [Blender-modellen](../../source_blender/AtlasBalcony.blend) och exporterar två OBJ-filer med Y uppåt.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_atlas_balcony.py
blender -b source_blender/AtlasBalcony.blend -P .agents/skills/blender-asset-qa/scripts/qa_check.py -- --objects Slab Rail --profile game
```

Två byggen gav byteidentiska OBJ-filer. Blenderkontrollen gav 20 trianglar för Slab och 664 för Rail, båda slutna utan fel eller varningar. Fyra vyer granskades i färg och trådmodell. Ingen bildtid mättes.

Godot NG 4.8 a1e61e917 klarade street_addresses, south_quay, winter_facade_lights, building_occlusion och stockholm_occlusion_core med separata profiler. Det sista provets äldre referensfil saknades i Git. Den nya [referensfilen](../../tests/stockholm_geometry.json) innehåller aktuella ytkontrollsummor för tre och fyra våningar. Mot geometry-before.json i migreringsarkivets game-release-0-3-2 var båda Birkahusen oförändrade. Bara Atlasgårdens ytor 2–9 ändrades. Stommens trianglar och 18 cm marginal kontrollerades i tre rotationer. Stadsprovet täckte samtliga elva Stockholmshus.

I spelet granskades fasaderna vid (36, −66) och (−378, 17) via X11 på lokal AMD i dag- och nattljus samt med sommarregn. Vid det västra huset syntes regn, våt vägbana och i nattläget ljus genom nedre balkongens dörrar.

![Atlasgården västerut i nattläge](../verification/atlas-balcony-night.jpg)
