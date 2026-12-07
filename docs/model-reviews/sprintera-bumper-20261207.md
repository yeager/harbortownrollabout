# Sprintera: formad frontstötfångare och nedre luftintag

2026-12-07. Den tidigare låga, raka stötfångarlisten har ersatts med en sammanhängande plastform som följer nosen och viker runt hörnen. Bredden är 2,07 meter, största djupet cirka 0,62 meter och största höjden 0,38 meter. Undersidan ligger som lägst på z=0,27 meter i Blender.

## Konstruktion

- 25 tvärsnitt formar stötfångaren över bilens bredd. Kanterna är fasade och hörnen går bakåt mot karossen.
- Ett verkligt urtag i karossen ger plasten plats. Första helbilsbilden avslöjade att karossen annars dolde hörnen, vilket inte framgick av den isolerade delgranskningen.
- Nedre luftintaget har genomgående öppning, två försänkta horisontella ribbor, tre stöd och ett mörkt bakstycke. Den främre registreringsskylten har flyttats 33 mm uppåt för att ge plats.
- Sammanfallande ytor vid urtag och bakstycke rättades efter QA. Den slutliga stötfångaren har 576 trianglar, en sammanhängande sluten yta och inga rapporterade UV-överlapp.

## Referenser

- [Original W907/W910-front hos VVParts](https://vvparts.de/products/original-mercedes-stossstange-stossfanger-w907-w910-vorne-sprinter-fur-led).
- [W907-stötfångare med grill, reservdelsbild](https://www.kleinanzeigen.de/s-anzeige/stossstange-vorne-mercedes-sprinter-w907-mit-grill-wie-neu/2693914522-223-3813).
- [W907-delar till främre grill](https://www.ebay.com/itm/306617921580).

Endast W907-referenser användes för denna ändring. Äldre W906-delar och tuningpaket som dök upp i sökningen användes inte som formmall. Spelets form är en förenklad egen modell; reservdelarnas mått är inte uppmätta kopior. Varumärkesemblem har inte lagts till.

## Verifiering

Blender 5.3-källan och återimporterad GLB passerade utan fel. Källan har 69 accepterade varningar: 36 plana månghörningar, 12 rapporter om delade vertexpositioner, 20 rapporter om dolda kontaktytor och en innesluten del. GLB har 180: 160 UV-/normalsömmar och 20 kontaktrapporter. De tillkommande kontakterna ligger vid stöd, ribbor och deras sammanfogningar. De behålls som avsiktliga anslutningar; tidigare varningskategorier är redovisade i [skyltgranskningen](sprintera-plates-20261207.md). Inga sammanfallande ytor eller fel återstår i den slutliga kontrollen.

Exporten innehåller **160 meshresurser, 57 854 trianglar och 18 material**, totalt **2 371 156 byte**. [Käll-QA](sprintera-bumper-20261207/source-qa.json) · [GLB-QA](sprintera-bumper-20261207/glb-qa.json) · [Export](sprintera-bumper-20261207/export.json).

Framhjulen kontrollerades i 552 lägen: styrning −33 till +33 grader i tregraderssteg, rullning i 30-graderssteg. Inga triangelytor i däcken korsar stötfångaren eller intagets sex delar i dessa provlägen. Provet omfattar dessa delar och diskreta lägen, inte alla karossdelar eller kontinuerlig frigång. Modellen är fortfarande parkerad, inte ett nytt körbart fordon. [Frigångsresultat](sprintera-bumper-20261207/wheel-sweep.json).

Frigångsprovet kan köras från projektroten:

```sh
/snap/blender/current/blender --background --factory-startup --python-exit-code 1 --python tools/check_sprintera_bumper_clearance.py
```

Godot 4.8 RC 2: matchade helbils- och närbilder granskade efter återimport, liksom Blender-vyer i material, slumpfärger och trådmodell. Dekorprovet passerade för alla sju språk. Parkeringsprovet passerade, inklusive modellfrigång, dörråtkomst och sex motoriserade utfarter för de körbara grannfordonen. [Dekorprov](sprintera-bumper-20261207/livery.log) · [Parkeringsprov](sprintera-bumper-20261207/parking.log).

## Bilder

![Helbil före](sprintera-bumper-20261207/before-wide.png)

![Helbil efter](sprintera-bumper-20261207/after-wide.png)

![Närbild före](sprintera-bumper-20261207/before-close.png)

![Närbild efter](sprintera-bumper-20261207/after-close.png)

![Delar](sprintera-bumper-20261207/assembly-random.png)

![Material](sprintera-bumper-20261207/assembly-material.png)

![Trådmodell](sprintera-bumper-20261207/assembly-wire.png)

## Betyg

Form höjs från 21 till 22. Totalt **93/100** (22 + 25 + 18 + 20 + 8). Fronten får en mer sammanhängande nedre volym och synliga återgångar mot sidorna. Lampornas optik, finare plaststruktur, sidofickor och mer genomarbetade infästningar återstår till 99. Detta är inte ett påstående om att modellens alla detaljer är färdiga.
