# Sybertrak: mugghållare och armstöd

Granskad 2026-12-07. **90/100**, från 89: form 23 + konstruktion 24 + material 17 + detaljer 18 + spelanpassning 8. Detaljer höjs ett steg för två modellerade fördjupningar med gripstöd och separat armstöd; övriga delbetyg kvarstår.

## Referenser

- [Tillverkarens demonteringsbilder för mugghållaren](https://service.tesla.com/docs/Cybertruck/ServiceManual/en-us/GUID-C0E957A5-1FF1-4056-974B-15E8452EBADC.html). Bilden med konsolens undersida och skruvfästen granskades visuellt i webbläsaren. De två fördjupningarna ligger efter varandra.
- [Tillverkarens övre konsoldekor](https://service.tesla.com/docs/Cybertruck/ServiceManual/en-us/GUID-00FA7E63-3DFC-4008-B220-87C4CA60F463.html).
- [Ägarhandboken: mittkonsolens mugghållare, förvaring och laddning](https://www.tesla.com/ownersmanual/cybertruck/en_us/Owners_Manual.pdf).

## Ändring

Den tidigare konsolklossen får två blinda, 94 mm breda och cirka 96 mm djupa urtag. Varje urtag har tre separata gripstöd. Ett separat vadderat armstöd med mörk nedre skarv monteras ovanpå konsolens bakre del. Basen och armstödet får skilda matta dielektriska material i stället för flakets metalliska material.

Mått, runda urtag och tre gripstöd är förenklingar för modellen, inte uppmätta originaldetaljer. Armstödet är stängt och statiskt. Telefonladdare, förvaringslucka och bakre skärm återstår.

## Verifiering

- Källmodell: 0 fel och 81 accepterade varningar. 61 gäller plana n-gonändytor på äldre fasta delar, 20 gäller dolda kontaktytor. Den ändrade konsolens n-goner triangulerades och dess UV lades om; dess oanvända materialplats togs bort.
- GLB: 0 fel och 284 accepterade varningar: 264 exportdelningar vid normaler/UV samt 20 dolda kontaktytor. Inga nya UV-överlappsvarningar återstår.
- Export: 261 meshresurser i 264 meshinstanser, 113 272 trianglar per komplett fordon, 22 material, 3 691 552 byte. Före ändringen: 253 resurser, 256 instanser, 110 996 trianglar och 20 material.
- Material-, slumpfärgs- och tunntrådsbilder från fyra håll granskade. Slutexporten importerades i Godot 4.8 RC 2 och granskades i konsolnärbild, normal kupékamera och med föraren bakom ratten.
- `tests/vehicle_gallery_drive.gd -- --vehicle=Teslo Sybertrak` passerade med egen sparprofil: val i bildmenyn, start, framåtkörning, styrning, bromsning och backning. Den efterföljande UV-/materialstädningen ändrade inte placeringar eller reglagefunktioner.
- Kvar: stålfinish, säten och dörrpaneler, fler konsoldetaljer, sömmar och ytstruktur. Armstödets nedre mörka ram är fortfarande kantigare än kudden. Ingen ny öppningsanimation eller förvaringsfunktion ingår. Målet 99/100 är inte uppnått.

## Bilder

![console-city.png](../screenshots/model-survey/sybertrak-console-console-city.png)

![cockpit-city.png](../screenshots/model-survey/sybertrak-console-cockpit-city.png)

![driver-city.png](../screenshots/model-survey/sybertrak-console-driver-city.png)

![material_three_quarter.png](../screenshots/model-survey/sybertrak-console-material_three_quarter.png)

![random_three_quarter.png](../screenshots/model-survey/sybertrak-console-random_three_quarter.png)

![wire_three_quarter.png](../screenshots/model-survey/sybertrak-console-wire_three_quarter.png)
