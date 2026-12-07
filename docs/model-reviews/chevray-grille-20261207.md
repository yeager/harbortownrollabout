# Chevray – öppen grill med djup och infästningar

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2.

## Referenser

- [Cars & Stripes G20-katalog, sida 66](https://www.cars-stripes.com/download/Chevrolet-GMCG20%201979-1996.pdf#page=66): sprängbild av grill 10-1977 för Chevrolet 1985–91, separata kromlister, horisontella ribbor och övre fästflikar. Bilden användes för konstruktionen.
- [GM-servicebulletin 91-439-10, november 1991](https://charm.li/Chevrolet/1986/G%2010%20Van%20V8-305%205.0L/Repair%20and%20Diagnosis/Technical%20Service%20Bulletins/All%20Technical%20Service%20Bulletins/Grille%20-%20%20Mounting%20Tab%20Breakage/): identifierar kromgrillen 15553636 för Chevrolet 1985–91 och beskriver infästning mot övre kylartvärbalk samt nedre frontpanel.
- [Katalogpost för 15553636](https://www.gmpartsgiant.com/parts/gm-grille-asm-rad-15553636.html): variantkontroll. De angivna måtten för hela enheten har inte använts som mått på enbart mittgallret.

## Ändring

Den solida kromplattan och det platta svarta fältet har ersatts av en öppen kromram, urtag genom karossen, matt kanal, tre vertikala ribbstöd och en försänkt kylaryta med 32 slutna lameller. De fem kromribborna behålls och ansluter till ramens sidor. Fyra övre och två undre flikar ligger bakom frontplåten, med separata synliga fästelement på ramen. Det egna kopparfärgade emblemet har flyttats 10 mm inåt för kontakt med ribborna.

Ramen, karossurtaget och kanalen fick olika öppningsmått efter att första kontrollen hittade sammanfallande innerväggar. Dessa överlappningar och det lösa emblemet är rättade.

Ett strålprov mellan ribborna vid x=0,20 och z=0,956 m träffade tidigare den svarta skivan vid y=−2,625 m. Det träffar nu kylarytans bakstycke vid y=−2,353 m, alltså 272 mm längre in. Provet gäller denna öppna punkt, inte alla ribbor eller hela frontens fria luftarea. [Mätning](chevray-grille-20261207/recess-depth.json)

Kylarytan och fästpunkternas mått är modellerade uppskattningar. Detta är inte en måttriktig CAD-rekonstruktion av reservdelen.

## Teknisk kontroll

- Källmodell: 0 fel och 65 varningar. 51 rapporter om plana n-gon-ändytor och 14 dolda kontaktytor vid monterade delar. De accepteras i denna statiska hårdytmodell.
- Återimporterad GLB: 0 fel och 169 varningar. 155 rapporter om delade normal-/UV-hörn samt samma 14 dolda kontaktytor. Accepterade exportskarvar och monteringskontakter; inga rapporterade z-fighting- eller lösdelsfel kvarstår.
- 154 meshresurser, 157 instanser, 84 306 trianglar, 17 material, 2 522 572 byte GLB.
- Nedre kaross: 998 trianglar. Grillram: 256. Kanal: 264. Samtliga 32 kylarribbor delar ett mesh med 384 trianglar. Bakstycke: 188. Varje övre flik: 188 och fästelement: 220. Alla objekts individuella statistik finns i QA-filerna.

[Käll-QA](chevray-grille-20261207/source-qa.json) · [GLB-QA](chevray-grille-20261207/glb-qa.json)

![Materialvy](chevray-grille-20261207/material.png)
![Separata delar](chevray-grille-20261207/random.png)
![Trådnät](chevray-grille-20261207/wire.png)

## Bedömning

Öppningen, innerväggarna, det försänkta bakstycket och monteringsstöden ger en tydligare konstruktion i närbild. Konstruktion höjs från 23 till 24/25. Form 24/25, material 18/20, detaljer 17/20 och funktion 9/10 kvarstår: totalt **92/100** enligt befintlig skala.

Kupéns enkla stolsformer och instrumentpanel, tunn sidodekor, undersidans detaljer och optikens ljusspridning behöver fortsatt arbete. Små skruvar saknar drivspår. Modellen når inte 99/100.

## Godot-kontroll

Det ordinarie gallerikörprovet för Chevray passerade start från fordonsmenyn, framåt, styrning, bromsning, backning samt dag-/nattljus och blinkers med färsk sparprofil. Bildtagningen i huvudscenen avslutades med exitkod 0. Två fasta dagsljusvyer jämförs före/efter. Nattbilden visar endast slutmodellen.

![Front före och efter](chevray-grille-20261207/front-day-comparison.jpg)
![Grill före och efter](chevray-grille-20261207/grille-close-comparison.jpg)
![Slutmodell nattetid](chevray-grille-20261207/grille-night.jpg)
