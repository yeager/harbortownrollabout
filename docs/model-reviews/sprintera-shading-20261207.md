# Sprintera – jämnare karosskuggning

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2.

## Referenser

- [Blender 5.3, skuggning och Smooth by Angle](https://docs.blender.org/manual/de/5.3/scene_layout/object/editing/shading.html): interpolerade normaler och vinkelbaserade skarpa kanter.
- [Sprinter 315, helfordonsbilder](https://www.ebay.co.uk/itm/358217897628): karossens breda sammanhängande lackytor som visuell referens. Inga nya dimensioner har hämtats från bilderna.

## Ändring och kontroll

Karossen hade 12 556 utjämnade och 4 112 platta trianglar efter snittoperationerna. Nu är alla 16 668 karosstrianglar utjämnade, med 4 026 skarpa kanter där vinkeln mellan ytorna är minst 35 grader. Vinkeln är ett modellval och ingen fysisk materialparameter.

Vertexpositioner, ytornas index och UV-koordinater i källkarossen är exakt identiska före/efter enligt separata SHA-256-jämförelser. [Jämförelsedata](sprintera-shading-20261207/invariants.json). Ingen extra geometri, ny lack eller ändring av världens ljus ingår.

- Källmodell: **0 fel, 56 varningar**. 32 plana n-gon-rapporter, 12 rapporter om delade hörn, 11 dolda kontaktytor och det tidigare inneslutna höga bromsljuset. Ändlock och avsiktliga sammanfogningar accepteras; bromsljusets synlighet återstår.
- Återimporterad GLB: **0 fel, 159 varningar**. 147 rapporter om delade normal-/UV-hörn och 12 dolda kontaktytor. Inga UV-varningar.
- Export: **147 meshresurser/instanser, 55 398 trianglar, 16 material, 2 233 176 byte**. Antalen är oförändrade; föregående GLB var 2 330 360 byte. Färre hörn behöver separata normalvärden i exporten.
- Källkarossen och hela exporten har granskats från fyra vinklar i material-, del- och trådnätsvyer. Godot-import och före/efter-bildtagning i huvudscenen avslutades med exitkod 0. Bilen är fortfarande en parkerad modell.

[Käll-QA](sprintera-shading-20261207/source-qa.json) · [GLB-QA](sprintera-shading-20261207/glb-qa.json)

![Källkaross](sprintera-shading-20261207/body-material.png)
![Källkarossens trådnät](sprintera-shading-20261207/body-wire.png)
![Återimporterad modell](sprintera-shading-20261207/material.png)

## Bedömning

De triangelformade reflexerna på nosen försvinner i samma nattljus. De horisontella banden på sidan kvarstår och ska inte redovisas som rättade av denna normaländring. Förenklad lampoptik, grova infattningar, karossbredd, spegelplacering och upphöjd dekor återstår också.

Betyget kvarstår på **92/100**: form 21/25, konstruktion 25/25, material 18/20, detaljer 20/20 och funktion 8/10 enligt befintlig skala. Förbättringen av normalerna räcker inte för en höjning av helhetsbetyget. Målet 99/100 är inte uppnått.

![Dagsljus](sprintera-shading-20261207/comparison-day.jpg)
![Natt](sprintera-shading-20261207/comparison-night.jpg)

## Separat diagnos av sidobanden

Ett andra körprov i samma huvudscen avslutades med exitkod 0. Kameran och modellen stod stilla. Banden fanns kvar med solens skuggor avstängda, men försvann när även de övriga ljuskällornas skuggor stängdes av. Det visar att lokala ljusskuggor orsakar sidobanden i denna vy. Ljusinställningarna ändrades endast i provet; spelets ljuskod är oförändrad. Korrekt skuggbias och kontakt behöver undersökas separat, så att de riktiga skuggorna kan behållas.

![Solskuggor av; banden kvar](sprintera-shading-20261207/diagnostic-no-sun-shadow.png)
![Alla ljusskuggor av; banden borta](sprintera-shading-20261207/diagnostic-no-shadows.png)
