# Volva HT-9: modellgranskning 6 december 2026

Modellen är ett parkerat akutläkarfordon vid sjukhuset. Aktuellt betyg efter fönsteröversynen 7 december är **88/100**: form 22/25, utformning 23/25, ytor 17/20, närbild 18/20 och spelvy 8/10. Målet 99 är inte uppnått. Tidigare ändringar och deras betyg finns nedan.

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

## Export och ritanrop

Det visuella betyget behålls på **84/100** (21 + 22 + 16 + 17 + 8). Källfilen i Blender är oförändrad och behåller 305 separat redigerbara nätdelar. Spelexporten slår nu ihop ogenomskinliga delar per material och direkt förälder. Tolv transparenta nätdelar hålls separata för djupsorteringen. De fyra hjulens pivoter och deras positioner bevaras. Hopslagningen sker i GLB-data efter Blender-exporten, så att de redan exporterade normalerna kan följa med utan ny beräkning av de små bevelytorna.

Slutexporten har **39 nätdelar, 76 387 trianglar, 18 material och 5 663 108 byte**. Materialdefinitionerna är identiska med basversionen. En oberoende jämförelse av globala hörnpositioner, normaler och UV-koordinater per material passerade med toleranserna 0,00001 m, 0,0001 respektive 0,00001. Hjulens fyra pivotpositioner är identiska. [Datakontrollen](volva-ht9-batch-vertices.json).

GLB-återimporten har noll fel och 74 varningar: 39 meddelanden om delade exporthörn, 18 om dolda kontaktytor och 17 om staplade UV-ytor efter hopslagningen. UV-staplingen accepteras för modellens otexturerade färgmaterial; inga bildtexturer ingår. De övriga varningarna gäller samma typer av sömmar och dolda kontaktytor som tidigare. Färre varningsmeddelanden innebär inte att det visuella betyget höjs. [Full kontroll och trianglar per nätdel](volva-ht9-batch-qa.json).

Mätningen gjordes i en isolerad provscen i Godot 4.8 RC 2, Compatibility/OpenGL på AMD Radeon Graphics, vid 900 × 562. Scenen innehåller bilen, ett markplan och en riktad ljuskälla. Varje läge värmdes upp i 30 bildrutor och mättes under tio bildrutor. Tre kameravinklar/avstånd provades med LOD-tröskel 0 och 1 samt med och utan skuggor. Tabellen visar räknarna med LOD 1 och utan skuggor; markplanet ingår.

| Vy | Ritanrop före | Ritanrop efter | Primitiver före | Primitiver efter |
| --- | ---: | ---: | ---: | ---: |
| Framifrån | 306 | 40 | 76 389 | 76 389 |
| Bakifrån | 306 | 40 | 76 389 | 76 389 |
| På avstånd | 306 | 40 | 75 668 | 76 389 |

Det är cirka **87 procent färre ritanrop i provscenen**. På avstånd ger den nya uppdelningen cirka 0,95 procent fler primitiv i Godots automatiska LOD. Det är en uppmätt avvägning, inte ett påstående om högre bildfrekvens. På denna Compatibility-backend ökade räknaren `visible_calls` med skuggor trots att `shadow_calls` förblev noll. De separata skuggsiffrorna används därför inte för slutsatser. Alla råvärden finns i [renderingsprovet](volva-ht9-batch-render.json).

Bildjämförelsen omfattar tolv identiska kamerainställningar. Som mest skilde 0,0087 procent av hela bildens pixlar mer än två av 255 steg i någon RGB-kanal. Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Helbil framifrån och bakifrån samt närbilder granskades också i den körande staden. Sjukhusöverlämningen passerade med isolerade spardata. Hela generatorn byggdes om i en separat katalog och skapade en byte-identisk GLB. En andra hopslagning av samma GLB ändrade inte filen. [Exportkedjans kontroller](volva-ht9-batch-pipeline.json).

[Före i provscenen](../screenshots/model-survey/volva-ht9-batch-before-20261206.png) · [Efter i provscenen](../screenshots/model-survey/volva-ht9-batch-after-20261206.png) · [I staden](../screenshots/model-survey/volva-ht9-batch-city-20261206.png).

Verktyget `tools/batch_static_glb.py` används av bilens generator och stöder här statiska, otexturerade triangelnät med positioner, normaler och en UV-uppsättning. Det avvisar animerade, skinnade och bildtexturerade GLB-filer. Renderingsprovet kan köras med separata spardata:

