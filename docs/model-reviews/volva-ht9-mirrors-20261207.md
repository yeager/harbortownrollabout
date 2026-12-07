# HT-9: formade ytterbackspeglar med försänkt glas

Granskad 2026-12-07. Betyget kvarstår på **91/100**: form 23 + konstruktion 23 + material 18 + detaljer 19 + spelanpassning 8. Speglarnas uppbyggnad förbättras, men ändringen är för begränsad för ett högre helhetsbetyg. Målet 99/100 är inte uppnått.

## Referens

[XC90 modellår 2020, reservdelskatalog för ytterbackspeglar](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t6-momentum--2-0l-l4-gas/body--outside-mirrors). Sprängskissen visar separat kåpa, glas, tätning, motorfäste och signalinsats. Signalinsatserna anges som 31385685 vänster och 31385686 höger. Formerna är visuellt uppskattade; katalogen ger inte verifierade yttermått för dessa delar. Användarens bilder av akutläkarbilen styr den orange markeringen.

## Ändring

Två rundade spegelkåpor ersätter tidigare block. Glasen har egna försänkningar, gummikanter och fästen. Glasets försänkning uppmätt i sparad Blender-källa: 4,000 mm på båda sidor. Totalbredd inklusive speglar minskar från 2,1510 till 2,1456 m; längd 5,0660 m och höjd 1,8705 m är oförändrade.

Dekor och opalvit signalinsats projiceras mot kåpan i två riktningar. Den första versionens två rader skar igenom kåpans rundning och gav en mörk fläck i Godot trots godkänd automatisk överlappskontroll. Ett rutnät med 32 kolumner och åtta höjdintervall följer nu ytan. Nya spelbilder visar en sammanhängande orange markering utan fläcken. Modellens dekor har 2 mm tjocklek och 1,5 mm bakomliggande frigång som renderingsmarginal, inte fysisk folietjocklek.

## Verifiering

- Källmodell: 0 fel, 24 accepterade varningar. Fyra äldre oanvända materialplatser saknar visuell påverkan; 20 dolda kontaktytor är monterade övergångar men kan senare optimeras.
- Återimporterad GLB: 0 fel, 113 accepterade varningar: 59 delningar vid normaler/UV, 34 staplade UV-rapporter på otexturerade materialbatcher och 20 dolda kontaktytor. Vid framtida bildtexturering ska källans UV användas i stället för de staplade exportytorna.
- Export: 59 meshresurser och instanser, 172 782 trianglar, 29 material, 12 586 904 byte. Före ändringen: 165 674 trianglar, 27 material och 12 070 672 byte. Ökningen är 7 108 trianglar och 516 232 byte.
- Per spegel i källan: kåpa 636 trianglar, glas 156, gummiring 640, glasfäste 284, orange dekor 1 184 och signalinsats 1 184. Befintlig dörrfot och bärande hals behålls.
- Dekorens utåtvända ytors mittpunkter kontrollerade mot kåpan: minsta frigång 2,934 mm för orange dekor respektive 3,037 mm för signalinsatsen. Båda sidor kontrollerade; spelbilder avgör dessutom det synliga resultatet.
- Material-, slumpfärgs- och tunntrådsvyer granskade. Godot 4.8 RC 2-import och bildtagning avslutades med exitkod 0. Jämförbara närbilder visar glasinfattning och kåpa; separat närbild visar höger spegel. Översiktskamerans vy är delvis skymd av ett trafikljus och används inte som underlag för spegelbedömningen.
- Sjukhusets patientöverlämningstest passerade med färsk profil. Detta verifierar sjukhusuppdraget, inte körning av HT-9, som fortfarande är parkerad. Ingen spelkod eller översättning ändras i denna modellpassning.

[QA och mått](volva-ht9-mirrors-qa/) innehåller käll-/exportkontroller, frirumsmätning och jämförelsebilder.

## Kvarvarande begränsningar

Spegelmaterialet återger miljöreflektioner, inte en kamera med korrekt bakåtsikt. Signalinsatsen är statisk. Vikfunktion och asfäriskt originalglas är inte modellerade. Kåpans dimensioner är inte uppmätta på en fysisk reservdel. Kupé, andra karossövergångar och material behöver fortsatt arbete.

## Bilder

![Glas före och efter](volva-ht9-mirrors-qa/comparison-glass.jpg)

![Kåpa före och efter](volva-ht9-mirrors-qa/comparison-cap.jpg)

![Höger spegel](volva-ht9-mirrors-qa/after-3.jpg)

![Materialvy](volva-ht9-mirrors-qa/material_three_quarter.jpg)

![Delarnas färgvy](volva-ht9-mirrors-qa/random_three_quarter.jpg)

![Tunntrådsvy](volva-ht9-mirrors-qa/wire_three_quarter.jpg)
