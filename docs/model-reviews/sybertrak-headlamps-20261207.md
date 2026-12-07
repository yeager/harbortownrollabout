# Sybertrak: nedre strålkastare

Slutgranskad i Godot och Blender. Betyget kvarstår på **89/100** (23 + 24 + 17 + 17 + 8). Lamphus och separata ljusceller läser bättre än de tidigare vita rutorna, men optiken är fortfarande förenklad och stötfångarens hörn visar kantiga övergångar i närbild. Karossmaterial, kupétrim och detaljer behöver fortsatt arbete för 99/100.

De två vita rutorna ersätts med smala lamphus som böjer sig runt frontens hörn. Urtag i stötfångaren och frontstrukturen ger plats åt husen. Varje hus har fyra reflektorblock, separata optiska celler och ett transparent skyddsglas. Cellerna i varje lykta slås ihop till en mesh så att spelets två befintliga ljuskäglor behålls. Skyddsglaset ska förbli utan emission.

Konstruktionen är inspirerad av bilder, inte uppmätt eller optiskt simulerad. Ljuscellerna är förenklade och det genomgående övre ljusbandet är oförändrat.

## Referenser

- [Tillverkarens strålkastarhus och montering](https://service.tesla.com/docs/Cybertruck/ServiceManual/en-us/GUID-AA106AB5-27B0-48B1-86CA-A64E9D18F205.html)
- [Visuellt granskad bild av demonterat lamphus](https://service.tesla.com/docs/Cybertruck/ServiceManual/en-us/GUID-C32E9EF0-9700-4F4A-89EF-5964CD24D05B-online-en-US.jpg)
- [Reservdelsidentifiering, främre vänster LED-modul](https://pacificmotors.com/parts/tesla/tesla-cybertruck-present/front-left-led-headlight-lamp-beam-module-oem-18000-d-tesla-cybertruck-2024). Reservdelssidans bildserver blockerade visning; formen har därför granskats från tillverkarens bild.

Körprovet utökas med kontroll av två ljuskäglor, deras placering, dag-/nattväxling och separata skyddsglas utan emission. Modellens frigångsprov körs också efter ombyggnaden av frontstrukturen.

## Blinkers och interna kontroller

Bildgranskningen fångade att de automatiskt skapade blinkersrutorna täckte strålkastarnas yttre celler. Sybertrak använder nu sina två sidomarkeringsglas fram och två nya, monterade blinkersglas bak. Körprovet kontrollerar att samtliga fyra används och att rätt sidas lampor tänds. Andra fordons blinkersval ändras inte.

Boolean-operationernas tomma materialplatser har rättats, och de nya delarnas UV-ytor har packats om. Svagt skeva månghörningar vid urtagen trianguleras i källan. Reflektorblock och optiska celler följer lamphusets lokala böjning.

## Slutkontroller

Blender-källa och återimporterad GLB passerade utan fel. 81 källvarningar gäller 61 rapporter om plana månghörningar och 20 om dolda kontaktytor. Exportens 276 varningar gäller 256 delade UV-/normalhörn och 20 rapporter om dolda kontaktytor. Dessa accepteras för fasta, otexturerade delar; de 221 kvarvarande månghörningarna mättes mot sina face-plan med högst 0,000000324 m avvikelse. Dolda kontaktytor återstår som optimeringsmöjlighet.

Ordinarie körprov passerade start, körning, styrning, bromsning, backning, lampornas antal och placering, dag-/nattväxling samt blinkers på rätt sida. Frigångsprovet passerade 384 provlägen och båda pedalernas frigång.

Export: 256 meshinstanser, 253 meshresurser, 110 996 trianglar per komplett bil, 20 material, 3 580 632 byte GLB.

Försöket med viktade normaler gav synliga skuggfel och förkastades. Stötfångaren använder plana yt-normaler efter trianguleringen; lampornas placering och körfunktioner är oförändrade.

![front-day](../screenshots/model-survey/sybertrak-headlamps-front-day.png)

![lamp-day](../screenshots/model-survey/sybertrak-headlamps-lamp-day.png)

![lamp-night](../screenshots/model-survey/sybertrak-headlamps-lamp-night.png)

![rear-indicator-night](../screenshots/model-survey/sybertrak-headlamps-rear-indicator-night.png)

![material_three_quarter](../screenshots/model-survey/sybertrak-headlamps-material_three_quarter.png)

![random_three_quarter](../screenshots/model-survey/sybertrak-headlamps-random_three_quarter.png)

![wire_three_quarter](../screenshots/model-survey/sybertrak-headlamps-wire_three_quarter.png)
