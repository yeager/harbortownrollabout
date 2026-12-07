# Sprintera: registreringsskyltar, 2026-12-07

Den parkerade Sprinteran hade ingen främre registreringsskylt och bara en tom hållare bak. Nu finns två matchande skyltar med den fiktiva beteckningen **KEB 315**, mörka hållare, vita emaljerade kanter och två separata fästen per skylt. Bakre hållaren har breddats och flyttats så att skylten ryms på en dörr utan att korsa dörrskarven.

## Konstruktion och material

- Skyltarnas mått är 520 × 110 × 10 mm; hållarnas synliga bredd/höjd 548 × 138 mm. Spelets djup inkluderar den förenklade plattan, inte en uppmätt plåttjocklek.
- Egen rasterbild med text och blått S-fält. Den innehåller inget tillverkarvarumärke eller fotograferat registreringsnummer.
- Tryckytans UV är skild från vita baksidor och fasningar. Det första försöket gav cirka 32 procent rapporterat UV-överlapp; detta rättades innan slutexporten.
- Byggkällan, redigerbar Blender-fil, originalbild och runtime-GLB är uppdaterade. Modellen är fortfarande parkerad och inte en ny körbar bil.

## Nya referenser

- [W907/W910:s främre skylthållare, originaldel 9108852500](https://www.aksoyparca.com/mercedes-plaka-kaplamasi-9108852500-9k83).
- [Främre fäste för 2019–2026 Sprinter, reservdelsbild](https://www.ebay.com/itm/314844554645).
- [Bakdörrar på W907](https://www.kleinanzeigen.de/s-anzeige/tuer-hecktuer-rechts-links-hinten-mercedes-sprinter-w907/2130131922-223-3813).

Referenserna användes för placering och hur hållaren möter bilen. Spelets hållare är förenklade, inte måttriktiga reproduktioner av reservdelarna. Tidigare helbilsreferenser finns i [frontgranskningen](sprintera-front-20261207.md).

## Verifiering

Blender 5.3: källan och återimporterad GLB passerade utan fel. Källan har 64 accepterade varningar: 36 plana månghörningar, 12 rapporter om delade vertexpositioner, 15 rapporter om dolda kontaktytor och en innesluten del. Exporten har 170: 154 UV-/normalsömmar och 16 rapporter om dolda kontaktytor. De fyra nya månghörningarna är plana ändlock på fästena; de nya kontaktrapporterna gäller fästen mot skyltarna. De behålls som avsiktliga sammanfogningar. Övriga varningar är ärvda från tidigare granskning. Inga UV-överlapp rapporteras för de nya skyltarna efter rättningen.

Export: **154 meshresurser, 56 522 trianglar, 18 material, 2 296 212 byte**. De fyra hjulpivoternas transformationer är identiska med föregående GLB. Modellen har inte fått ett nytt körprov i detta steg. Material-, slumpfärgs- och trådmodellsvyer granskades i Blender. Matchade fram-/bakbilder och översikter granskades i Godot 4.8 RC 2 efter återimport. Dekorprovet passerade för båda sidor på alla sju språk.

[Blender-kontroll](sprintera-plates-20261207/source-qa.json) · [GLB-kontroll](sprintera-plates-20261207/glb-qa.json) · [Export och hjulpivoter](sprintera-plates-20261207/export.json) · [Dekorprov](sprintera-plates-20261207/livery.log).

## Bilder

![Fram före](sprintera-plates-20261207/before-front.png)

![Fram efter](sprintera-plates-20261207/after-front.png)

![Bak före](sprintera-plates-20261207/before-rear.png)

![Bak efter](sprintera-plates-20261207/after-rear.png)

![Blender-delar](sprintera-plates-20261207/random.png)

![Blender-trådmodell](sprintera-plates-20261207/wire.png)

## Betyg

Helhetsbetyget kvarstår på **92/100** (21 + 25 + 18 + 20 + 8). Skyltarnas infästning och läsbarhet förbättras, men frontens form, lampornas optik, mer genomarbetad stötfångare och finare ytmaterial återstår till 99. Detta är inte en ombedömning av alla fordon.
