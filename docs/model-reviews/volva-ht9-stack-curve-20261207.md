# HT-9: mittsektionens övergång mot konsolen

Granskad 2026-12-07. Betyget kvarstår på **89/100** (form 22, konstruktion 23, material 18, detaljer 18, spelanpassning 8).

## Referens och problem

[XC90 Quick Guide modellår 2018, svensk tillverkarhandledning](https://ldgsvccassets.blob.core.windows.net/pdfs/93db17f699b5b26794c258c78d31f6d969660e09/XC90_QuickGuide_MY18_sv-SE_TP24880.pdf), interiöröversikt och centerdisplay. Referensen används för placering och helhetsform, inte som en uppmätt CAD-ritning.

Den befintliga mittsektionen har fyra raka tvärsnitt. I Godot syns en kraftig knäck mellan skärmens underdel och mittkonsolen. Modellen behåller tvärsnittens yttermått men interpolerar profilen monotont och rundar tvärsnittens hörn med flera segment. Slutna ytor ska förenas med övre panelen före gallrens urtag.

Reglage, skärmarnas innehåll och ytmaterial återstår. Denna parkerade bil blir inte körbar genom ändringen.

## Verifiering

- Källmodell: 0 fel och 24 accepterade varningar (fyra äldre materialplatser och 20 dolda kontaktytor).
- GLB: 0 fel och 102 accepterade varningar: 53 exportdelningar vid normaler/UV, 29 överlappsrapporter efter materialbatchning samt 20 dolda kontaktytor. Staplade UV gäller här ytor utan bildtexturer; använd källmodellens UV vid framtida bakning.
- 53 meshresurser, 163 158 trianglar, 23 material, 11 887 520 byte. Ökningen är 780 trianglar för fler tvärsnitt och rundade hörn.
- Material-, slumpfärgs- och tunntrådsbilder samt jämförbara mitt- och snedvyer från Godot 4.8 RC 2 granskade. Övergången är mjukare från sidan, men breda paneler, tomma skärmar och förenklade reglage motiverar fortsatt 89/100.

## Bilder

![before-center.png](../screenshots/model-survey/volva-ht9-stack-curve-before-center.png)

![game-center.png](../screenshots/model-survey/volva-ht9-stack-curve-game-center.png)

![game-oblique.png](../screenshots/model-survey/volva-ht9-stack-curve-game-oblique.png)

![material_three_quarter.png](../screenshots/model-survey/volva-ht9-stack-curve-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/volva-ht9-stack-curve-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/volva-ht9-stack-curve-wire_three_quarter.png)
