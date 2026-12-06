# Volva HT-9: modellgranskning 6 december 2026

Modellen är ett parkerat akutläkarfordon vid sjukhuset. Betyget går från 78 till 80 efter lampförbättringen, behålls på 80 efter karossuppföljningen och höjs till **82/100** efter de försänkta luftintagen. Efter frontens smådetaljer behålls betyget på 82 och efter baklampornas passform höjs det till **84/100**. Aktuella delbetyg: form 21/25, utformning 22/25, ytor 16/20, närbild 17/20 och spelvy 8/10. Målet 99 är inte uppnått.

## Ändringar

Utstickande blocklampor ersätts med svepta, avsmalnande hus som följer framskärmarna. Karossen har riktiga urtag bakom lamporna. Varje sida har tre reflektorkammare, separata ljuselement, en grenad ljusledare och en tunn ytterlins. Närbildsgranskningen fångade kaross som först skymde reflektorerna; detta korrigerades. Urtagskonturen undviker även två små trianglar som gav överlappningsfynd vid återimport.

Huv och hörn har fler formgivna tvärsnitt. Monoton kubisk interpolation behåller dimensionerna vid modellens uppmätta stationer. Sidotexten är vänd utåt och rättvänd. Källan är `tools/build_doctor_suv.py`, den redigerbara modellen `source_blender/doctor_suv.blend` och runtime-modellen `vehicles/doctor_suv.glb`.

## Verifiering efter huv- och lampändringen

- Blender 5.3: källkontroll utan fel, 24 varningar. Fyra oanvända materialplatser från skäroperationer accepteras i källan; de används inte av runtime-exporten. 20 dolda kontaktytor gäller dekor mot kaross och nav mot däck och återstår att optimera.
- Slutlig GLB-återimport med ordinarie 1 mm överlappningstolerans: 249 nätdelar, 65 209 trianglar, noll fel och 269 varningar. 249 varningar gäller delade UV-/normalhörn och 20 gäller dolda kontaktytor. Inga lösa hörn rapporteras. [Alla mätvärden och trianglar per nätdel](volva-ht9-body-qa.json).
- Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Godot 4.8 RC 2 granskades framifrån, bakifrån, i lampnärbild och från kupén med isolerade spardata. Yttermått: 5,090 × 2,151 × 1,871 m.
- `tests/hospital_handoff.gd` passerade: ambulansen lämnade patienten en gång och fick ett kvitto. Python-syntax och ändringarnas blanksteg kontrollerades.

Bilen är parkerad. Lampor, dörrar och kupéreglage är statiska. Den är inte provkörd som körbart fordon. Stötfångarens övriga utformning, kupé, nedre baklampor, panelindelning och material behöver mer arbete.

## Bildbevis

[Före lampändringen](../screenshots/model-survey/volva-ht9-front-before-20261206.png) · [Slutlig spelvy](../screenshots/model-survey/volva-ht9-body-after-20261206.png) · [Slutlig närbild](../screenshots/model-survey/volva-ht9-body-close-20261206.png).

## Oberoende referenser

