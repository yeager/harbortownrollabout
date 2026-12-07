# Sprintera – högre, formade sidofönster

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2. Bilen är parkerad i huvudscenen.

## Referenser

- [Sprinter-broschyren, mars 2020, sida 23](https://globalvans.co.uk/avm/images/vans/MEZF/Mercedes-Benz%20Sprinter%20brochure%20March%202020.pdf#page=23): sidovy och förhållandet mellan vindruta, A-stolpe och dörrglas. Ritningens längre L3-kaross används inte som exakt måttmall för hela spelmodellen.
- [Mercedes-Benz reservdelskatalog, främre dörrglas](https://mbparts.mbusa.com/v-2019-mercedes-benz-sprinter-3500xd--base--3-0l-v6-diesel/body--glass-front-door): rörligt vänsterglas 906725021064, högerglas 906725031064 samt fast vänsterglas 910-725-10-00 och högerglas 9107251100. Delnumren dokumenterar uppdelningen, inte uppmätta glasmått.
- [Fast vänsterglas 910-725-10-00](https://www.mbpartsgiant.com/genuine/mercedes-benz~vent-glass~9107251000): separat katalogpost som stöd för den främre triangeldelen.

## Ändring och avgränsning

De tidigare låga rektangulära rutorna har ersatts av 0,77 m höga konturer med lutande framkant och rundade hörn. Glas och sammanhängande svart infattning projiceras mot karossens yta. Dörrspringan har höjts och följer fönstret. Kupéurtaget har smalnats från 1,894 till 1,810 m för att lämna material bakom övre dörramen.

Glaset är en sluten, 8 mm tjock modell med separat svart avdelare för den främre triangeldelen. Den är fortfarande en sammanhängande glasskiva bakom avdelaren och har ingen hissfunktion. Detta är en formförbättring, inte en exakt kopia av reservdelen.

## Kontroll

- Källmodell: 0 fel och 47 varningar. 28 plana n-gon-rapporter, 12 rapporter om delade hörn i äldre sammansatta delar, 6 dolda kontaktytor och det tidigare inneslutna höga bromsljuset. Dessa accepteras för denna ändring; bromsljusets synlighet är fortsatt en brist.
- Återimporterad GLB: 0 fel och 149 varningar, varav 142 gäller avsiktligt delade normal-/UV-hörn och 7 dolda kontaktytor. En första export hade 16 kollapsade UV-trianglar på avdelaren. Den har byggts om med ett sammanhängande UV-band och kontrollen passerar nu.
- 142 meshresurser/instanser, 48 604 trianglar, 12 material, 2 007 132 byte GLB.
- Kaross: 16 192 trianglar. Vartdera sidoglaset: 284, infattning: 576 och avdelare: 212. Individuella objektvärden finns i QA-filerna.

[Käll-QA](sprintera-sideglass-20261207/source-qa.json) · [GLB-QA](sprintera-sideglass-20261207/glb-qa.json)

![Materialvy](sprintera-sideglass-20261207/material.png)
![Separata delar](sprintera-sideglass-20261207/random.png)
![Trådnät](sprintera-sideglass-20261207/wire.png)

## Bedömning

Den högre, lutande glasytan rättar en tydlig avvikelse som syntes även på normalt spelavstånd. Form höjs från 20 till 21 av 25. Övriga delbetyg kvarstår: konstruktion 25/25, material 18/20, detaljer 20/20 och funktion 8/10. Totalt **92/100** enligt befintlig skala.

Fronten, den långa huvens proportioner, lampornas passform, för stor karossbredd och för bred spegelplacering behöver fortfarande förbättras. Dekorfältet är upphöjt. Kupén är synlig, men ingen förare eller ny körfunktion har lagts till. Modellen når inte 99/100.

Det ordinarie dekorprovet passerade för båda sidor på alla sju språk. Bildtagningen i huvudscenen avslutades med exitkod 0. Tre fasta kameror visar samma placering före och efter ändringen.

![Framifrån före och efter](sprintera-sideglass-20261207/comparison-0.jpg)
![Bakifrån före och efter](sprintera-sideglass-20261207/comparison-1.jpg)
![Hytt före och efter](sprintera-sideglass-20261207/comparison-2.jpg)
