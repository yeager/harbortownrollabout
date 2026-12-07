# HT-9: mittkonsol med reglage och försänkt förvaring

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2. **93/100**, från 92: form 24 + konstruktion 24 + material 18 + detaljer 19 + spelanpassning 8. Konstruktion höjs ett steg för konsolens separata delar, öppna mugghållare med bottnar och tydligare anslutningar. Målet 99/100 är inte uppnått.

## Referenser

- [Formula Imports, interiörbilder av XC90 Momentum 2018](https://www.formulaimports.com/used-vehicle-2018-volvo-xc90-momentum-plus-package-convenience-b-and-w-sound-protection-pkg-c-3216/): närbilden av mittkonsolen granskades i webbläsaren. Den visar växelväljare och reglage på förarsidan, mugghållare bredvid och separat armstöd bakom.
- [Reservdelskatalog för XC90 2018, konsol](https://www.volvopartscounter.com/v-2018-volvo-xc90--t6-r-design--2-0l-l4-gas/body--console): konsolkropp, inlägg, förvaring och lock är separata komponenter.
- [Tillverkarbroschyr, modellår 2018](https://autocatalogarchive.com/wp-content/uploads/2019/07/Volvo-XC90-2018-UK.pdf#page=59): referenssökning för mörk kupé och metallinlägg i R-Design. Spelmodellen använder ett förenklat satinmetallinlägg; den återger inte träinlägget i Formula Imports-bilden.

Referensernas foton, märkesemblem och tillverkartexter kopieras inte till spelmaterialet. Måtten är visuella modellval för befintlig kupé, inte uppmätta reservdelsdata eller bevis för den avbildade akutläkarbilens exakta utrustningsnivå.

## Ändring

Den gamla kombinerade tunnel-/armstödsformen och helt metalliska växelväljaren ersätts av en sluten, profilerad konsolkropp. Ett metallinlägg och mörk reglagelist skiljer förvaring från reglage. En rektangulär ficka har golvmatta, två slutna mugghållarinsatser och ett modellerat lock till ett eluttag.

Växelväljaren har en egen sarg, profilerad läderdamask, vadderat grepp och satinmetallsidor. Bakom den sitter en startvredsliknande detalj, ett lägesreglage och två knappar med förenklad cirkulär märkning. Armstödet har separat hårt stöd, mörk lockskarv och vadderat lock.

Den första spelgranskningen fick mugghållarnas bottnar att se plana ut vid mynningen, trots korrekt geometri. Mörkare botteninlägg och plana normaler på botten och mynning gör nu djupet tydligare. Botteninläggets grundfärg är linjärt (0,003; 0,004; 0,005), ytjämnhet 0,92 och metallfaktor 0. Tre nya oanvända materialplatser från urtagen har rensats.

## Verifiering

- Källmodell: 0 fel och 24 accepterade varningar: fyra äldre oanvända materialplatser och 20 dolda monteringskontakter.
- Återimporterad GLB: 0 fel och 129 accepterade varningar: 70 normal-/UV-delningar, 39 staplade UV-rapporter på materialbatcher utan bildtexturer och 20 dolda monteringskontakter. Källans UV ska användas vid framtida unik texturbakning.
- Export: 70 meshresurser och instanser, 181 862 trianglar, 36 material och 13 261 040 byte. Före ändringen: 64 resurser, 176 278 trianglar, 31 material och 12 841 116 byte. Ökning: 5 584 trianglar och 419 924 byte.
- De nya konsoldelarna omfattar tillsammans 5 960 trianglar i källan. Individuella antal finns i källans QA-fil.
- Strålar från ovan genom båda mugghållarnas mitt träffar den invändiga bottnen vid cirka 0,942 m, inte ett lock i mynningen. Mynningen ligger vid cirka 1,014 m: djup 72,000 mm. Varje mörk botten består av 38 trianglar med plan normalskuggning. Vald invändig diameter vid mynningen är 82 mm.
- Bilens yttermått är oförändrade, cirka 5,0660 × 2,1456 × 1,8705 m. Backspeglarnas tidigare uppmätta 4 mm-försänkning är kvar.
- Material-, slumpfärgs- och tunntrådsvyer av både konsolen och helheten granskade. Godot-import och slutlig bildtagning passerade med exitkod 0 och färska profiler. Tre jämförbara kupévyer visar förvaring, reglage och armstöd.

HT-9 är parkerad i spelet. Bilderna visar en tom kupé; detta är ingen verifiering av körning, knappfunktioner eller en sittande förares frigång. Ingen spelkod eller översättning ändras i detta pass.

[QA, mått och exportstatistik](volva-ht9-tunnel-console-qa/) sparas med granskningen.

## Kvarvarande arbete

Växelväljare, vred, lock och knappar är statiska. Reglagens märkning är förenklad och saknar fullständiga piktogram och lägesindikering. Läderstruktur, sömmar, knurlning och förvaringens rullock återstår. Mugghållarna saknar referensens flexibla gripflikar. Exakta mått och metallinläggets yta behöver fortsatt jämförelse. Kupéns bakre säten och annan detaljering återstår; prestanda på målmaskiner är inte uppmätt.

## Bilder

![Konsol före och efter](volva-ht9-tunnel-console-qa/comparison-0.jpg)

![Reglage och mugghållare](volva-ht9-tunnel-console-qa/comparison-1.jpg)

![Armstöd bakifrån](volva-ht9-tunnel-console-qa/comparison-2.jpg)

![Konsolens material](volva-ht9-tunnel-console-qa/console-material_three_quarter.jpg)

![Konsolens delar](volva-ht9-tunnel-console-qa/console-random_three_quarter.jpg)

![Konsolens topologi](volva-ht9-tunnel-console-qa/console-wire_three_quarter.jpg)

![Hela modellen](volva-ht9-tunnel-console-qa/material_three_quarter.jpg)

![Hela modellens delar](volva-ht9-tunnel-console-qa/random_three_quarter.jpg)

![Hela modellens topologi](volva-ht9-tunnel-console-qa/wire_three_quarter.jpg)
