# HT-9: matt instrumentpanel

Granskad 2026-12-07. Betyget kvarstår på **89/100** (form 22, konstruktion 23, material 18, detaljer 18, spelanpassning 8).

## Referenser

- [Tillverkarbroschyr modellår 2018, interiör sidorna 8–11](https://s3.amazonaws.com/cdn.autoipacket.com/brochures/volvo/2018/volvo-2018-xc90-brochure-v1.pdf): mörk panel, separat dekor och skärminramning.
- [Reservdelsöversikt för instrumentpanel 2016–2023](https://www.go-parts.com/garage/dash-panel-volvo-xc90-2016-2023): mjuk plast respektive läder beroende på utrustning. Referensen fastställer inte den svenska akutläkarbilens exakta klädsel.

## Ändring

Den övre instrumentpanelen, instrumenthuven och armstödet får ett eget dielektriskt kolgrått material: metallic 0, roughness 0,72. Tidigare delade de dekorens graphite-material med metallic 0,23 och roughness 0,28. Skärmens inramning och andra blanka dekordelar behåller sina material. Värdena är visuella modellval, inte laboratoriemätningar. Ytan saknar ännu fin kornstruktur och sömmar.

Den parkerade modellen är statisk; inga kör- eller uppdragsfunktioner ändras.

## Verifiering och bedömning

- Källmodell: 0 fel, 24 accepterade varningar (fyra äldre materialplatser och 20 dolda kontaktytor).
- GLB: 0 fel, 104 accepterade varningar (54 exportdelningar vid normaler/UV, 30 rapporter om staplade UV efter materialbatchning, 20 dolda kontaktytor). De staplade ytorna saknar bildtexturer; använd källmodellens UV vid framtida bakning.
- 54 meshresurser, 163 158 trianglar, 24 material, 11 888 708 byte. Triangelantalet är oförändrat; ett separat material ger en ytterligare materialbatch.
- GLB:s materialdata kontrollerad: metallic 0 och roughness 0,72000003. Inga bildtexturer tillkom.
- Material-, slumpfärgs- och tunntrådsbilder granskade. Två jämförbara kupévyer i Godot 4.8 RC 2 visar mattare panel, instrumenthuv och armstöd, med fortsatt blank skärmram.
- Ytfinishen blir tydligare, men panelens stora enkla former, tomma displayer, saknade reglage, kornstruktur och sömmar håller material- och helhetsbetyget kvar. Målet 99/100 är inte uppnått.

## Bilder

![before-center.png](../screenshots/model-survey/volva-ht9-softdash-before-center.png)

![before-oblique.png](../screenshots/model-survey/volva-ht9-softdash-before-oblique.png)

![game-center.png](../screenshots/model-survey/volva-ht9-softdash-game-center.png)

![game-oblique.png](../screenshots/model-survey/volva-ht9-softdash-game-oblique.png)

![material_three_quarter.png](../screenshots/model-survey/volva-ht9-softdash-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/volva-ht9-softdash-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/volva-ht9-softdash-wire_three_quarter.png)
