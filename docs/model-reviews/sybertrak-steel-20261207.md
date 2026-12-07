# Sybertrak – bar stålfinish och exporterbara yttexturer

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2.

## Referenser

- [Tillverkarens anvisning för ytbehandling av rostfria paneler](https://service.tesla.com/docs/Cybertruck/BodyRepair/BodyRepairProcedures/en-us/GUID-D33D78C9-9BCD-46CB-885C-52B4F482852C.html): orbital slipning och konsekvent behandling av motsvarande panelytor. Underlag för en fin riktningslös struktur.
- [Instruktionsbok, rengöring](https://www.tesla.com/ownersmanual/cybertruck/en_us/GUID-65384C1F-86F2-44E8-A8BC-8A12E7E00A40.html): panelerna saknar klarlack. Även den tidigare spelmodellen hade klarlacksvikten noll; detta pass lägger inte till klarlack.
- [NHTSA:s provrapport, sida 58, figur 23](https://nrd-static.nhtsa.dot.gov/reports/vehdb/v10000/v15300/v15314R001.pdf#page=58): närbild av bakdörren före provning, med fin stålyta och breda ljusreflexer. Provdekalerna återges inte på spelmodellen.

## Ändring

Karossens metallfaktor har ändrats från 0,79 till 1,0 och den linjära grundfärgen från (0,43; 0,46; 0,49) till (0,52; 0,54; 0,56). Två deterministiskt genererade 512 × 512-bilder ger en svag riktningslös variation i ytjämnhet och normaler. Normalstyrkan är 0,16. Ytjämnhetens medelvärde är cirka 0,43 och exporterade grönkanalen ligger mellan 99 och 120 av 255. Metallkanalen är genomgående 255. Värdena är visuellt valda approximationer, inte uppmätta materialdata.

De första UV-kartorna sträckte kornstrukturen till ränder. Ståldelarna använder nu metrisk planprojektion med fyra upprepningar per meter. Upprepningen ligger i UV-koordinaterna, eftersom Godot i detta prov inte använde GLB-transformen på texturkanalerna för enbart normaler och ytjämnhet.

Ett oanvänt UV-lager i stötfångaren följde först med exporten och gav 280 UV-fel. Bygget behåller nu varje mesh aktiva UV-karta, tar bort gamla extralager och använder det språkoberoende namnet UVMap. Slutexporten passerar kontrollen.

## Teknisk kontroll

- Källmodell: 0 fel och 82 varningar: 61 plana n-gon-rapporter, 20 dolda monteringskontakter och en rapport om överlappande UV på takpanelen.
- Återimporterad GLB: 0 fel och 291 varningar: 270 avsiktligt delade normal-/UV-hörn, samma 20 kontakter och samma UV-rapport. Takets över- och undersida delar projektion för den repeterande strukturen. Det accepteras här men lämpar sig inte för unik texturbakning.
- Oförändrat 267 meshresurser, 270 instanser, 116 528 trianglar och 24 material. GLB: 4 404 784 byte mot tidigare 3 784 160 byte. Två inbäddade bilder har tillkommit. Prestanda på målmaskiner är inte uppmätt i detta pass.
- Individuella triangelantal och geometriresultat finns i QA-filerna.

[Käll-QA](sybertrak-steel-20261207/source-qa.json) · [GLB-QA](sybertrak-steel-20261207/glb-qa.json) · [Exporterade materialparametrar](sybertrak-steel-20261207/gltf-material.json) · [Texturkanaler](sybertrak-steel-20261207/texture-statistics.json)

![Materialvy, utan full nodskuggning](sybertrak-steel-20261207/material.png)
![Separata delar](sybertrak-steel-20261207/random.png)
![Trådnät](sybertrak-steel-20261207/wire.png)

## Godot-kontroll och betyg

Godot verifierade metallfaktor 1,0, normalstyrka 0,16, båda bilderna som 512 × 512 samt cirka 3,9999 upprepningar per meter på frontytan. [Importerade värden](sybertrak-steel-20261207/godot-material.json). Körprovet passerade start från fordonsmenyn, framåt, styrning, bromsning, backning samt dag-/nattljus och blinkers med färsk profil. Bildtagningen avslutades med exitkod 0.

Strukturen har en jämnare skala och stålet ger tydligare metalliska reflexer i dagsljus. På normalt avstånd är kornstrukturen diskret. Den skuggade sidan blir mycket mörk nattetid i den granskade spelmiljön; omgivningsreflexer och läsbarhet i mörker behöver förbättras innan materialbetyget höjs.

Form 24/25, konstruktion 24/25, material 17/20, detaljer 18/20 och funktion 8/10 kvarstår: **91/100**. Baksoffan, glasets återgivning och andra kupédetaljer behöver också fortsatt arbete.

![Helhet före och efter](sybertrak-steel-20261207/front-day-comparison.jpg)
![Panel före och efter](sybertrak-steel-20261207/panel-day-comparison.jpg)
![Slutmodell nattetid](sybertrak-steel-20261207/panel-night.jpg)
