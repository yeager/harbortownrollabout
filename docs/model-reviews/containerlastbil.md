# Containerlastbil med krokväxlare

Den första modellen återanvänder spelets treaxliga chassi och interiör. Påbyggnaden har separata löpskenor, bakrullar, transportlås, sidounderkörningsskydd och en ledad krokarm. Containern har en egen rot för lastning och lossning, med förstärkningsribbor, dörrreglar, rullar och krokbygel.

Användarens bilder styr hyttens färg, den öppna lastväxlarramen och containerns proportioner. Tillverkarnas referenser visar placeringen av bakrullar, krokarm och transportlås. Spelets modell använder egna färger och detaljer.

- [Hiab Multilift Ultima 21S, treaxligt chassi](https://www.hiab.com/en-gb/product-finder/hooklifts--skiploaders/multilift/multilift-ultima-21s)
- [Hiab Multilift, tekniska bilder av krokväxlaren](https://cms.hiab.com/globalassets/documents/local/united-states/ultima-21-26-_-30---hooklift-tech-data.pdf#page=1)
- [Palfinger, illustrationer av lossning av rullcontainer](https://pacto.com.au/ws/media-library/5d59c80a37ab4ce496c1b935367b0548/hookloader-operator-manual.pdf#page=72)

## Speltest

Godot 4.8 RC 2 körde lastbilen från fordonsvalet, inklusive framåt, styrning, bromsning och backning. Uppdragstestet kontrollerade tillfarten, upphämtningsmarkören, lastning, lastens infästning, lossning, belöning och omstart. Lastningen granskades visuellt i spelet. Hämtning och lämning ligger i varsin ruta på terminalen, med gemensam infart.

## Förarplats

Hytten har tygklädda stolar med separata sidostöd, stolskenor, nackstöd och bälteslås. Räfflade gummimattor, formade dörrpaneler med armstöd och en vinklad mittkonsol ingår. Axel och Alma använder varsin sittställning. Spelet mätte 108 mm över Axels huvud och 147 mm över Almas. Testet kontrollerade även kontakten mellan sits och höft, båda fötternas kontakt med mattan och handflatornas grepp om ratten.

- [Scania P-seriens hyttbilder med säten, dörrpanel och instrumentpanel](https://www.scania.com/content/dam/scanianoe/market/au/products-and-services/trucks/g500-promotion/SCA0567-Launch-Brochure.pdf#page=6)
- [Scania om den välvda instrumentpanelen och förarens sikt över ratten](https://www.scania.com/content/dam/group/investor-relations/financial-reports/annual-reports/2003-en-scania-annual-report.pdf#page=27)

Båda förarprofilerna mättes och granskades visuellt i Godot 4.8 RC 2. [Aktuell ombedömning 60/100](../Modellbetyg.md#containerlastbil-med-krokväxlare).


## Instrumenthus

Kåpan har radier, en infästning mot instrumentbrädan och två mätare med separata sargar, skalstreck och visare. Hastighetsmätaren och den digitala displayen använder samma uppmätta fart. Varvräknaren använder en uppskattning baserad på fart och motorbelastning. Testet kontrollerade både nolläget och 36 km/h.

- [Instrument och ratt i en treaxlig P420-krokväxlare](https://www.njuskalo.hr/kamioni-kiperi/scania-p420-6x4-palfinger-abroll-epsilon-kran-grajfer-oglas-42350178)


## Hjul och hjulhus

De sex hjulnaven bär tio däck. De fyra bakre hjulnaven har dubbla däck och navkåpor för drivaxeln. Framhjulen har styrnav, formade hjulhus och infällda fotsteg. Däckens rundade skuldror och längsgående spår är modellerade i geometrin. Fälgarna har en pressad profil, tio muttrar och mörka ventilationsförsänkningar.

Godot-testet kontrollerar antal däck och muttrar, markkontakt, de dubbla bakdäckens frigång mot rambalkarna samt minst 25 mm radiell frigång mot framskärmarna vid 23 styrvinklar per sida.

- [Scania R420 6×4 krokväxlar­chassi](https://www.degrootetrucks.com/en/trucks/hooklift-system/scania-r420-6x4-18061225)
- [Bakaxlar, nav och stänkskärmar på en verklig krokväxlare](https://www.kleyntrucks.com/en/vehicle/details/323024/SCANIAR520)


## Hyttens övre kaross

Det pressade taket har rundade hörn. Vindrutan och sidorutorna har ramprofiler, formade stolpar och separata tätningslister. Solskyddet har egna fästen. De dubbla spegelhusen har separata armar, och hyttens bakvägg har en sluten nedre del med invändig textilpanel. Kabinens utsida granskades framifrån och snett bakifrån i Godot. Testet kontrollerade takfyrarnas infästning, solskyddets höjd vid rutan, speglarnas placering och förarnas huvudfrigång.

- [Hyttens taklinje och vindruta på en P 360-krokväxlare](https://www.mascus.co.nz/transportation/hook-lift-trucks/scania-p-360/trmvm2eq.html)
- [Rutramar och dubbla spegelhus på en P420-krokväxlare](https://www.truck1.eu/trucks/hook-lifts/scania-p420-6x2-4-a10299459.html)


## Front och belysning

Fronten har en försänkt kylarmaskering med lameller, tre horisontella tvärslåar och ett separat nedre luftintag. Stötfångarens hörn följer hyttens sidor och ansluter till fotstegen. Varje strålkastare har reflektorer och projektorer bakom ett genomskinligt glas. Det orange blinkersglaset används av spelets körriktningsvisare. Halvljusets ljuskäglor utgår från strålkastarnas lägen, och projektorlinserna tänds i nattläge. De nedre extraljusen är modellerade detaljer.

- [Frontplåt, stötfångare och strålkastarhus på en P420](https://www.truck1.eu/trucks/hook-lifts/scania-p420-6x2-4-a10299459.html)
- [Stötfångarens nedre lampor och infattning på en G450](https://www.blinto.de/auction/Scania-G450-LoF-Zul-4x4-2-Kreis-Hydraulik-112487-16999/)


## Krokväxlarens hydraulik

Dubbla cylindrar sitter i chassit med separata tappar, kolvstångsören, glander och slanganslutningar. Cylinderhusen vrider sig runt basfästena. Kolvstängerna förlängs mot de båda rörliga tapparna på tippramen. Godot-testet mätte båda ändarna av varje kolvstång vid 90 tidssteg över lastning och lossning, inklusive hopfällt läge. Toleransen vid fästena är 1 mm. Krokarmens rörelse vid första kontakt har därefter byggts om.

- [Krokväxlarchassi och cylindrar på Multilift Ultima 21S](https://www.moeller-fahrzeugbau.de/fahrzeuge/kaufen-detail.html/999010_hiab-multilift-abrollkipper-ultima-21s-5900)
- [Cylindrar och slangdragning i Hiabs referensbilder](https://www.hiab.com/en-us/campaigns/galfab--multilift)


## Krokens rörelse

Lastbilen riktar in sig i rutan, för kroken till bygeln och flyttar containern först därefter. Vid lossning följer krok och container samma bana i omvänd riktning innan kroken går tillbaka till körläge. Testet kontrollerade att containern låg still fram till krokens ankomst, att avståndet mellan kroken och bygeln höll sig under 12 mm i lastnings- och lossningsfasen samt att ramen stannade över sitt nedre ändläge. Stödhöjden ersattes senare med beräknad kontakt mot de modellerade bakrullarna.

- [Illustrationer av krokens ingrepp och lastningsrörelse](https://cms.hiab.com/contentassets/6ff9833f2e7748d3ae9c998f9a7669dd/multilift---optima---operator-manual.pdf#page=30)


## Chassi och containerns ytor

Containersidorna har målad stålplåt med slitage längs nederkanten. Golvet har en egen ytbehandling med längsgående repor efter lastning. Slitaget ligger i delarnas lokala koordinater och följer containern. Pressade förstärkningar, svetsfogar och gångjärnsplattor är modellerade. Chassits målade balkar har högre strävhet och lägre metallvärde än löpskenornas blanka kontaktytor. Sidounderkörningsskydden använder borstad aluminium.

- [Slitet golv, väggar och svetsar på en CMT-krokcontainer](https://www.blinto.se/auction/Krokcontainer-cmt-239310-156784/)
- [Slitage på målad plåt, förstärkningar och lastytor på ett lastväxlarflak](https://www.retrade.eu/aitem/515541/Lastv%C3%A4xlarflak_20_Kubik_CMT__Hooklift_Bodies_20_Cc)


## Återuppta uppdraget

Spelet sparar steget vid accepterat uppdrag, färdig lastning och slutförd lossning. Vid avbrott mitt i en rörelse ställer **Fortsätt** åter containern på marken vid hämtningen eller på flaket vid lämningen. Det avbrutna arbetsmomentet kan sedan startas från telefonen. Ett avslutat uppdrag återställer den levererade containern i rutan och behåller den ursprungliga belöningen. Testet laddar om sparfilen efter tre avbrott och kontrollerar även äldre sparningar utan containeruppdrag.


## Kontakt mellan underskenor och bakrullar

Containern vilar först på sina markrullar. När underskenorna når lastbilens bakrullar följer animationen tangenten mellan rullarna och skenornas undersidor. Rullarna roterar i takt med att skenorna passerar. Deras ovankant ligger i samma plan som de fasta stödskenorna i transportläge. Godot-testet mätte högst 1 mm avvikelse mellan rulle och underskena vid kontakt under lastning och lossning.

- [Bakrullarnas placering och hur containern riktas in](https://cms.hiab.com/contentassets/6ff9833f2e7748d3ae9c998f9a7669dd/multilift---optima---operator-manual.pdf#page=23)

### Transportlås

Två vridbara låsklor stödjs av separata konsoler och tappar utanför löpskenorna. Klorna fälls in över containerns anslag när den har lagt sig på ramen. Före lossning svänger de ut så att anslagen kan passera. Uppdragsprovet kontrollerar låsens läge under lastning, transport och lossning samt spelet mellan klo och anslag. [Tillverkarens illustration av utvändiga containerlås](https://cms.hiab.com/contentassets/6ff9833f2e7748d3ae9c998f9a7669dd/multilift---optima---operator-manual.pdf#page=77).

### Containerns golvram

Golvplåten vilar på tolv C-profiler som går mellan de svetsade kantbalkarna. Löpskenorna sitter kvar under tvärbalkarna och bär mot bakrullarna. Uppdragsprovet verifierar kontakten mellan löpskena och rulle samt transportlåsens funktion. [Tillverkarens specifikation för tvärbalkar och löpskenor](https://rolloffs.net/products/rectangle-rolloffs).

### Bakre underkörningsskydd och lyktor

Det rundade underkörningsskyddet har två stag till chassibalkarna, en separat tvärbalk och röda reflexer. Kombinationslyktorna sitter på egna konsoler med tätade hus, linser och fästskruvar. Positionsljus, bromsljus, backljus och blinkers använder spelets ordinarie ljusstyrning. [Bakvyer på krokväxlaren](https://zetterbergs.se/wp-content/uploads/2024/04/Hooklift-Livab-ZVX17_ENG.pdf#page=2).

### Sidoutrustning på chassit

Höger sida har en borstad hydrauloljetank med påfyllningslock, returfilter, nivåglas och tankband. Vänster sida har ett verktygsskåp med dörrlist, gångjärn och två infällda låshandtag. Tank, skåp och sidoskydd har separata fästen till längsbalkarna. [Krokväxlare med tank och verktygsskåp](https://www.hiab.com/en-gb/media/hiab-news-and-stories/new-multilift-hooklift-for-marius-pedersen-in-denmark).

### Sammanhängande tak och bakvägg

En sammanhängande skalform rundar av taket bakåt och övergår i en nästan lodrät bakvägg. Ytterhörnen smalnar av mot B-stolparna. Takets plana mittparti bär de båda varningsfyrarna. Frigången mäts från respektive förares huvud till skalets faktiska undersida. [Chassivyer och hyttprofil för FH 460](https://a1-truck.com/en/40308_Volvo-Abrollkipper-LKW-7-5-FH-460-Multilift-Lift-Lenkachse/export#page=3).


## Återställning 2026-12-11

Den publicerade modellens funktioner försvann vid sammanfogning med den nyare GLB-lastbilen. Den äldre krokväxlaren är nu åter valbar som **Volva Flakväx 6×2**. Dess egna hytt- och hjulfunktioner ligger i `environment/container_truck_model.gd` så att andra arbetsfordons nyare former bevaras. GLB-lastbilen **Volva Flakväx 460** finns kvar med sina ursprungliga uppdrag och har flyttats 85 m västerut till en separat gård. Gårdsinfarter skär nu ut alla berörda öppningar i trottoaren, även när flera infarter ligger på samma gatusegment.

Godot 4.8 RC 2 verifierade sex hjulupphängningar med tio däck, två styrda hjul, fram- och baklampor, instrument, krokens kontakt med bygeln, hydraulikens fästen och rullarnas kontakt med underskenorna. Båda förarna sitter på dynan och når ratten; huvudfrigången mättes till 108 mm för Axel och 147 mm för Alma. Hela rutten från parkering till hämtning och lämning passerade utan att provet flyttade bilen till målet. Avbruten lastning, avbruten lossning och färdig leverans återupptas utan dubbel belöning. Äldre publicerade sparningar väljer rätt kranbil, akutläkarbil och containerlastbil och bevarar fordonsuppdragens steg.

Den visuella granskningen gjordes i det körande spelet med Compatibility-renderaren. Den lokala virtuella skärmen använde llvmpipe; detta är en bildkontroll, inte en FPS-mätning eller Windows/RTX-verifiering. Front, bakdel, kupé och ett lastningsläge granskades. Preliminärt betyg är 60/100 enligt de fem delarna i modellistan. Tidigare 100/100 återtas för denna version. Grova rutstolpar, generisk hytt, förenklad kupé och mekanikens detaljer återstår att förbättra mot referenserna.

Den återställda koden ändrar inte den publicerade krokväxlarens mått. [Hiabs Ultima 21S](https://www.hiab.com/en-gb/product-finder/hooklifts--skiploaders/multilift/multilift-ultima-21s) och [tekniska ritningar](https://cms.hiab.com/globalassets/documents/local/united-states/ultima-21-26-_-30---hooklift-tech-data.pdf) används som oberoende mekaniska referenser, inte som belägg för en exakt kopia av ett visst chassi. [Hyvas bruksanvisning](https://www.truck-components.se/uploads/files/2199/Hyva_Lift_User_Manual_for_Hookloaders.pdf) beskriver kontakt med bakrullar och separat containerlåsning.

![Återställd front](../verification/container-restored-front-20261211.png)
![Återställt chassi och bakdel](../verification/container-restored-rear-20261211.png)
![Förarvy](../verification/container-restored-cockpit-20261211.png)
![Lastning i spelet](../verification/container-restored-loading-20261211.png)
