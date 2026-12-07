# HT-9: formade framstolar

Granskning 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2. **92/100**, från 91: form 24 + konstruktion 23 + material 18 + detaljer 19 + spelanpassning 8. Form höjs ett steg för dynornas och ryggstödens tydligare konturer, verifierade i jämförbara spelbilder.

## Referenser

- [Weber Brothers, framstol från XC90 Momentum 2018, artikel 1000907855](https://www.weberbrothersauto.com/product/seat-front-1000907855-za051/): svart konstläderstol med formade sido- och axelstöd, nackskydd och synlig undre mekanik. Produktbilden granskades i webbläsaren. Skador, slitage och tillverkarlogotyper kopieras inte.
- [Tillverkarbroschyr modellår 2018](https://s3.amazonaws.com/cdn.autoipacket.com/brochures/volvo/2018/volvo-2018-xc90-brochure-v1.pdf#page=24): olika Comfort-/Contour-stolalternativ. Referensen styr grundtyp, inte exakt utrustningsnivå för den avbildade akutläkarbilen.
- [Reservdelskatalog, främre stolens komponenter](https://www.volvopartscounter.com/v-2018-volvo-xc90--t8-momentum--2-0l-l4-plug-in-hybrid-ev-gas-ph/body--front-seat-components): uppdelning mellan stomme, klädsel, dyna och nackskydd. Modellens mått är visuella val i befintlig kupé, inte uppmätta reservdelsmått.

## Ändring

Två framstolar ersätter tidigare dyn- och ryggstödsblock med slutna loftade profiler. Dynan har upphöjda sidostöd och rundad framkant. Ryggstödet har svankform, sidostöd och ett smalare övre axelparti. En tillämpad subdivisionsnivå mjukar upp ytorna. Nackskyddet behåller tidigare mått men får samma material som sidoklädseln. Två skenor och en undre kåpa per stol ansluter stolen till golvet.

Sidoklädselns linjära grundfärg är (0,035; 0,039; 0,043), metallfaktor 0 och ytjämnhet 0,58. Mittfältet har (0,045; 0,048; 0,052), metallfaktor 0 och ytjämnhet 0,70. Detta skiljer frontklädsel från golv och äldre textil utan att ändra övriga kupématerial.

Första spelgranskningen visade för stor glipa mellan ryggstöd och dyna, trots godkänd automatisk kontaktkontroll. De två lägsta ryggprofilerna sänktes från 0,973/0,995 m till 0,940/0,968 m. Slutbilder från två håll visar att den stora glipan är rättad.

## Verifiering

- Källmodell: 0 fel och 24 accepterade varningar: fyra äldre oanvända materialplatser och 20 dolda monteringskontakter.
- Återimporterad slutlig GLB: 0 fel och 119 accepterade varningar: 64 normal-/UV-delningar, 35 staplade UV-rapporter på materialbatcher utan bildtexturer och 20 dolda monteringskontakter. Källans UV ska användas vid framtida unik texturbakning.
- Källans individuella delar per framstol: dyna 660 trianglar, ryggstöd 900, nackskydd 188, två skenor à 188 och undre kåpa 188.
- Export: 64 meshresurser och instanser, 176 278 trianglar, 31 material och 12 841 116 byte. Före ändringen: 59 resurser, 172 782 trianglar, 29 material och 12 586 904 byte. Ökning 3 496 trianglar och 254 212 byte.
- Yttermått före och efter är identiska: cirka 5,0660 × 2,1456 × 1,8705 m. Båda backspeglarnas tidigare uppmätta 4 mm-försänkning är kvar.
- HT-9 är en parkerad modell. Kupén granskas tom; ingen sittande förare eller ny körfunktion har verifierats i detta pass.

- Material-, slumpfärgs- och tunntrådsvyer av både framstolarna och helheten granskade. Godot-import och slutlig bildtagning passerade med exitkod 0 och färska profiler. Tre före/efter-vyer visar båda frontryggstöden och den rättade anslutningen mot dynorna. De diagonala ljusa stråken är miljöreflexer och inte modellerade sömmar.

[QA, mått och bilder](volva-ht9-front-seats-qa/) sparas med granskningen.

## Kvarvarande arbete

Klädseln saknar sömmar och bildbaserad läderstruktur. Stolarna saknar justeringsreglage, säkerhetsbälten och detaljerad underliggande mekanik. Bakre säten behåller tidigare blockform. Referensbilens exakta stolvariant och alla mått är inte fastställda. Målet 99/100 är inte uppnått.

## Bilder

![Kupé jämförelse](volva-ht9-front-seats-qa/comparison-0.jpg)

![Dyna och ryggstöd](volva-ht9-front-seats-qa/comparison-1.jpg)

![Stolar bakifrån](volva-ht9-front-seats-qa/comparison-2.jpg)

![Stolarnas material](volva-ht9-front-seats-qa/seats-material_three_quarter.jpg)

![Stolarnas delar](volva-ht9-front-seats-qa/seats-random_three_quarter.jpg)

![Stolarnas topologi](volva-ht9-front-seats-qa/seats-wire_three_quarter.jpg)

![Hela modellen](volva-ht9-front-seats-qa/material_three_quarter.jpg)

![Hela modellens delar](volva-ht9-front-seats-qa/random_three_quarter.jpg)

![Hela modellens topologi](volva-ht9-front-seats-qa/wire_three_quarter.jpg)
