# HT-9: skärmens storlek och mittpanelens proportioner

Granskad 2026-12-07. **91/100**, från 90: form 23 + konstruktion 23 + material 18 + detaljer 19 + spelanpassning 8. Form höjs ett steg för rättad skärmdiagonal, proportion och ompassad mittpanel. Övriga delbetyg kvarstår.

## Referenser

- [Tillverkarbroschyr för XC90 modellår 2018: 9-tums centerdisplay](https://s3.amazonaws.com/cdn.autoipacket.com/brochures/volvo/2018/volvo-2018-xc90-brochure-v1.pdf).
- [Ars Technica: 9 tum och 4:3-format i stående orientering](https://arstechnica.com/cars/2017/05/the-state-of-the-car-computer-forget-horsepower-we-want-megahertz/).
- [Tillverkarens översikt av mittkonsolen](https://www.volvocars.com/us/support/car/xc90/18w46/article/8d5ce21f8c14b3a6c0a8cc7221c68fd0/ecc939608857f819c0a801517402894a/).

## Ändring

Den gamla modellerade skärmytan var 153 × 253 mm, cirka 11,64 tum med för smalt höjdformat. Den nya skärmytans ytterkontur är 137,16 × 182,88 mm, vilket ger 9,00 tums diagonal och 3:4 i stående orientering. Dessa mått härleds från angiven diagonal och proportion; de är inte uppmätta reservdelsmått.

Skärmramen blir smalare och kortare. Mittgallren flyttas inåt, blir smalare och kortare och får tio lameller per galler. Hemknappen och knappraden flyttas upp. Tvärlisterna förlängs inåt mot de nya gallerlägena. Måtten för ram och övriga detaljer är visuella modellval.

Displayerna är fortfarande tomma och reglagen är statiska. Den parkerade bilen blir inte spelbar genom ändringen.

## Verifiering

- Den sparade Blender-källans skärmyta mäter 0,137160003 × 0,182879999 m. Diagonalen är 0,228600001 m, motsvarande 9,00000005 tum. Mått- och proportionskontroller passerade.
- Källmodell: 0 fel och 24 accepterade varningar (fyra äldre materialplatser och 20 dolda kontaktytor).
- Återimporterad GLB: 0 fel och 109 accepterade varningar (57 exportdelningar vid normaler/UV, 32 staplade UV-rapporter efter materialbatchning och 20 dolda kontaktytor). Ytorna med staplade UV saknar bildtexturer; använd källmodellens UV vid framtida bakning.
- Export: 57 meshresurser och instanser, 165 674 trianglar, 27 material och 12 070 672 byte. Minskning från 166 450 trianglar är 776; fyra lameller har tagits bort och de ompassade urtagen triangulerats om.
- Material-, slumpfärgs- och tunntrådsbilder från fyra håll granskade. Två jämförbara Godot 4.8 RC 2-kupévyer visar den kortare och smalare mittpanelen, tio lameller per mittgaller samt den uppflyttade knappraden.

## Kvarvarande arbete

Skärmens och reglagens omgivande ytor är fortfarande förenklade. Ramens yttermått är inte verifierade mot en fysisk reservdel. Skärmarna saknar innehåll, och ytstruktur, sömmar och fler kupédetaljer återstår. Denna mätkontroll verifierar skärmytans valda diagonal och proportion, inte varje originalmått i instrumentpanelen. Målet 99/100 är inte uppnått.

## Bilder

![before-center.png](../screenshots/model-survey/volva-ht9-screen-size-before-center.png)

![before-oblique.png](../screenshots/model-survey/volva-ht9-screen-size-before-oblique.png)

![game-center.png](../screenshots/model-survey/volva-ht9-screen-size-game-center.png)

![game-oblique.png](../screenshots/model-survey/volva-ht9-screen-size-game-oblique.png)

![material_three_quarter.png](../screenshots/model-survey/volva-ht9-screen-size-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/volva-ht9-screen-size-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/volva-ht9-screen-size-wire_three_quarter.png)
