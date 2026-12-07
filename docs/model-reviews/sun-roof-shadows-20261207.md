# Solskuggor – ränder på fordonstak

Granskning 2026-12-07 i Godot 4.8 RC 2, Compatibility, Radeon Renoir/Mesa. Ingen fordonsmodell eller material har ändrats.

## Referenser

- [Godot, ljus och skuggor](https://docs.godotengine.org/en/latest/tutorials/3d/lights_and_shadows.html): självskuggning, omvänd culling och bias.
- [Godot, Light3D](https://docs.godotengine.org/en/4.5/classes/class_light3d.html#class-light3d-property-shadow-reverse-cull-face): egenskapen som vänder skuggkartans culling.

## Diagnos och korrigering

Efter korrigeringen av gatlyktornas sidoband fanns ränder kvar på Sprinterans tak och huv i den breda nattvyn. Ett separat prov stängde av solens och gatlyktornas skuggor var för sig. Takränderna försvann med solskuggorna av och återkom med enbart solskuggorna på. Solen hade bias 0,1, normalbias 2,0 och vanlig culling.

Solen använder nu `shadow_reverse_cull_face = true`. Det tar bort den observerade självskuggningen på de slutna taken och behåller skuggorna på marken. Enbart höjning av bias till 0,3 löste inte takränderna i samma jämförelse. Bias, normalbias, solens riktning, energi, molnstyrning, skuggupplösning och skuggräckvidd är oförändrade. Gatlyktornas tidigare korrigering är kvar.

## Upprepa bildkontrollen

Det nya verktyget `tools/review_sun_shadows.gd` tar före/efter-bilder från tre kameror i fyra ljuslägen. Före-vyn stänger endast av solens omvända culling; efter-vyn använder spelets normala inställning. Både sol- och gatlykteskuggor förblir på. Verktyget sparar även motorversion, renderer, energier, rotationer, bias och räckvidd i `report.json`.

Kör från projektroten med en ny testprofil:

```sh
XDG_DATA_HOME="$(mktemp -d "$PWD/.cache/sun-shadow.XXXXXX")" \
SHADOW_REVIEW_OUT="$PWD/.cache/sun-shadow-review" \
godot-4.8 --path . --script res://tools/review_sun_shadows.gd
```

Verktyget kräver grafisk rendering. Bilderna behöver granskas visuellt; scenariot avgör inte bildkvalitet automatiskt.

## Bedömning

Sprinterans betyg kvarstår på **92/100** (21 + 25 + 18 + 20 + 8). Korrigerad ljussättning ersätter inte återstående form- och detaljarbete: förenklad lampoptik, grova infattningar, karossbredd, spegelplacering och upphöjd dekor. Målet 99/100 är inte uppnått.

Omvänd culling behöver fortsatt bedömas vid ensidiga tunna ytor. Detta pass omfattar de dokumenterade kamerorna och ljuslägena, inte varje objekt i staden eller andra grafikbackends.

## Verifierat resultat

Det grafiska granskningsverktyget avslutades med exitkod 0. Tolv kameror/ljuslägen gav 24 jämförbara bilder: Sprinteran, akutläkarbilen och stadsvyn under dag, natt, automatisk morgon och automatisk kväll. De observerade takränderna försvann och markskuggorna är kvar. Ordinarie `tests/weather_transition.gd` passerade med ny testprofil, inklusive snörensning utanför vintern och solens automatiska rörelse. Ingen körfunktion eller översättning ändrades.

[Motor- och ljusdata](sun-roof-shadows-20261207/report.json) · [Grafiskt prov](sun-roof-shadows-20261207/final.log) · [Väderprov](sun-roof-shadows-20261207/weather.log)

![Dag, före överst](sun-roof-shadows-20261207/day.jpg)
![Natt, före överst](sun-roof-shadows-20261207/night.jpg)
![Morgon, före överst](sun-roof-shadows-20261207/morning.jpg)
![Kväll, före överst](sun-roof-shadows-20261207/evening.jpg)
