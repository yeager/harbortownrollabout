# Chevray G-20: strålkastare i rätt storlek

Granskad 2026-12-07. Betyget kvarstår på **90/100**: form 24 + konstruktion 22 + material 18 + detaljer 17 + spelanpassning 9.

## Referenser

- [CEC Industries H6054, 200,8 × 142,8 mm](https://www.cecindustries.com/products/sealedBeams/sbdetails.php?SentPartNum=H6054). Mått på glasets nominella ytterkontur.
- [LMC: enkel rektangulär strålkastare och sarg för G-serien 1985–1991](https://www.lmctruck.com/grilles/stock/vn-gm-1985-95-headlight-bezels).
- [Reservdelsritning med separata strålkastarsarger](https://www.gmpartsgiant.com/parts-list/1985-chevrolet-g20/cooling_system_grille_oil_system/grille_radiator.html).

## Ändring

Den gamla lampklossen var 264 × 167 mm och hade fem kromstavar framför glaset. Lampglaset får nominellt 200,8 × 142,8 mm kontur, välvning och integrerade vertikala räfflor i en enda sluten meshyta. En separat låsring griper över kanten och en mörk monteringsficka sitter i den utskurna kromsargen. Låsringens baksida överlappar fickans framkant för stöd.

Mått för sarg, ring, räfflor och djup är modellval. Optiken är en visuell förenkling, inte en fysikaliskt korrekt H6054-lins. Befintliga två ljuskällor följer fortfarande lampglasens mittpunkter. Grillen är fortfarande förenklad; blinkersanslutningen rättades efter bildgranskningen enligt nedan.

## Blinkersanslutning

När strålkastarna granskades i spelet syntes separata automatiska blinkersblock bredvid modellens egna glas. Chevray använder nu de två främre blinkersglasen och de två bakre röda lampglasen. Fram blinkar de orange, bak rött, medan glasens ursprungliga material behålls när blinkningen är släckt. Den valfria färgparametern i blinkershjälparen ändrar inte övriga fordons standardbeteende.

## Kontroller

Källmodell: 0 fel och 48 accepterade varningar (44 rapporter om äldre plana n-gonändytor, fyra dolda kontaktytor). Återimporterad GLB: 0 fel och 136 accepterade varningar (132 rapporter om UV-/normaldelade hörn och samma fyra kontaktytor). De nya lampdelarna triangulerades och fick egna UV-öar.

Exporten har 131 meshresurser i 134 meshinstanser, 78 090 trianglar per komplett fordon, 15 material och 2 213 556 byte. Tidigare dokumenterad export hade 76 362 trianglar. Ingen FPS-vinst påstås.

`tests/vehicle_gallery_drive.gd -- --vehicle=Chevray G-20 Midnight Canyon` passerade med egen sparprofil: start, körning, styrning, broms, backning samt de nu tillagda kontrollerna för två lampor, strålarnas placering, dag/natt och fyra egna blinkersglas med rätt sida och röd bakre färg. `tests/traffic_turn_indicators.gd` passerade också för trafikfordonens styrning, hjul och blinkers samt tvärbanans blinkers.

## Bildbedömning och kvarvarande arbete

Material-, slumpfärgs- och tunntrådsbilder från fyra håll granskade. Godot-bilder visar fronten, närbild i dagsljus, samma lampvy på natten och bakre rött blinkljus. Extrablocken bredvid främre blinkersglasen är borta. Äldre [frontbild före denna revision](../screenshots/model-survey/chevray_g20-front.jpg) visar kromstavarna över de större lamporna; kameran och ljuset skiljer sig från de nya bilderna.

Lamporna har bättre proportioner men materialet blir fortfarande jämngrått i dagsljus och förlorar nästan all räffelstruktur när lampan lyser. Separat transparent glas och en mer detaljerad reflektor behövs. Låsringen saknar små fästen och justerskruvar; sargen och grillen är fortfarande förenklade. Därför höjs inget delbetyg i denna revision. Ingen fysikaliskt korrekt ljusbild eller 99/100-kvalitet påstås.

Före ändringen hade GLB 137 resurser i 140 instanser, 76 362 trianglar, 13 material och 2 089 456 byte. Antalet delar minskar när de separata kromstavarna ersätts av räfflor i själva lampglaset; triangelantalet ökar med 1 728. Två material för lampglas tillkommer.

## Bilder

![front-day.png](../screenshots/model-survey/chevray-headlamps-front-day.png)

![lamp-day.png](../screenshots/model-survey/chevray-headlamps-lamp-day.png)

![lamp-night.png](../screenshots/model-survey/chevray-headlamps-lamp-night.png)

![rear-indicator-night.png](../screenshots/model-survey/chevray-headlamps-rear-indicator-night.png)

![material_three_quarter.png](../screenshots/model-survey/chevray-headlamps-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/chevray-headlamps-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/chevray-headlamps-wire_three_quarter.png)
