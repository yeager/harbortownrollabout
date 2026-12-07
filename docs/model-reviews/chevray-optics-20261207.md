# Chevray: transparent lampglas och reflektordjup

Granskad 2026-12-07. **91/100**, från 90: form 24 + konstruktion 23 + material 18 + detaljer 17 + spelanpassning 9. Konstruktion höjs ett steg för separat genomskinligt glas, sluten reflektorskål med infästning samt en separat stödd ljuskälla. Övriga delbetyg kvarstår.

## Referenser

- [CEC H6054, glasmått och dubbla C-6-glödtrådar](https://www.cecindustries.com/products/sealedBeams/sbdetails.php?SentPartNum=H6054).
- [CEC:s ritning över H6054](https://www.cecindustries.com/attachments/sealedBeams/H6054.pdf).
- [Tekniskt utbildningsunderlag: sealed-beam med lins, reflektor och glödtråd](https://media.defense.gov/2014/Jun/20/2002655917/-1/-1/1/140620-N-ZZ182-6558.pdf), belysningskapitlet.

## Ändring

Det tidigare ogenomskinliga lampglaset blir en separat transparent yta med räfflor. Bakom glaset byggs en sluten, tunn reflektorskål med en liten ljuskälla på ett stöd. Spelet använder fortfarande glasets mittpunkt för strålkastarljusets placering, men dag-/nattmaterialet tilldelas glödtrådsdelen i stället för glaset. Den mörka monteringsfickan får ett verkligt urtag för skålen.

Alphablandning, reflektorns form och glödtrådsrepresentationen är visuella förenklingar. Ingen spektral brytning, ljusspårning genom prismorna eller originalets exakta reflektorkurva simuleras. Glasets tjocklek, skålens djup och mekaniska detaljer är modellval.

## Verifiering

- Källmodell: 0 fel och 50 accepterade varningar. 46 rapporter gäller plana n-gonändytor på fasta delar, inklusive de två nya cylindriska stödens plana ändar; fyra gäller dolda kontaktytor.
- Återimporterad GLB: 0 fel och 142 accepterade varningar (138 rapporter om exportdelade UV-/normalhörn och fyra dolda kontaktytor). Nästan sammanfallande ytor mellan ficka och låsring rättades genom större frigång i fickans urtag; inga sådana fel återstår.
- Export: 137 meshresurser i 140 instanser, 80 434 trianglar, 15 material och 2 314 048 byte. Ökning från 78 090 trianglar är 2 344. Båda lampglasen delar samma material, med exporterad alfa 0,24; materialantalet är oförändrat när en gemensam glasfinish och reflektormaterial ersätter de tidigare två separata glasmaterialen.
- Material-, slumpfärgs- och tunntrådsbilder från fyra håll granskade. Godot 4.8 RC 2 visar reflektorn genom glaset i dagsljus och bevarade räfflor runt den lilla ljuskällan på natten. Jämförelsebilderna använder samma kamerauppställning som föregående revision.
- `tests/vehicle_gallery_drive.gd -- --vehicle=Chevray G-20 Midnight Canyon` passerade med egen sparprofil. Nya kontroller kräver två transparenta, icke-emitterande glas och två separata glödtrådsdelar som använder spelets dag-/nattmaterial. Befintliga kontroller för körning, styrning, broms, backning, strålplacering och blinkers passerade också.

## Kvarvarande brister

Reflektorns tvärsnitt är fortfarande förenklade, reflexerna bildar stora fält och glödtråden återges som en liten ljusstav. Nattljuset ger ännu inte en naturtrogen, upplyst reflektor. Glaset använder vanlig alphablandning, inte fysisk brytning genom prismor. Låsringen saknar små justerskruvar och fler kupé-/karossdetaljer återstår. Målet 99/100 är inte uppnått.

## Bilder

![before-day.png](../screenshots/model-survey/chevray-optics-before-day.png)

![before-night.png](../screenshots/model-survey/chevray-optics-before-night.png)

![lamp-day.png](../screenshots/model-survey/chevray-optics-lamp-day.png)

![lamp-night.png](../screenshots/model-survey/chevray-optics-lamp-night.png)

![material_three_quarter.png](../screenshots/model-survey/chevray-optics-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/chevray-optics-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/chevray-optics-wire_three_quarter.png)
