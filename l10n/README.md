# Språk i spelet

Spelet följer systemspråket vid första start. Om språket saknar stöd används engelska. Öppna **Inställningar**, välj fliken med jordgloben och tryck på språkets namn. Du kan välja Deutsch, English, Español, Français, Norsk bokmål, Suomi eller Svenska. Valet gäller direkt och sparas till nästa gång du spelar. Välj **Systemspråk** för att följa enhetens språk igen.

## Lägg till ett språk

Skapa en ny översättningsfil från projektroten med GNU gettext. Följande exempel lägger till polska. Byt ut `pl` mot språkkoden för det nya språket.

```sh
msginit --no-translator --locale=pl --input=l10n/messages.pot --output-file=l10n/pl.po
```

`msginit` väljer språkets pluralregel och skapar ett översättningsfält för varje form. Fyll i varje `msgstr`, även de numrerade fälten för exempelvis mynt och poäng. Behåll platshållare som `%s` och `%d`. Under `LANGUAGE_SELF_NAME` skriver du språkets namn på det egna språket. Det namnet visas på språkknappen.

Lägg också till spelets översatta titel som `GenericName[pl]` och en kort beskrivning som `Comment[pl]` i `packaging/linux/harbortown.desktop`. Språkkontrollen jämför programmenyns titel med spelets och kontrollerar att beskrivningen finns.

Godot läser katalogerna vid spelstart. Engelska är källspråket. Lägg nya speltexter i katalogerna och mallen med samma engelska nyckel.

## Text på fordon

Lägg fordonsmärkningar och beskrivande texter i samma kataloger som övrig speltext. [Localized vehicle markings](../vehicles/localized_markings.gd) byter de separata bokstavsmesharna vid språkbyte och anpassar ersättningstexten till dekalens bredd och höjd. Exportera därför nya texter som egna objekt. Preserve registration numbers, unit numbers and country codes; public vehicle descriptions and badges must use generic names.

Tungbärgarens märkning använder nyckeln `Heavy recovery truck`. Översätt fordonstypen, exempelvis svenska ”Tungbärgare”, på en rad. Märkningen uppdateras vid språkbyte på både det körda fordonet och parkerade exemplar och anpassas till luckornas ytor.

## Bilder och ljud

- En språkknapp kan få en bild i `branding/language-pl.svg`. Översätt speltiteln under `Harbor Town Rollabout` och lägg logotypen med samma titel i `branding/rollabout-pl.png`. Startskärmen och huvudmenyn använder samma bild. För en regional variant försöker spelet först läsa variantens logotyp, sedan grundspråkets och sist den engelska.
- Repliker använder `audio/voices/pl_<replik>.wav` med samma filnamn efter språkprefixet som de engelska rösterna. Pratbubblan fungerar även utan inspelning.
- Radiolåtar använder `audio/radio/Låtnamn (PL).mp3`. Engelska låtar kan även ha filnamn utan språkkod. Regionala språk som `sv_FI` kan använda egna resurser och därefter grundspråkets.
- Exportera med alla projektresurser så att även dynamiskt upptäckta kataloger och media följer med.

Kör `tools/check_localizations.sh` från projektroten för att kontrollera alla språk. Kontrollen hittar saknade översättningar i förhållande till mallen, fel i markerade formatsträngar och saknade spellogotyper.

### Ljud som ingår i spelet

| Språk | Inspelade repliker per språk | Fullängdslåtar per språk | Stationsrop med musik per språk |
| --- | ---: | ---: | ---: |
| Svenska | 18 | 20 | 0 |
| Engelska | 18 | 20 | 0 |
| Spanska, tyska, franska, norskt bokmål och finska | 18 | 4 | 1 |

De 18 replikerna omfattar hälsningar, småprat och uppdragen med den borttappade skon, katten, månkaninen och cykelbudets paket. Tomtens ”Ho ho ho” är en gemensam inspelning utöver de språkvisa replikerna.

Om både den regionala och grundspråkets låtlista saknas spelar radion engelska låtar. Vid språkbyte med radion på hörs ett kort stationsrop för de fem språk som har en sådan inspelning.

De syntetiserade rösterna använder Piper-modellerna Thorsten (tyska), DaveFX (spanska), Harri (finska), Talesyntese (norska) och SIWIS (franska), alla i medium-version. Den franska rösten bygger på SIWIS French Speech Synthesis Database med licensen [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). [SIWIS-dataset](https://datashare.is.ed.ac.uk/handle/10283/2353) · [Pipers röstmodeller](https://huggingface.co/rhasspy/piper-voices)

## Inställningar

Lägg fliktitlar, reglageetiketter, val, hjälptexter och tillgänglighetsnamn i katalogerna. För kontroller som behöver uppdateras uttryckligen vid språkbyte använder inställningsdialogen `_refresh_settings_language()`. Provet `tests/settings_localization.gd` byter språk i samma spelinstans och kontrollerar att grafikvalet behålls.

## Generic vehicle descriptions

Player-facing vehicle names use generic type descriptions in every language. Manufacturer and model names belong only to internal compatibility aliases and documented source references. Preserve registration/unit numbers and service markings such as Police, Ambulance and Fire and rescue. Display-name changes must preserve saved vehicle IDs, favourites and mission receipts. Visible manufacturer wordmarks require a separate asset review; do not hide an entire body mesh to remove a badge.
