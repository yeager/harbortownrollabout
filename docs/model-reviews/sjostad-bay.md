# Sjöstadshusens landsida

Bildreferenser för fönsternischer, vertikal indelning och växling mellan puts och trä var [HG7, DinellJohansson, foto Mikael Olsson](https://divisare.com/projects/496568-dinelljohansson-mikael-olsson-hg7) och [Hammarby gård, Brunnberg & Forshed](https://www.brunnbergoforshed.se/hammarby-gard/). Inga externa bilder ingår i modellen.

Glasets baksida låg 356,5 mm utanför stommen. Tre rader av fasetterade burspråk bär nu övervåningarnas fönster. Fönsternischen är 160 mm djup. Mittpartiet följer husets accentfärg. Bottenvåningens mittfönster ersattes av en träskärm med fästband för adresskylten. Dubblerad framkant på fönsterblecken togs bort. Burspråken använder husets befintliga material och samlas i samma meshytor. Placeringar och kollisioner är oförändrade.

## Bygg om modellen

Kör från projektroten med [Bob](https://github.com/Bndrwe/bob) 0.1.5 och Blender 5.3.1 i sökvägen. [Byggskriptet](../../tools/build_sjostad_bay.py) läser [Bob-källan](../../tools/sjostad_bay.pipe) och skriver över [Blender-modellen](../../source_blender/SjostadBay.blend) och [spelets OBJ-fil](../../environment/sjostad_bay.obj).

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_sjostad_bay.py
blender -b source_blender/SjostadBay.blend --python-exit-code 1 -P .agents/skills/blender-asset-qa/scripts/qa_check.py -- --objects Bay --profile game
```

## Verifiering

Ombyggnaden gav en byteidentisk OBJ-fil. Blender 5.3.1 importerade OBJ med Y framåt och Z uppåt. Efter triangulering och UV-projektion exporterades modellen med Y uppåt. Blenderkontrollen av Bay gav 16 hörn, 28 trianglar, ett slutet skal och inga fel eller varningar. Fyra vyer granskades i både färg och trådmodell.

Godot NG 4.8 a1e61e917 kontrollerade nischdjupet med en stråle mot importerad geometri och avståndet till glasets baksida för 100 rutor i fyra provhus med tre till sex våningar. Alla låg inom 1 mm. street_addresses, south_quay och winter_facade_lights passerade. Stockholmshusen ändrades inte. stockholm_occlusion_core saknar geometry-before.json i arbetskopian. En kopia av testet med enbart sökvägen ändrad till migreringsarkivets game-release-0-3-2 passerade för fyra varianter.

Strandgatan 3 granskades i spelet på lokal AMD via X11 i dagsljus, mörker och sommarregn med våt mark. Skylten sitter framför träpanelen och de upplysta rummen syns på natten. Inget prestandamått togs.

![Strandgatan 3 med belysta burspråk och adresskylt i nattläge](../verification/sjostad-bay-night.jpg)
