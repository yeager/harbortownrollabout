# Västra fordonsparkeringen, 2026-12-07

Sprinteran och de andra fordonen stod i små, delvis överlappande uppställningar. Den nya gemensamma parkeringen har två rader med fyra numrerade platser, med nosarna mot en fri mittgång. De mindre fordonen står närmast infarten och de större längre bak.

## Utförande

- Asfaltsyta 35 × 44 meter; åtta markerade platser om 10 × 6 meter och 2,5 meter mellan radernas sidolinjer.
- Mittgång 11 meter bred, bakre vändyta, gångbanor vid ytterkanterna, P-skylt och fyra befintliga typer av gatlyktor.
- Plan infart mot Stationsallén. Den tidigare obrutna trottoaren är delad vid infarten.
- Glassbil, moped, shoppingtrike, matbil, tippbil och sopbil har roterade hemplatser. Den stationära matkiosken och Sprinteran har egna rutor. Hjullastaren står kvar inne på arbetsområdet.
- Navigeringen väljer mittgången även från rutorna närmast gatan. Glasslådornas placering följer bilens nya riktning.
- Provkörningen upptäckte automatiskt skapade gatunamnsskyltar inne i första rutan. En privat parkeringsinfart skapar nu inga sådana hörnstolpar.

Måtten är avsiktligt generösa spelmått för barnvänlig manövrering, inte ett påstående om en normgodkänd trafikprojektering.

## Bildreferenser

Sökning och granskning av parkeringsdiagram användes som inspiration för separata rutor, mittgång och körvägar:

