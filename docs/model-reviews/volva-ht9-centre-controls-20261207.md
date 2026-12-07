# HT-9: hemknapp och knapprad under skärmen

Granskad 2026-12-07. **90/100**, från 89: form 22 + konstruktion 23 + material 18 + detaljer 19 + spelanpassning 8. Detaljer höjs ett steg för den nu sammanhängande skärmens nederkant och de synliga, separata reglagen. Övriga delbetyg kvarstår.

## Referenser

- [Tillverkarens översikt över mitt- och tunnelkonsol, modellår 2019](https://www.volvocars.com/us/support/car/xc90/18w46/article/8d5ce21f8c14b3a6c0a8cc7221c68fd0/ecc939608857f819c0a801517402894a/). Bilden granskades visuellt i webbläsaren: hemknapp under stående skärm, separat silverfärgad knapprad med centralt vred längre ned samt övergång mot växelspak.
- [2018 års ägarhandbok](https://cdn.dealereprocess.org/cdn/servicemanuals/volvo/2018-xc90.pdf), klimat och fysiska reglage. Jämförelse av funktionernas placering, inte uppmätta reservdelsmått.

## Ändring

Mittsektionens böj flyttas ned så att den inte går framför skärmens nederkant. Profilen behåller monotont interpolerade tvärsnitt men fortsätter längre ned mot tunnelkonsolen. En hemknapp och en separat knapprad med satinram, mörkt inlägg, volymvred och sex knappar byggs som slutna 3D-delar. Symbolerna är egna geometriska markeringar för varning, avfrostning, spårval och handskfack. Placering och mått är modellval, inte en exakt återgivning av varje originalreglage.

Den parkerade bilens knappar och vred är statiska. Ingen ny spelinteraktion ingår. Displayerna är fortfarande tomma och den omgivande panelens form och ytstruktur behöver fortsatt arbete.

## Verifiering

- Källmodell: 0 fel och 24 accepterade varningar (fyra äldre materialplatser och 20 dolda kontaktytor).
- GLB: 0 fel och 109 accepterade varningar (57 exportdelningar vid normaler/UV, 32 staplade UV-rapporter efter materialbatchning, 20 dolda kontaktytor). Ytorna med staplade UV saknar bildtexturer; använd källmodellens UV vid framtida bakning.
- 57 meshresurser, 166 450 trianglar, 27 material, 12 126 792 byte. Ökning 3 292 trianglar och tre material för reglage och symboler.
- Material-, slumpfärgs- och tunntrådsbilder granskade. Godot 4.8 RC 2 visar skärmens kompletta nederkant, hemknappen och knappraden i två jämförbara kupévyer. Vredet och flera knappar är delvis skymda av konsolen från den sneda vinkeln, vilket bilderna visar.
- Kvar: tomma displayer, förenklade huvudsakliga panelformer, skärmens mått behöver kontrolleras mot angiven 9-tumsdiagonal, ytstruktur, sömmar och fler konsol-/rattreglage. Målet 99/100 är inte uppnått.

## Bilder

![before-center.png](../screenshots/model-survey/volva-ht9-centre-controls-before-center.png)

![before-oblique.png](../screenshots/model-survey/volva-ht9-centre-controls-before-oblique.png)

![game-center.png](../screenshots/model-survey/volva-ht9-centre-controls-game-center.png)

![game-oblique.png](../screenshots/model-survey/volva-ht9-centre-controls-game-oblique.png)

![material_three_quarter.png](../screenshots/model-survey/volva-ht9-centre-controls-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/volva-ht9-centre-controls-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/volva-ht9-centre-controls-wire_three_quarter.png)
