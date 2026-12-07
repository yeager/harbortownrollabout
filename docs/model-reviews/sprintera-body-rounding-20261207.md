# Sprintera – rundare karossknäckar

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2. Modellen är parkerad i huvudscenen.

## Referens och ändring

[Mercedes-Benz Sprinter, mars 2020, sida 23](https://globalvans.co.uk/avm/images/vans/MEZF/Mercedes-Benz%20Sprinter%20brochure%20March%202020.pdf#page=23) visar takets rundade övergångar i front-, sido- och bakvy. Ritningen gäller L3 H2 och används här för tvärsnittsformen, inte för att påstå att spelmodellens kortare hjulbas motsvarar den varianten.

De kantiga tvärsnitten har fått kvadratiska kurvor med fem punkter per knäck och högst 35 mm avkortning på vardera angränsande kant. Avkortningen begränsas av de lokala kantlängderna för att undvika vikningar vid huven. Dörrspringorna projiceras mot den nya ytan. Två lösa sidomarkeringsljus har flyttats 25 mm inåt. Kupégolvet har förlängts 210 mm så att skiljeväggen får kontakt med golvet.

## Teknisk kontroll

- Källmodell: 0 fel, 47 varningar. 12 rapporter om delade hörn i äldre sammansatta delar, 26 plana n-gon-rapporter, 8 dolda kontaktytor och ett inneslutet högt bromsljus. Dessa kvarstår; bromsljusets synlighet behöver förbättras.
- Återimporterad GLB: 0 fel, 155 varningar. 146 rapporter om delade normal-/UV-hörn och 9 dolda kontaktytor. Accepterade för denna export; inga nya öppna eller inverterade ytor rapporterades.
- 146 meshresurser och instanser, 47 190 trianglar, 12 material, 1 977 752 byte GLB.
- Kaross: 15 394 trianglar. Golv, skiljevägg och vartdera markeringsljuset: 188 trianglar vardera. Alla objekts individuella statistik finns i QA-filerna.

[Blender-kontroll](sprintera-body-rounding-20261207/source-qa.json) · [GLB-kontroll](sprintera-body-rounding-20261207/glb-qa.json)

![Materialvy](sprintera-body-rounding-20261207/material.png)
![Separata delar](sprintera-body-rounding-20261207/random.png)
![Trådnät](sprintera-body-rounding-20261207/wire.png)

## Visuell bedömning

Takets övergång har fått en mjukare ljusövergång i närbild. Skillnaden är liten på vanligt spelavstånd. Form 20/25, konstruktion 25/25, material 18/20, detaljer 20/20 och funktion 8/10 ger fortsatt **91/100** enligt befintlig skala. Detta är inte en ombedömning som motiverar 99.

Fronten och de låga, rektangulära sidofönstren avviker tydligt från referensen. Karossen är cirka 2,108 m bred mot referensritningens 2,020 m, och backspeglarna är också för brett placerade. Dekorfältets upphöjda kanter kvarstår. Helhetsformen, frontoptiken och bromsljusets synlighet behöver fortsatt arbete.

Godot-provet för dekor och text på båda sidor passerade på alla sju språk. Tre fasta kameror i huvudscenen användes för före/efter. Bildtagningen avslutades med exitkod 0. Ingen ny körfunktion har lagts till.

![Framifrån före och efter](sprintera-body-rounding-20261207/comparison-0.jpg)
![Bakifrån före och efter](sprintera-body-rounding-20261207/comparison-1.jpg)
![Takövergång före och efter](sprintera-body-rounding-20261207/comparison-2.jpg)