- [ACT, parkeringsdiagram](https://www.cmtedd.act.gov.au/__data/assets/pdf_file/0016/2163040/2022-337.pdf#page=109).
- [PennDOT, typiska parkeringsupplägg](https://www.pa.gov/content/dam/copapwp-pagov/en/penndot/documents/public/pubsforms/publications/pub-13/september%202023%20change%20no.%204.pdf#page=457).
- [B&NES, parkering med mittgång](https://www.bathnes.gov.uk/sites/default/files/2023-05/BNES%20Transport%20and%20Development%20SPD%202023.pdf#page=94).

## Visuell bedömning

Parkeringen bedöms till **90/100**: form 23/25, konstruktion 23/25, material 17/20, detaljer 17/20, funktion 10/10. Fordonens egna modellbetyg ändras inte av flytten. För 99 återstår bland annat mer naturlig anslutning till grönområdet, dräneringsdetaljer, varierad beläggning och mer genomarbetad gångmiljö. Betyget gäller denna parkeringsyta, inte stadens samtliga parkeringar.

## Bilder i Godot 4.8 RC 2

Samma översiktskamera före och efter. Slutvyerna granskas även vid infarten och på natten.

![Före](fleet-parking-20261207/before.png)

![Efter](fleet-parking-20261207/after.png)

![Infart](fleet-parking-20261207/entrance.png)

![Natt](fleet-parking-20261207/night.png)

## Verifiering

Alla scenarioprov kördes med separata nya XDG_DATA_HOME under projektets lokala cache.

- `tests/fleet_parking.gd`: samtliga åtta modellers fulla gränslådor inom ytan, minst en halv meters frigång mellan modeller, fri förardörr och rätt fordonsval för alla sex körbara fordon, navigering genom mittgången, plan infart, glasslådor utanför bilen och åtta meters motoriserad utfart ur varje körbar ruta.
- `tests/street_parking.gd`: taxin parkerar i alla sju gatuplatser på torr asfalt och i kraftig snö.
- `tests/ice_cream_route.gd -- --continuous`: tre kunder, tre utbetalningar och glassbilens melodi.
- `tests/tipper_delivery.gd`: lastning, återöppning med last, tippning och betalning.
- `tests/weather_transition.gd`: årstidsövergångar, ljus och snörensning.

Loggar finns i bildmappen. Utfartsprovet kontrollerar själva rutornas frigång; det är inte ett fullständigt test av alla möjliga manuella svängar eller trafiklägen.

## Uppföljning: dagvattenbrunnar

Fyra kantnära brunnar återanvänder arbetsområdets befintliga detaljerade modell: gjuten ram, åtta separata gallerribbor, greppklackar, gångjärn, lyftöglor, asfaltlagning och nedsänkt brunnshals. Asfaltens synliga nät har fyra genomgående öppningar på 578 × 408 mm; körhöjden är sammanhängande över gallren. Ingen ny uppdragsvattenpöl eller vattenfysik har lagts till.

[ACO:s bild av Combipoint vid asfaltkant](https://www.aco.hr/proizvodi/cestovni-i-mosni-slivnici/combipoint) och [ACO:s parkeringsbrunnar](https://www.aco.co.uk/carpark-gullies) användes som nya placerings- och materialreferenser. Modellen är en återanvänd spelmodell, inte en måttriktig kopia av dessa produkter. Två andra ACO-sidor kunde inte öppnas i webbverktyget och användes inte som visuellt granskningsunderlag.

![Närbild av gallret](fleet-parking-drains-20261207/close.png)

![Parkeringen med fyra brunnar](fleet-parking-drains-20261207/overview.png)

Betyg **91/100** (23 + 23 + 17 + 18 + 10): detaljnivån höjs ett steg. Gångmiljö, grön anslutning och mer varierad beläggning återstår till 99. Detta ändrar inte övriga objekts betyg.

Det utökade parkeringsprovet kontrollerar att alla fyra brunnar finns, att nedåtriktade strålar genom öppningarna inte träffar asfalt och att ytan fortfarande är körbar i rätt höjd. Alla sex motoriserade utfarter och tidigare dörr-/frigångsprov passerade. Nya när- och översiktsbilder granskades i Godot. Även väder-/årstidsprovet passerade efter ändringen. [Parkeringslogg](fleet-parking-drains-20261207/fleet.log).

## Uppföljning: fogad kantsten

De två 44 meter långa synliga kantblocken har ersatts med 88 separata enmetersmoduler: 992 mm sten och 8 mm fog, med 20 mm fas på båda överkanterna. Samtliga stenar delar ett slutet nät med 20 trianglar och ett material via en MultiMesh. De tidigare enkla kollisionsblocken finns kvar på samma plats och är dolda. Körutrymmet ändras inte.

[Benders produktbilder av betongkantsten](https://www.benders.se/sortiment/mark/kant-block-plint/) och [slät kantsten hos Allt i Mark](https://www.alltimark.se/produkter/kantsten-betong/kantsten-betong/) användes för inspiration till separata moduler, grå betong och fasade kanter. Spelmodulernas mått är egna och kopierar inte en viss produkt.

![Före](fleet-parking-kerbs-20261207/before.png)

![Efter med fogar och fasningar](fleet-parking-kerbs-20261207/after.png)

Nätkontrollen verifierade 20 icke-degenererade trianglar, 30 unika kanter med exakt två angränsande trianglar och korrekt orientering mot normalerna. Ordinarie parkeringsprov med sex motoriserade utfarter passerade. Bilden granskades i Godot 4.8 RC 2 från samma kamera som före. [Geometriloggen](fleet-parking-kerbs-20261207/mesh.log) · [Parkeringsprovet](fleet-parking-kerbs-20261207/fleet.log).

Betyget kvarstår på **91/100** (23 + 23 + 17 + 18 + 10). Kantstenen är tydligare konstruerad i närbild, men ändringen räcker inte för ett högre helhetsbetyg. Gångbanornas stora obrutna ytor och grönområdets anslutning återstår.

## Uppföljning: bakre gångväg och planteringar

En 38 × 1,5 meter gångväg ansluter nu båda sidogångarna bakom den befintliga vändytan. Höjden är samma som sidogångarnas, y=0,065 meter. Tre planteringsbäddar på 8 × 3 meter med låga betongkanter och separat jordyta står bakom gångvägen. Varje bädd har ett litet träd som återanvänder stadens befintliga lindmodell, material, årstidsfärger, avståndsmodell och stamkollision. Träden läggs till efter den befintliga planteringen så att dess artordning inte ändras.

Planteringarna slutar vid z=88,6; körskoleområdet börjar vid z=89. De tar inte utrymme från rutorna, mittgången eller den bakre vändytan. En befintlig körskolelampa står i mittbäddens bakre del.

### Nya bildreferenser

- [Mountford Park, gångväg och planterad kant vid parkering](https://www.clcgroup.co.nz/mountford-park-manurewa/).
- [Seikohen, träd och planteringar vid gångväg och parkering](https://www.seikohen.com/works/2016/07/90204/).

Bilderna användes som inspiration till en tydlig gångväg med grön avgränsning. Inga referensbilder har kopierats till spelet.

![Före](fleet-parking-gardens-20261207/before.png)

![Efter](fleet-parking-gardens-20261207/after.png)

![Gångväg och planteringsbäddar](fleet-parking-gardens-20261207/close.png)

Parkeringsprovet kontrollerar nu även fem gångpunkter längs den nya tvärgången, inklusive båda anslutningarna, deras höjd och frånvaro av gånghinder. Samtliga sex motoriserade utfarter och tidigare fordons-/brunnskontroller passerade. Väderprovet kontrollerade snö på alla registrerade markmaterial, inklusive den nya jorden, och rensning efter vinter. [Parkeringsprov](fleet-parking-gardens-20261207/fleet.log) · [Väderprov](fleet-parking-gardens-20261207/weather.log).

Betyget höjs till **92/100** (23 + 24 + 17 + 18 + 10): konstruktionen får ett steg för den sammanhängande gånganslutningen och planterade avslutningen. Stora obrutna gångytor, enkla raka planteringskanter, få växtsorter och avsaknad av sittplatser återstår till 99. Bedömningen gäller parkeringens helhet, inte en ny bedömning av lindmodellen.

Det angränsande körskoleprovet passerade acceleration, bromsning, backning, återställning och i-/urstigning. Dess omedelbara testavslut rapporterade två ObjectDB-instanser och en resurs kvar vid stängning; detta prov visar därför funktionell passage, inte felfri resursstädning. Parkerings- och väderproven avslutades utan dessa meddelanden. [Körskolelogg](fleet-parking-gardens-20261207/practice.log).

Uppföljning av körskoleprovets avslut: tidigare ObjectDB-/resursmeddelanden reproducerades inte i två nya baslinjekörningar. Provet använder nu spelets ordinarie avslut, verifierat i två ytterligare körningar. Grundorsaken är inte fastställd. [Jämförelse och begränsningar](../test-reviews/practice-exit-20261207.md).

## Uppföljning: gångbanornas plattmönster

De två sidogångarna och bakre tvärgången har nu ett eget delat beläggningsmaterial med 600 × 400 mm rektangulära plattor i halvförband. Materialet återanvänder stadens befintliga shader för fogar, variation mellan plattor och avståndsanpassning. Mönstret följer världskoordinaterna över de tre ytorna. Övriga trottoarers material ändras inte. Fogarna är en materialeffekt; inga separata plattnät, verkliga nedsänkningar eller nya kollisionskanter tillkommer.

[CS-BETON Formela IV](https://www.csbeton.cz/cs/csb-formela-iv) användes som bildreferens för rektangulära betongplattor i förband. [S:t Eriks parkeringsgång](https://steriks.se/produktsortiment/mark/plattor/premium-500x500x50-naturgra/) gav inspiration till beläggningens användning vid parkering; den produktens kvadratiska mått har inte kopierats.

![Före](fleet-parking-paving-20261207/before.png)

![Efter](fleet-parking-paving-20261207/after.png)

![Vinter, samma kamera](fleet-parking-paving-20261207/winter.png)

Dagsljus och snötäckt vinter granskades i Godot 4.8 RC 2. Den nya materialinstansen är registrerad i stadens vädersystem. Det ordinarie väderprovet passerade, inklusive snö på samtliga registrerade markmaterial och rensning vid återgång till andra årstider. [Väderlogg](fleet-parking-paving-20261207/weather.log). Framkomligheten påverkas inte av materialändringen; inga nya körprov kördes i detta steg.

Betyget kvarstår på **92/100** (23 + 24 + 17 + 18 + 10). Gångytorna är mer läsbara i närbild. Fogarna saknar fysisk relief och planteringar, sittmiljö och slitagespår behöver utvecklas innan helheten kan närma sig 99.
