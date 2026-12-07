# HT-9: tunnare gallerramar

Granskad 2026-12-07. Betyget kvarstår på **89/100** (form 22, konstruktion 23, material 18, detaljer 18, spelanpassning 8).

Gallrens öppningar är breddade från 51 till 65 mm inom samma 75 mm yttermått. Metallkanterna blir därmed 5 mm i stället för 12 mm på sidorna; övre och undre kanter minskar från 16 till 7 mm. Lameller och mörka bakstycken breddas för att passa öppningarna. Infästning och urtag i panelen anpassas samtidigt. Måtten är modellval, inte uppmätta originalmått.

## Referenser

- [Luftutsläpp och reservdelsvarianter för modellår 2018](https://www.volvocarsoempartsdirect.com/v-2018-volvo-xc90--t8-r-design--2-0l-l4-electric-gas/body--ducts?assembly=2)
- [Tillverkarens instrumentpanel och metallinramade galler](https://ldgsvccassets.blob.core.windows.net/pdfs/41a4e64c4f68103fc0d9cb7a3651099e997cf3a9/XC90_QuickGuide_MY18_ar-SA_TP24857.pdf)

Den parkerade bilens galler och reglage är statiska. Källan, återimporterad GLB och tre kupévyer i Godot 4.8 RC 2 har granskats.

Den främre kanten behåller metallfinish. Gallrens innerväggar och bakre ytor får matt plast för att undvika de tidigare starka reflexerna från tunnelns botten och sidor. Materialen använder samma slutna ramgeometri.

## Verifiering

- Blender-källa: 0 fel, 24 varningar (fyra äldre oanvända materialplatser och 20 dolda kontaktytor).
- Återimporterad GLB: 0 fel, 102 varningar (53 delningar för normaler/UV, 29 rapporter om staplade UV-ytor efter materialbatchning samt samma 20 kontaktytor). Accepterade för denna export utan bildtexturer på dessa ytor; använd källmodellens UV vid framtida bakning.
- Export: 53 meshresurser, 162 378 trianglar och 23 material, 11 827 992 byte. Fyra fler meshresurser än tidigare eftersom ramarna nu har separata metall- och plastytor. Oförändrat triangelantal.
- Material-, slumpfärgs- och tunntrådsbilder granskade. Kupébilderna visar mindre blänk från gallrens insidor. Instrumentpanelens kantiga mittsektion, tomma skärmar och förenklade reglage kvarstår; ändringen motiverar inte ett högre totalbetyg.

## Bilder

![Före](../screenshots/model-survey/volva-ht9-vent-trim-before-center.png)

![Mittgaller i spelet](../screenshots/model-survey/volva-ht9-vent-trim-game-center.png)

![Sned kupévy](../screenshots/model-survey/volva-ht9-vent-trim-game-oblique.png)

![Yttre galler](../screenshots/model-survey/volva-ht9-vent-trim-game-outer.png)

![Material](../screenshots/model-survey/volva-ht9-vent-trim-material_three_quarter.png)

![Slumpfärger](../screenshots/model-survey/volva-ht9-vent-trim-random_three_quarter.png)

![Trådnät](../screenshots/model-survey/volva-ht9-vent-trim-wire_three_quarter.png)
