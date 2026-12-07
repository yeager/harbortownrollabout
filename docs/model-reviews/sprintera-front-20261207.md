# Sprintera – flackare huv och ytpassade framlampor

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2. Bilen är parkerad i huvudscenen.

## Referenser

- [Reservdelskatalog för 2019 Sprinter, halogen- och LED-lampornas delar](https://www.mbpartsgiant.com/parts-list/2019-mercedes_benz-sprinter_1500/headlights-lighting/headlamp-components): separata lamphus, ljuskällor, socklar, bakstycken och fästen. Katalogen skiljer på halogen och LED; spelmodellens tidigare namn ”Swept LED headlamp” har tagits bort.
- [Fristående halogenstrålkastare A9109060400, flera vinklar](https://octopus-center.com/mercedes-benz/20627-mercedes-sprinter-w907-w910-right-halogen-headlight-2019-2021-a9109060400-9109060400-90139098ae-usa): transparent ytterglas, reflektorer och svept ytterkontur. Den amerikanska varianten har annan detaljutformning; den används som konstruktionsreferens, inte som exakt svensk förebild.
- [2020 Sprinter 315, helfordonsbilder](https://www.ebay.co.uk/itm/358217897628): högre huvframkant och flackare huvprofil än spelmodellens tidigare form. Måtten nedan är modelländringar, inte uppmätningar av referensfordonet.

## Ändring

Huvens fem främsta tvärsnitt har höjts successivt. Vid främsta stationen har takpunkten höjts från 1,034 till 1,195 m och skuldran från 0,956 till 1,140 m. Bakre huvstation, vindruta, kupé, hjulcentrum och hjulbas är oförändrade. Resultatet är en flackare huv och en högre nos.

De utskjutande rektangulära ljusblocken har ersatts av svepta lampor. Alla konturer projiceras mot den ännu oskurna karossen. Varje enhet har ett urtag i karossen, ett slutet svart hus med öppet centrum, ett 7 mm tjockt separat transparent ytterglas, en försänkt aluminiumreflektor och en liten ljuskälla. Ljuskällans emission kommer från spelets befintliga lampmaterial; hela glaset lyser inte längre vitt.

Det är en förenklad lampmodell med en reflektorskål per sida. Två optiska kammare, separat körriktningsvisare, optiska räfflor, bakre servicekåpor och originalets fästen är inte modellerade. Ingen ny ljuskägla, styrning eller körfunktion ingår.

## Geometri och export

En första export hade tre skarvar med fyra anslutande ytor vid lamputtagen. Den avslutande sammanfogningen var för grov för de närliggande snittytorna. Radien har minskats från 0,4 till 0,05 mm för den sista karossrensningen. En därefter nästan nollstor triangel tas bort efter trianguleringen. Slutmodellen har inga öppna, icke-manifold eller inkonsekvent riktade karosskanter.

- Källmodell: **0 fel, 56 varningar**: 32 plana n-gon-rapporter, 12 rapporter om delade hörn, 11 dolda kontaktytor och det tidigare inneslutna höga bromsljuset. Ändlock och avsiktliga möten mellan glas/hus, reflektor/hus och ljuskälla/reflektor accepteras. Bromsljusets synlighet är fortsatt en brist.
- Återimporterad GLB: **0 fel, 159 varningar**: 147 rapporter om delade normal-/UV-hörn och 12 dolda kontaktytor. Inga UV-varningar.
- **147 meshresurser/instanser, 55 398 trianglar, 16 material, 2 330 360 byte**. Före: 143, 54 052, 14 och 2 272 952 byte.
- Kaross: 16 668 trianglar. Per sida: lamphus 312, glas 116, reflektorskål 310 och ljuskälla 188. Delvärden finns i QA-filerna.

[Käll-QA](sprintera-front-20261207/source-qa.json) · [GLB-QA](sprintera-front-20261207/glb-qa.json)

![Lampornas material](sprintera-front-20261207/assembly-material.png)
![Separata delar](sprintera-front-20261207/assembly-random.png)
![Trådnät](sprintera-front-20261207/assembly-wire.png)
![Helhetsform](sprintera-front-20261207/material.png)

Det ordinarie dekorprovet passerade för båda sidor på alla sju språk. Godot-import och slutlig bildtagning i huvudscenen avslutades med exitkod 0. Tre fasta kameror jämför samma placering före/efter. Nattvyn visar den lilla ljuskällan bakom glaset.

## Bedömning

Betyget kvarstår på **92/100** enligt befintlig skala: form 21/25, konstruktion 25/25, material 18/20, detaljer 20/20 och funktion 8/10. Den höjda nosen och de infällda lamporna rättar tydliga avvikelser, men grova infattningar, förenklad optik, skuggning kring snitten, karossbredd, spegelplacering och upphöjd dekor gör att ingen ytterligare höjning sätts i detta pass. De höga historiska delbetygen innebär inte att allt detaljarbete är färdigt. Målet 99/100 är inte uppnått.

![Helhet före och efter](sprintera-front-20261207/comparison-0.jpg)
![Höger framhörn](sprintera-front-20261207/comparison-1.jpg)
![Vänster framhörn](sprintera-front-20261207/comparison-2.jpg)
![Natt](sprintera-front-20261207/night-front.png)
