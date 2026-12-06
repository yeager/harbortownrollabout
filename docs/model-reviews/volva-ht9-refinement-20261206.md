# Volva HT-9: front och kaross, 6 december 2026

Modellen är ett parkerat akutläkarfordon vid sjukhuset. Betyget går från 78 till **80/100** efter lampförbättringen och behålls på 80 efter karossuppföljningen. Delbetyg: form 20/25, utformning 21/25, ytor 16/20, närbild 15/20 och spelvy 8/10. Målet 99 är inte uppnått.

## Ändringar

Utstickande blocklampor ersätts med svepta, avsmalnande hus som följer framskärmarna. Karossen har riktiga urtag bakom lamporna. Varje sida har tre reflektorkammare, separata ljuselement, en grenad ljusledare och en tunn ytterlins. Närbildsgranskningen fångade kaross som först skymde reflektorerna; detta korrigerades. Urtagskonturen undviker även två små trianglar som gav överlappningsfynd vid återimport.

Huv och hörn har fler formgivna tvärsnitt. Monoton kubisk interpolation behåller dimensionerna vid modellens uppmätta stationer. Sidotexten är vänd utåt och rättvänd. Källan är `tools/build_doctor_suv.py`, den redigerbara modellen `source_blender/doctor_suv.blend` och runtime-modellen `vehicles/doctor_suv.glb`.

## Verifiering

- Blender 5.3: källkontroll utan fel, 24 varningar. Fyra oanvända materialplatser från skäroperationer accepteras i källan; de används inte av runtime-exporten. 20 dolda kontaktytor gäller dekor mot kaross och nav mot däck och återstår att optimera.
- Slutlig GLB-återimport med ordinarie 1 mm överlappningstolerans: 249 nätdelar, 65 209 trianglar, noll fel och 269 varningar. 249 varningar gäller delade UV-/normalhörn och 20 gäller dolda kontaktytor. Inga lösa hörn rapporteras. [Alla mätvärden och trianglar per nätdel](volva-ht9-body-qa.json).
- Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Godot 4.8 RC 2 granskades framifrån, bakifrån, i lampnärbild och från kupén med isolerade spardata. Yttermått: 5,090 × 2,151 × 1,871 m.
- `tests/hospital_handoff.gd` passerade: ambulansen lämnade patienten en gång och fick ett kvitto. Python-syntax och ändringarnas blanksteg kontrollerades.

Bilen är parkerad. Lampor, dörrar och kupéreglage är statiska. Den är inte provkörd som körbart fordon. Frontens nedre luftintag och stötfångare är fortfarande för enkla. Kupé, nedre baklampor, panelindelning och material behöver mer arbete.

## Bildbevis

[Före lampändringen](../screenshots/model-survey/volva-ht9-front-before-20261206.png) · [Slutlig spelvy](../screenshots/model-survey/volva-ht9-body-after-20261206.png) · [Slutlig närbild](../screenshots/model-survey/volva-ht9-body-close-20261206.png).

## Oberoende referenser

- [Originalstrålkastare 2019–2020](https://www.ebay.com/itm/296292755322).
- [Reservdelsbilder för strålkastare 2020](https://www.ebay.com/b/Headlight-Assemblies-for-2020-Volvo-XC90/33710/bn_7119365820).
- [Akutläkarbil och varningsutrustning](https://standbygroup.com/se/referenser/volvo-xc90-akutlakarbil/).
- [Främre stötfångarkåpa 40000329 för 2020–2022](https://www.volvodealerparts.com/oem-parts/volvo-bumper-cover-40000329).

Referenserna vägleder form och komponentindelning. Ingen reservdelsbild eller tillverkarlogotyp har lagts i spelet. Artikelnumret innebär inte att spelgeometrin är en exakt reproduktion.