```sh
mkdir -p .cache
profile_data=$(mktemp -d "$PWD/.cache/doctor-render-data.XXXXXX")
profile_output=$(mktemp -d "$PWD/.cache/doctor-render-results.XXXXXX")
XDG_DATA_HOME="$profile_data" DOCTOR_PROFILE="$profile_output" \
  godot-4.8 --path . --rendering-method gl_compatibility \
  --script res://tools/measure_doctor_suv_render.gd
```

Detta är inte en FPS- eller frametidsmätning av hela staden eller av Android. Motsvarande mätning på målplattan återstår. [Godots råd om hopslagning av statiska nät](https://docs.godotengine.org/en/latest/tutorials/performance/gpu_optimization.html) och [LOD-tröskeln](https://docs.godotengine.org/en/stable/classes/class_viewport.html#class-viewport-property-mesh-lod-threshold) styrde metoden. En ny bildsökning använde [Standbys akutläkarbil](https://standbygroup.com/se/referenser/volvo-xc90-akutlakarbil/) som fortsatt form- och utrustningsreferens; denna exportändring lägger inte till nya former.

## Backspeglarnas infästning 7 december

Båda spegelhusen har fått en avrundad dörrfot och en kort bärande hals i grafitfinish. Delarna ansluter till dörrplåten och spegelhusets undersida. Tidigare saknades separata fästdelar. Samma befintliga material används, och spelexporten behåller 39 nätdelar efter materialhopslagningen. Blender-källan har nu 309 redigerbara nätdelar och exporten 76 819 trianglar, en ökning med 432 trianglar.

Källkontrollen passerade utan fel och med 24 varningar. GLB-återimporten passerade utan fel och med 74 varningar: delade exporthörn, dolda kontaktytor och staplade UV-ytor på otexturerade material. Källans fyra oanvända materialplatser från tidigare skäroperationer finns kvar; de används inte i spelexporten. Varningstyperna accepteras med samma begränsningar som i föregående granskning. [Trianglar per nätdel och samtliga exportfynd](volva-ht9-mirror-qa.json). Material-, delindelnings- och tunna trådvyer granskades från fyra håll.

Jämförbara närbilder före och efter granskades i Godot 4.8 RC 2, Compatibility, och båda speglarna kontrollerades i den körande staden med färska sparprofiler. Betyget behålls på **84/100** (21 + 22 + 16 + 17 + 8). Spegelglasets och husets övergripande form samt kupé och kaross behöver fortfarande förbättras. Den lilla infästningen räcker inte för högre helhetsbetyg. Bilen är fortsatt parkerad. `tests/hospital_handoff.gd` passerade med färsk sparprofil: patienten lämnades en gång och kvittot registrerades.

[Före](../screenshots/model-survey/volva-ht9-mirror-before-20261207.png) · [Efter](../screenshots/model-survey/volva-ht9-mirror-after-20261207.png) · [Infästning i staden](../screenshots/model-survey/volva-ht9-mirror-city-20261207.png).

Oberoende referenser: [spegelns sprängskiss och höger komplett enhet 31385658](https://www.volvopartscounter.com/oem-parts/volvo-mirror-assembly-31385658), [2020 års spegelkatalog med separata hus och nedre täckkåpor](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t8-r-design--2-0l-l4-electric-gas/electrical--mirrors?assembly=2). Artikelnumren anger avbildade varianter; ingen universell passning eller exakt uppmätt fästgeometri påstås.

## Sidopanelernas indelning 7 december

Fyra dörrar avgränsas nu med ytprojicerade mörka skarvar. B-stolpens skarv delas av fram- och bakdörr, hörnen har mjuka övergångar och nederkanterna följer plåten ovanför tröskelinsatsen. Handtagen flyttades mot respektive dörrs bakkant. Höger bakskärm fick en rundad tankluckekontur ovanför hjulöppningen. Linjerna är modellerade skuggfogar på den statiska karossen, inte öppningsbara dörrar eller genomskärningar.

Betyget höjs från 84 till **85/100**: 21 + 23 + 16 + 17 + 8. Utformningen blir tydligare i sidovy och dörrhandtagen hör nu till de synliga panelerna. Silhuett, fönstergeometri, kupé och material håller fortfarande tillbaka helheten. Målet 99 är inte uppnått.

Blender-källan har 316 redigerbara nätdelar. Spelexporten behåller 39 nätdelar och 18 material, men växer från 76 819 till **82 579 trianglar** och från 5 694 628 till **6 099 364 byte**. Ingen förbättring av bildfrekvens påstås för denna detaljökning. Källkontrollen passerade med noll fel och 24 varningar: fyra oanvända materialplatser från tidigare skäroperationer och tjugo meddelanden om dolda kontaktytor.

GLB-återimporten passerade med noll fel och 75 varningar: 39 om avsiktligt delade exporthörn, 17 om staplade UV-ytor på otexturerade färgmaterial och 19 om dolda kontaktytor. Det ytterligare kontaktfyndet jämfört med spegelversionen gäller skarvarnas anslutning till reflexfilmen. De små dolda kontaktytorna accepteras i denna version; ingen separat bildtextur används eller bakas på de staplade UV-ytorna. [Alla fynd och trianglar per nätdel](volva-ht9-doors-qa.json).

Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Jämförbara sidovyer, dörrnärbild och tanklucka granskades i Godot 4.8 RC 2/Compatibility. I huvudscenen granskades hela sidan, en sned vy och tankluckan. Sjukhusöverlämningen passerade med färsk sparprofil: patienten lämnades en gång och kvittot registrerades.

[Före](../screenshots/model-survey/volva-ht9-doors-before-20261207.png) · [Efter](../screenshots/model-survey/volva-ht9-doors-after-20261207.png) · [Närbild](../screenshots/model-survey/volva-ht9-doors-close-20261207.png) · [I staden](../screenshots/model-survey/volva-ht9-doors-city-20261207.png) · [Tanklucka](../screenshots/model-survey/volva-ht9-fuel-city-20261207.png).

Oberoende referenser: [2020 XC90, dörrar och paneldelar](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t6-inscription--2-0l-l4-gas/body--doors), [2020 XC90, sidovy](https://www.njuskalo.hr/auti/volvo-xc90-b5d-awd-oglas-42150056). Referenserna används för panelernas samband och placering, inte som exakta mätningar.

## Hjul, bromsar och innerskärmar 7 december

De platta fälgskivorna och raka blockekrarna ersätts med ihåliga grafitfärgade fälgbanor, separat bearbetad fälgkant och fem förgrenade ekerpar. Ekrarna har gjutna mörka sidor och ljusare framsidor. Fem sexkantiga hjulskruvar sitter i mörka säten runt en neutral centrumkåpa utan tillverkarlogotyp. Däcken har välvda sidor, 275 mm största sektionsbredd och fyra längsgående dräneringsspår. Den tidigare rullradien 379 mm behålls för markkontakten; formen är inspirerad av 275/45 R20 och är inte en exakt kopia av ett specifikt däck.

Bakom ekrarna syns matta bromsskivor med diameter 366 mm fram och 340 mm bak, nav och förenklade bromsok. Oken och de mörka innerskärmarna sitter under bilens fasta rot. Däck, fälgar, nav och skivor ligger under respektive hjulpivot. Närbildsgranskningen fångade både gul kaross bakom de nya öppningarna och en för ljus fälgbana. Mörka innerplattor och målad insida åtgärdade detta innan leverans.

Betyget höjs från 85 till **87/100**: 21 + 23 + 17 + 18 + 8. Ytor och närbild får ett poäng vardera för materialskillnaderna och hjulens synliga djup. Huvudsiluett och spelvy får inte högre betyg. Kaross, fönster, kupé och lack behöver fortfarande mer arbete. Däcken saknar bland annat tvärgående slitbanespår och finare sidodetaljer. Bromsok och innerskärmar är förenklade; kompletta ventilationskanaler och hjulupphängningar är inte modellerade.

Källmodellen har **384 nätdelar**. GLB-exporten har **49 nätdelar, 115 411 trianglar, 21 material och 8 434 504 byte**. Föregående version hade 39 nätdelar, 82 579 trianglar, 18 material och 6 099 364 byte. Det är en tydlig detalj- och resursökning. Den här granskningen mäter inte bildtid eller FPS på surfplatta; den tidigare renderingsmätningen ovan gäller en äldre geometri.

Blender 5.3-källkontrollen passerade med noll fel och 24 varningar: fyra oanvända materialplatser från tidigare skäroperationer och tjugo meddelanden om dolda kontaktytor. GLB-återimporten passerade med noll fel och 96 varningar: 49 om delade exporthörn, 27 om staplade UV-ytor på otexturerade färgmaterial och 20 om dolda kontaktytor. Dessa sömmar, materialanpassade UV-staplingar och små dolda anslutningar accepteras i denna version. Inga bildtexturer bakas på dem. [Full exportkontroll med trianglar per nätdel](volva-ht9-wheels-qa.json).

Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Jämförbara sidovyer, hjulnärbilder och sneda hjulvyer granskades i Godot 4.8 RC 2/Compatibility. Hela sidan, en sned helbil och hjulet granskades även i huvudscenen. Ett separat Godot-prov roterade alla fyra hjul −180°, −90°, 0°, 90° och 180°. Pivotpositionerna bevarades, däcken behöll markkontakt inom 0,2 mm och bromsoken stod kvar. [Pivot- och rotationsresultat](volva-ht9-wheels-sweep.json). Detta är ett rotationsprov av en parkerad modell, inte en provkörning av ett körbart akutläkarfordon. Sjukhusöverlämningen passerade med färsk sparprofil.

[Före](../screenshots/model-survey/volva-ht9-wheel-before-20261207.png) · [Efter](../screenshots/model-survey/volva-ht9-wheel-after-20261207.png) · [Sned hjulvy](../screenshots/model-survey/volva-ht9-wheel-oblique-20261207.png) · [Hjul i staden](../screenshots/model-survey/volva-ht9-wheel-city-20261207.png) · [Helbil](../screenshots/model-survey/volva-ht9-wheels-city-20261207.png).

Oberoende referenser: [20-tumsfälg med fem dubbla ekrar, 31381202, och rekommenderad däckdimension](https://www.volvodealeraccessories.com/sku/31381202.html), [2020 års tekniska specifikationer och bromsvarianter](https://www.volvoclub.org.uk/pdf/xc90/xc90_2020_techspecs-2.pdf), [bromsrotorer och tillhörande delar](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t8-r-design--2-0l-l4-gas/brakes--drums-and-rotors), [innerskärmar och fästen](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t6-inscription--2-0l-l4-gas/body--fender-and-components). Artikelnummer och varianter är formreferenser, inte ett påstående om universell passning eller en bestämd verklig akutläkarbils utrustning.

## Fönsterlinje och sidoglas 7 december

Den extra målade stolpen i främre dörrutan togs bort på båda sidor. Två små plana glasfält ersattes av en sammanhängande främre dörruta. Alla sex sidorutor fick rundade hörn, svag välvning, 6 mm modellerad tjocklek och mörka kanaler i matt gummimaterial. Glasens ytor följer de befintliga nedre och övre fästpunkterna; rutorna är statiska. Bakre dörrglas och fasta bakre sidoglas har en separat mörkare toning. Vindrutans och främre dörrglasets ljusare material behålls.

Första kontrollen hittade fyra överlappningsfynd mellan glasens baksidor och de omgivande kanalerna. Kanalernas yttre läpp flyttades 4,5 mm utåt så att den omsluter kanten utan att dela glasyta. Slutversionen byggdes om från generatorn med det matta materialet och kontrollerades på nytt.

Betyget höjs från 87 till **88/100**: 22 + 23 + 17 + 18 + 8. Form får ett poäng för den mer sammanhängande främre rutan och den rundade infattningen. Karossproportioner, tak- och stolpanslutningar, kupé och lack behöver fortfarande mer arbete; den här ändringen innebär inte att hela bilens form är färdig. Bilen är fortsatt parkerad.

Blender-källan har **386 nätdelar**. Spelexporten har **48 nätdelar, 124 387 trianglar, 22 material och 9 082 488 byte**. Föregående hjulversion hade 49 nätdelar och 115 411 trianglar. Färre nätdelar innebär alltså inte färre trianglar, och ingen förbättring av bildtid eller FPS påstås.

Källkontrollen i Blender 5.3 passerade utan fel och med 24 varningar: fyra oanvända materialplatser från tidigare skäroperationer och tjugo meddelanden om dolda kontaktytor. GLB-återimporten passerade utan fel och med 96 varningar: 48 om delade exporthörn, 28 om staplade UV-ytor på otexturerade färgmaterial och 20 om dolda kontaktytor. De avsiktliga exportsömmarna, UV-staplingarna och dolda anslutningarna accepteras med samma begränsning som tidigare: inga bildtexturer bakas på dem. [Full exportkontroll och trianglar per nätdel](volva-ht9-glazing-qa.json).

Material-, delindelnings- och tunna trådvyer granskades från fyra håll. Matchade sidovyer samt närbilder av främre och bakre glas granskades i Godot 4.8 RC 2/Compatibility. Båda sidor granskades även i huvudscenen efter den slutliga materialändringen. `tests/hospital_handoff.gd` passerade med färsk sparprofil: patienten lämnades en gång och kvittot registrerades.

[Före](../screenshots/model-survey/volva-ht9-glass-before-20261207.png) · [Efter](../screenshots/model-survey/volva-ht9-glass-after-20261207.png) · [Främre glas i staden](../screenshots/model-survey/volva-ht9-glass-front-city-20261207.png) · [Bakre glas](../screenshots/model-survey/volva-ht9-glass-rear-city-20261207.png) · [Motsatt sida](../screenshots/model-survey/volva-ht9-glass-opposite-city-20261207.png).

Oberoende referenser: [2020 års främre dörrglas och glaskanaler](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t6-r-design--2-0l-l4-gas/body--glass-front-door), [fristående yttre glaslist 32205571](https://autopublic.org/en/carpart/32205571-volvo-xc90-2015-2022-suv-front-door-strip-to-the-glass-exterior-AP1669721904), [fönsterkanal med reservdelsbilder](https://www.originauto.com.br/canaleta-vidro-porta-volvo-xc90-2020-2021-dianteira-esquerda). Reservdelsbilderna används som form- och materialreferenser, inte som exakta mätningar eller kopierade texturer.


## Karossbearbetning 7 december

Karossens tvärsnitt har mjukare övergångar och hjulöppningarna har en integrerad, svagt utpressad kant. Folien klipps mot hjulöppningen i stället för att lämna trappsteg, och både folie och sidotext bryts vid fogen mellan fram- och bakdörr. Färgfilmen är ett tunt ytark som projiceras efter karossens kantrundning. Luftintagens innerväggar använder ett vinkelrätt indrag. Fyra parkeringsgivare sitter i skurna säten; de två inre givarna flyttades 14 mm upp för att undvika en sammanfallande skärkant. Välvda ändytor byggs med explicita triangelfläktar.

Betyget behålls på **88/100** (22 + 23 + 17 + 18 + 8). Hjulöppningens foliekant och tvärsnittens övergångar är bättre, men den stora kupéformen, takstolparna och inredningens form är fortfarande tydligt förenklade i snedvyn. Bilen är parkerad och dess reglage är statiska.

Källan har **386 nätdelar**. Spelexporten har **48 nätdelar, 140 684 trianglar, 22 material och 10 256 548 byte**. Föregående fönsterversion hade 124 387 trianglar och 9 082 488 byte; kaross- och foliearbetet har alltså ökat geometrin. Ingen FPS-vinst påstås.

Slutkontrollen i Blender 5.3 passerade både [källan](volva-ht9-surfacing-source-qa.json) och [GLB-återimporten](volva-ht9-surfacing-glb-qa.json) utan fel. Källans 24 varningar gäller fyra oanvända materialplatser från skäroperationer och tjugo dolda kontaktytor. Exportens 94 varningar gäller 48 delade UV-/normalhörn, 28 staplade UV-ytor på otexturerade färgmaterial och 18 dolda kontaktytor. Dessa accepteras för den statiska modellen utan bildtexturbakning; de innebär fortfarande förbättringsmöjligheter för dold geometri.

Granskningsverktyget rättades efter att exportens delade hörn gav falska z-fighting-fynd. Alla 17 par i diagnosen hade gemensamma hörnpositioner men noll projicerad överlappsyta. En areakontroll bekräftar nu varje kandidat innan den rapporteras; avståndstoleransen 1 mm och kontaktgränsen 5 mm behålls. Sju regressionstester täcker kant- och hörnkontakt, mycket små separerade trianglar, verkliga hela och partiella överlapp i flera skalor, vertikala ytor och de 17 exporterade paren. Ingen sammanfogning av exporthörn eller sänkt avståndstolerans behövs för den godkända kontrollen.

[Materialvy](../screenshots/model-survey/volva-ht9-surfacing-material-20261207.png), [delindelning](../screenshots/model-survey/volva-ht9-surfacing-random-20261207.png) och [trådvy](../screenshots/model-survey/volva-ht9-surfacing-wire-20261207.png) granskades från fyra håll. Slutexporten importerades och granskades i Godot 4.8 RC 2/Compatibility: [snedvy](../screenshots/model-survey/volva-ht9-surfacing-oblique-city-20261207.png), [sidovy](../screenshots/model-survey/volva-ht9-surfacing-side-city-20261207.png), [hjulöppning](../screenshots/model-survey/volva-ht9-surfacing-arch-city-20261207.png). Sjukhusprovet passerade på karossversionen före den avslutande rensningen av lösa kanter; inga uppdrags- eller körkoder ändrades.

Oberoende referenser: [2020 års främre stötfångare och parkeringsgivare](https://www.volvopartscounter.com/v-2020-volvo-xc90--t6-inscription--2-0l-l4-gas/body--bumper-and-components-front?assembly=2), [2020 års broschyr](https://images.jazelc.com/uploads/galpinvolvo/2020-Volvo-XC90-Brochure.pdf), [karossreparation med före- och efterbilder](https://www.carcon.co.jp/shop-report/shop-05173109/detail/94397/), [dörrarnas passning och karosslinjer](https://www.torino-cars.com/blog/2022/08/22354/). Bilderna används som formreferenser; inga mått påstås vara uppmätta ur fotografierna.


## Tak och formade kupéstolpar 7 december

De åtta runda stolprören har ersatts av slutna, grunda profiler med plana välvda framsidor, smala kantfaser och varierande bredd mellan A-, B-, C- och D-stolparna. Stolparnas överkanter slutar vid takytan. Sidorutorna har passats om vid B-, C- och D-stolparna så att de mörka glaskanalerna får plats bredvid profilerna.

Takplåten har en 18 mm tjock, jämnt välvd yta med tätare, mjukt interpolerade längdsnitt. Fram- och bakkant böjer av mot glasets välvning och har slutna kantremsor. Vindrutans och bakrutans överkanter följer takprofilen. Takräckenas fyra ändinfästningar följer den nya takhöjden. Den första spelbilden visade en uppstickande främre stolpkant och en för hög bakre räckesände; båda passades om före slutgranskningen.

Betyget behålls på **88/100** (22 + 23 + 17 + 18 + 8). Profilerna läser tydligare som karossplåt i närbild, men ändringen räcker inte för ett högre heltal i helhetsbedömningen. Den övergripande huvudformen, takets anslutningar och den förenklade instrumentpanelen och inredningen behöver fortsatt arbete. Bilen är parkerad, utan förare och med statiska reglage; inga kör- eller uppdragsfunktioner har tillkommit.

Källan har fortfarande **386 nätdelar**. Slutexporten har **48 nätdelar, 145 406 trianglar, 22 material och 10 586 264 byte**. Föregående karossversion hade 140 684 trianglar och 10 256 548 byte. [Källkontrollen](volva-ht9-cabin-source-qa.json) och [GLB-återimporten](volva-ht9-cabin-glb-qa.json) passerade i Blender 5.3 med noll fel. Källans 24 varningar gäller fyra oanvända materialplatser och tjugo dolda kontaktytor. Exportens 94 varningar gäller 48 delade UV-/normalhörn, 28 staplade UV-ytor på otexturerade färgmaterial och 18 dolda kontaktytor. Dessa accepteras för den statiska modellen utan bildtexturbakning, med samma begränsningar som i föregående granskning.

[Materialvy](../screenshots/model-survey/volva-ht9-cabin-material-20261207.png), [delindelning](../screenshots/model-survey/volva-ht9-cabin-random-20261207.png) och [trådvy](../screenshots/model-survey/volva-ht9-cabin-wire-20261207.png) granskades från fyra håll. Matchade sidovyer i Godot 4.8 RC 2 visar [före](../screenshots/model-survey/volva-ht9-cabin-side-before-20261207.png) och [efter](../screenshots/model-survey/volva-ht9-cabin-side-after-20261207.png). Slutexporten importerades och granskades även i huvudscenen: [stolpar och vindruta](../screenshots/model-survey/volva-ht9-cabin-pillar-city-20261207.png), [tak och räcken](../screenshots/model-survey/volva-ht9-cabin-roof-city-20261207.png), [sidoprofil](../screenshots/model-survey/volva-ht9-cabin-side-city-20261207.png). Ingen FPS-vinst eller ny uppdragsverifiering påstås.

Oberoende referenser: [2020 års broschyr, omslagets sidoprofil samt exteriörbilder](https://images.jazelc.com/uploads/galpinvolvo/2020-Volvo-XC90-Brochure.pdf), [sidostolpar och inre beklädnader](https://volvo.oempartsonline.com/v-2020-volvo-xc90--t6-inscription--2-0l-l4-gas/body--side-pillar), [ram- och takkomponenter](https://www.volvopartscounter.com/v-2020-volvo-xc90--t5-r-design--2-0l-l4-gas/body--frame?assembly=4). Former och anslutningar är visuellt tolkade; profilernas bredd och tjocklek är modellval, inte reservdelsmått.
