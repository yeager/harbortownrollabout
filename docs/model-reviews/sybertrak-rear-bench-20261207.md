# Sybertrak: baksätesrad med tre platser

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2. **93/100**, från 92: form 24 + konstruktion 24 + material 18 + detaljer 19 + spelanpassning 8. Detaljer höjs ett steg för den tidigare saknade mittplatsen, tre nackstöd och bälteslås. Målet 99/100 är inte uppnått.

## Referenser

- [Tillverkarens instruktion för fram- och baksäten](https://www.tesla.com/ownersmanual/cybertruck/en_us/GUID-05848570-CDFC-466F-9479-FE3F29DB893A.html): stationär bakbänk, fasta yttre nackstöd och höj-/sänkbart nackstöd i mitten. Spelmodellen visar mittstödet upphöjt men saknar reglage och rörelse.
- [TopElectricSUV, Paris Motor Show 2024](https://topelectricsuv.com/news/tesla/tesla-cybertruck-paris-motor-show/): interiörfoto med tre bakplatser, kantiga yttre nackstöd, mörk klädsel och synliga bälteslås. Bilden granskades i webbläsaren. Inga referensfoton kopieras till spelmaterialet.

## Ändring

Två separata bakstolar ersätts av en sammanhängande sockel med tre formade dynor och tre ryggstöd. Mittplatsen är smalare. Dynorna har upphöjda sidopartier, och ryggstöden mjukare konturer. Klädseln återanvänder framstolarnas mörka material och mattare mittfält. Yttre nackstöd har slutna kantiga profiler; mittstödet står på två stolpar. Tre mörka bälteslås har separata röda knappar utan emission.

Bälteslåsens dolda fäststam sammanföll först med en dynas sidoyta. Förkortning räckte inte; fästets sidoyta behövde också vinklas. Slutmodellen har en kortare stam vriden 0,17 radianer runt lodaxeln och passerar överlappskontrollen. Stammen går in i både dyna och låshus som monteringsanslutning.

Mått och material är visuella modellval, inte uppmätta reservdelsdata. Sockeln har 2,0 mm ingrepp i golvet för en sluten anslutning. Den minsta vertikala frigången mellan nackstödens hörn och takets undersidesplan är 168,3 mm. Bilens yttermått är oförändrade.

## Verifiering

- Källmodell: 0 fel, 86 accepterade varningar: 65 plana n-gon-rapporter, 20 dolda monteringskontakter och en UV-överlappningsrapport på taket. De plana ändlocken deformeras inte. Takets över- och undersida delar projektion för den repeterande strukturen; de behöver separat UV vid unik bakning.
- Återimporterad GLB: 0 fel, 306 accepterade varningar: 285 normal-/UV-delningar, samma 20 kontakter och samma UV-rapport.
- Export: 282 meshresurser, 285 instanser, 84 644 trianglar i unika meshresurser och **121 364 instansräknade trianglar**, 25 material, 4 556 640 byte. Före ändringen: 267 resurser, 270 instanser, 79 808 unika respektive 116 528 instansräknade trianglar, 24 material och 4 404 784 byte. Ökning: 4 836 trianglar och 151 856 byte. De tre extra hjulinstanserna förklarar skillnaden mellan unik och instansräknad geometri.
- Källans nya bänkdelar: tre dynor och tre ryggstöd à 572 trianglar; två yttre nackstöd à 44; ett mittnackstöd, två stolpar, sockel samt nio delar för bälteslåsen à 188. Sammanlagt 5 964 trianglar i den nya bänkgruppen.
- Tre dynor, tre ryggstöd, två yttre nackstöd, ett mittnackstöd, två stolpar och tre röda knappar verifierade i sparad Blender-källa. Stålmaterialets exporterade parametrar är oförändrade jämfört med före-filen.
- Material-, slumpfärgs- och tunntrådsvyer av både bänken och hela modellen granskade. Godot-import och tre jämförbara spelvyer passerade med exitkod 0 och färska profiler.
- Slutligt `tests/vehicle_gallery_drive.gd -- --vehicle=Teslo Sybertrak` passerade med exitkod 0 och separat färsk profil: fordonsval, framåt, styrning, broms, backning samt testets dag-/nattljus och blinkers.

[QA, mått och exportstatistik](sybertrak-rear-bench-qa/) sparas tillsammans med bilderna.

## Kvarvarande arbete

Baksätet är dekorativt och tomt i granskningen; ingen ny passagerarfunktion införs. Statiska bälteslås ersätter inte bältesband och rullar, som fortfarande saknas. Fällning, mittarmstöd, dragöglor, sömmar och perforerad klädsel är inte modellerade. Stolarnas former och nackstöd behöver fortsatt jämförelse från fler vinklar. Lokal reflektion i glas och fler kupédetaljer återstår.

## Bilder

![Tre platser före och efter](sybertrak-rear-bench-qa/comparison-0.jpg)

![Sned kupévy](sybertrak-rear-bench-qa/comparison-1.jpg)

![Golvsockel](sybertrak-rear-bench-qa/comparison-2.jpg)

![Bänkens material](sybertrak-rear-bench-qa/bench-material_three_quarter.jpg)

![Bänkens delar](sybertrak-rear-bench-qa/bench-random_three_quarter.jpg)

![Bänkens topologi](sybertrak-rear-bench-qa/bench-wire_three_quarter.jpg)

![Hela modellen](sybertrak-rear-bench-qa/material_three_quarter.jpg)

![Hela modellens delar](sybertrak-rear-bench-qa/random_three_quarter.jpg)

![Hela modellens topologi](sybertrak-rear-bench-qa/wire_three_quarter.jpg)