- [Originalstrålkastare 2019–2020](https://www.ebay.com/itm/296292755322).
- [Reservdelsbilder för strålkastare 2020](https://www.ebay.com/b/Headlight-Assemblies-for-2020-Volvo-XC90/33710/bn_7119365820).
- [Akutläkarbil och varningsutrustning](https://standbygroup.com/se/referenser/volvo-xc90-akutlakarbil/).
- [Främre stötfångarkåpa 40000329 för 2020–2022](https://www.volvodealerparts.com/oem-parts/volvo-bumper-cover-40000329).

Referenserna vägleder form och komponentindelning. Ingen reservdelsbild eller tillverkarlogotyp har lagts i spelet. Artikelnumret innebär inte att spelgeometrin är en exakt reproduktion.

## Försänkta luftintag och nedre lampor

De tre svarta blocken på nedre fronten är ersatta med riktiga urtag i karossen. Varje öppning har en innerkammare med 4 mm väggtjocklek, tätning mot karossen och fyra lameller som når sina sidofästen. De två hörnöppningarna har separat metallinfattning och lins för den nedre lampan. Kamrarna följer den rundade karossen via en kopia av dess yta före skäroperationerna.

Den första kontrollen hittade för korta lameller och överlappande väggytor; dessa korrigerades. Även två fynd vid de nedre hörnöppningarna försvann efter justerad kontur. Slutmodellen kontrollerades med oförändrad tolerans på 1 mm.

- Källmodell: noll fel och 24 accepterade varningar av samma slag som ovan.
- Slutlig GLB: **268 nätdelar, 68 343 trianglar, 17 material, 5 064 048 byte**, noll fel och 288 varningar. 268 gäller delade UV-/normalhörn, 20 gäller de sedan tidigare accepterade dolda kontaktytorna. [Full kontroll och trianglar per nätdel](volva-ht9-bumper-qa.json).
- Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Godot 4.8 RC 2 granskades från normal kamerahöjd, i närbild och från låg vinkel samt från bakparti, vänstersida och kupé. Sjukhusöverlämningen passerade med isolerade spardata. Yttermåtten är oförändrade.
- **82/100**: utformning 21 → 22 och närbild 15 → 16. Övriga delbetyg är oförändrade. Kvar före 99: bland annat mer korrekt grill- och stötfångarform, panelskarvar, sensor-/spolardetaljer för vald variant, kupé, nedre baklampor och bättre material. Ritningsanrop och LOD-kostnad i körande spel återstår att mäta. Lamporna är fortfarande statiska.

[Helbil efter luftintagen](../screenshots/model-survey/volva-ht9-bumper-front-20261206.png) · [Låg närbild](../screenshots/model-survey/volva-ht9-bumper-low-20261206.png) · [Tidigare front](../screenshots/model-survey/volva-ht9-body-after-20261206.png).

Ny oberoende referens: [sprängskiss över frontkåpa, nedre grill och lampfästen för 2020](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t6-momentum--2-0l-l4-gas/body--bumper-and-components-front?assembly=4). Katalogen anger **31663490** som nedre grill. Referensen används för komponentindelning; modellen är en egen förenklad variant, inte en exakt reservdelskopia.

## Huvskarvar, givare och grillmonterade varningsljus

Huvens främre skarv och skarvarna mot framskärmarna följer den välvda ytan. De är tunna skuggfogar av geometri; huven är fortfarande en sluten, statisk panel. Fyra parkeringsgivare har lackerade centrum och separata mörka tätningar, orienterade efter stötfångarens lokala ytnormal. Två lackerade spolartäcklock har egna tunna ytterkanter. Fyra varningsmoduler har fästplattor, hus och tre separata blå optiska fält per modul i grillen. Optiken är modellerad i släckt läge och är inte ansluten till en ny blinkfunktion.

Betyget behålls på **82/100** (20 + 22 + 16 + 16 + 8) efter granskning i samma Godot-kamera. Fronten är mer komplett, men ändringen löser inte bristerna i huvudform, kupé, baklampor, ytor och övrig panelindelning.

- Blender-källkontroll: noll fel och 24 accepterade varningar av tidigare slag.
- GLB-återimport: **303 nätdelar, 75 235 trianglar, 18 material, 5 567 780 byte**, noll fel och 323 varningar. 303 gäller delade UV-/normalhörn och 20 gäller de tidigare redovisade dolda kontaktytorna. [Full kontroll och trianglar per nätdel](volva-ht9-fittings-qa.json).
- Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Helbil, frontnärbild och låg vinkel granskades i Godot 4.8 RC 2, tillsammans med bakparti, vänstersida och kupé. Yttermåtten är oförändrade. Sjukhusöverlämningen passerade med isolerade spardata. Ritningsanrop och LOD-kostnad återstår att mäta; detaljökningen är inte en verifierad prestandaförbättring.

[Helbil](../screenshots/model-survey/volva-ht9-fittings-front-20261206.png) · [Frontnärbild](../screenshots/model-survey/volva-ht9-fittings-close-20261206.png).

Nya reservdelsreferenser: [Professional Parts Swedens katalog, sida 28](https://www.proparts.se/dokument/bibliotek/File/pdfkataloger/1002_VOLVO.pdf#page=28) anger **31353364** och **31353365** för vänster respektive höger spolartäcklock, samt **31353366** och **31353367** för gångjärnen. [Sprängskiss över spolarkomponenterna för 2020](https://www.volvopartsgiant.com/parts-list/2020-volvo-xc90/headlights-lighting/headlamp-washers-wipers). [Standbys akutläkarbil](https://standbygroup.com/se/referenser/volvo-xc90-akutlakarbil/) används som utrustningsreferens. Spelets lock och ljusmoduler är förenklade egna delar; gångjärn och spolarmekanismer har inte modellerats eller animerats.

## Baklampornas passform och profil

De nedre blockhusen har ersatts med tunnare, ytpassade lamphus som följer karossens hörn. Framsidorna ligger ungefär 10 mm över den underliggande karossytan; deras baksidor går in i karossen. Röda optiska fält och den vita remsan är egna delar. Ljusledaren längs bakstolpen har en platt profil och en separat mörkröd infattning i stället för en rund slangprofil. Den följer stolpen och fortsätter över hörnet till den nedre lampan.

Första granskningen fångade överlappande ytor, onödigt tät geometri i den lilla vita remsan och en felaktig skarv vid bakrutans nedre hörn. Ytorna förtätades där hörnets form krävde det och förenklades i den lilla remsan. Den övre och nedre delen fick en uttrycklig övergång förbi fönstertätningen. Slutkontrollen kördes med samma 1 mm tolerans som tidigare.

- **84/100** (21 + 22 + 16 + 17 + 8): form 20 → 21 och närbild 16 → 17. Bättre lampprofil och passning ger höjningen. Kvar före 99 är bland annat kupé, hjul-/bromsdetaljer, övrig panelindelning, karossens huvudform och material. Baklamporna är fortfarande en förenklad variant med viss facettering, inte en exakt reservdelskopia.
- Källkontroll: noll fel och 24 tidigare accepterade varningar. Slutlig GLB: **305 nätdelar, 76 387 trianglar, 18 material, 5 703 848 byte**, noll fel och 325 varningar. 305 gäller delade UV-/normalhörn, 20 gäller tidigare redovisade dolda kontaktytor. [Full kontroll och trianglar per nätdel](volva-ht9-tail-qa.json).
- Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Samma bakre helbilskamera jämfördes före och efter i Godot 4.8 RC 2, kompletterat med två närvinklar. Sjukhusöverlämningen passerade med isolerade spardata. Ytterlängden minskar från 5,090 till **5,066 m** när lampornas utstick minskar; bredd 2,151 m och höjd 1,871 m är oförändrade. Bilen är parkerad och lamporna är statiska. Prestandakostnaden är ännu inte mätt i spelet.

[Före](../screenshots/model-survey/volva-ht9-tail-before-20261206.png) · [Efter](../screenshots/model-survey/volva-ht9-tail-after-20261206.png) · [Närbild](../screenshots/model-survey/volva-ht9-tail-close-20261206.png).

Oberoende referenser: [original höger baklampa märkt 31655920](https://www.ebay.com/itm/116264112834), [ersättningslampor med närbilder och sidoprofil](https://www.ebay.com/itm/286626781378), [vänster ersättningslampa märkt 31655919](https://www.ebay.com/itm/146630331263), [katalog över baklampor för 2020](https://www.volvodealerparts.com/v-2020-volvo-xc90--t6-r-design--2-0l-l4-gas/electrical--tail-lamps). Artikelnumren är referenser till avbildade varianter; de anger inte universell passning för alla marknader och utrustningar. De tidigare bifogade bakbilderna användes också i jämförelsen.
