# Sybertrak: formade framstolar

Granskad 2026-12-07. **91/100**, från 90: form 24 + konstruktion 24 + material 17 + detaljer 18 + spelanpassning 8. Form höjs ett steg för framstolarnas sammanhängande, rundare dynor och ryggstöd. Övriga delbetyg kvarstår.

## Referenser

- [Tillverkarens översikt och sätesjustering](https://www.tesla.com/ownersmanual/cybertruck/en_us/GUID-05848570-CDFC-466F-9479-FE3F29DB893A.html).
- [Consumer Reports: sidostöd på sittdyna och ryggstöd](https://www.consumerreports.org/cars/tesla/cybertruck/2024/road-test-report).
- [NHTSA:s bildrapport, framstolar och infästning](https://nrd-static.nhtsa.dot.gov/reports/vehdb/v10000/v15300/v15314R001.pdf).

## Ändring

De två framstolarnas dynor och ryggstöd ersätter rundade boxar med sammanhängande tvärsnittsytor. Dynan har en rundare framkant, högre sidostöd och en svagt nedsänkt mittdel. Ryggstödet har en lutad mittdel, framåtriktade sidostöd och smalare skuldror. Två skenor och en sockel per stol ansluter dynan till kupégolvet. Mittpaneler och sidostöd har skilda matta material.

Mått, profiler och materialvärden är modellval, inte uppmätta originaldetaljer. Baksätets befintliga separata dynor och ryggstöd lämnas till en separat granskning; detta ändrar bara framstolarna. Sätena är statiska och har ingen ny justeringsfunktion. Perforering, sömmar och sätesreglage återstår.

## Verifiering

- Källmodell: 0 fel och 81 accepterade varningar (61 rapporter om äldre plana n-gonändytor, 20 dolda kontaktytor).
- Återimporterad GLB: 0 fel och 290 accepterade varningar (270 exportdelningar vid normaler/UV samt 20 dolda kontaktytor). Inga nya UV-överlappsvarningar återstår.
- Dynornas första tunna ändprofiler gav korsande ytor. Kanternas avrundning begränsades av den lokala tjockleken. En nivå ytutjämning på dyna och ryggstöd minskar därefter de synliga kantiga övergångarna.
- Export: 267 meshresurser i 270 instanser, 116 528 trianglar per komplett fordon, 24 material och 3 784 160 byte. Tidigare 261 resurser, 264 instanser, 113 272 trianglar och 22 material; ökningen är 3 256 trianglar och två klädselmaterial.
- Material-, slumpfärgs- och tunntrådsbilder från fyra håll granskade. Godot 4.8 RC 2 visar passagerarstolen före och efter från samma kamera. Förebilden skapas genom att den sparade tidigare GLB:n instansieras på samma plats i samma spelscen; den aktuella modellen döljs under den bilden. Skenor/sockel och föraren bakom ratten granskades separat.
- `tests/vehicle_gallery_drive.gd -- --vehicle=Teslo Sybertrak` passerade med egen sparprofil även efter slutlig ytutjämning: val i bildmenyn, start, framåtkörning, styrning, bromsning, backning samt befintliga kupé-, ljus- och blinkerskontroller.

## Kvarvarande arbete

Klädseln saknar perforering och sömmar. Mittdelarnas materialgränser är förenklade, och skenor/sockel återges som enkla fasta stöd utan fin mekanik, fästen eller justering. Baksätets uppbyggnad behöver egen granskning. Stålfinish, dörrpaneler och fler kupédetaljer återstår. Målet 99/100 är inte uppnått.

## Bilder

![seat-before-city.png](../screenshots/model-survey/sybertrak-front-seats-seat-before-city.png)

![seat-after-city.png](../screenshots/model-survey/sybertrak-front-seats-seat-after-city.png)

![seat-base-city.png](../screenshots/model-survey/sybertrak-front-seats-seat-base-city.png)

![driver-city.png](../screenshots/model-survey/sybertrak-front-seats-driver-city.png)

![material_three_quarter.png](../screenshots/model-survey/sybertrak-front-seats-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/sybertrak-front-seats-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/sybertrak-front-seats-wire_three_quarter.png)
