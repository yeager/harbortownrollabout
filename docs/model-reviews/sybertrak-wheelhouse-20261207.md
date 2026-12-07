# Sybertrak: främre hjulhus och hjulinfästning

Bildgranskad i Godot och i Blender-vyer med material, slumpfärger och tunn trådmodell. Betyget ligger kvar på **88/100** (23 + 23 + 17 + 17 + 8); arbetet förbättrar främre hjulens konstruktion men räcker inte för ett högre helhetsbetyg.

## Ändringar

Två slutna främre innerskärmar, urtag i kupégolv och frontstruktur samt kortare batterihölje mellan axlarna. Hjulens fälgbanor och nav binder samman däck och hjulcentrum. Framdrivningens axlar, yttre knutar, drivenhet och tvärbalk ger hjulen en fysisk anslutning till bilen. Detta är inte en komplett hjulupphängning; bakre hjulhus återstår.

## Verifierat

- Blender-källa och återimporterad GLB passerade geometrikontrollen utan fel. 78 respektive 250 varningar återstår att redovisa efter bildgranskningen.
- `tests/sybertrak_wheelhouse.gd` passerade i Godot 4.8 RC 2 med separat sparprofil: två framhjul, 368 provade styr-/rullningslägen och 4 048 konvexa kollisionsfrågor mot innerskärmar och utvalda omgivande karossdelar. Båda pedalplattorna klarade frigångskontrollen. Diskreta provlägen bevisar inte kontinuerlig frigång i alla tänkbara lägen.
- Ordinarie galleri-/körprov passerade för Sybertrak: start, framåtkörning, styrning, bromsning och backning.
- Spelbilder med ordinarie förare, kupékamera och närbild av pedalerna granskade. Däcken sticker inte längre in i fotutrymmet. Innerskärmens stora, släta bula, den enkla instrumenthyllan och avsaknaden av finare materialstruktur drar ned intrycket. Källmodellens 179 månghörningar mättes mot respektive face-plan: största avvikelse 0,000000324 m, inga över 0,00001 m. De är accepterade på dessa plana, styva ytor.

## Referenser

Tillverkarens bilder används som formreferens, inte som uppmätta kopior:

- [Främre vänster innerskärm, servicemanual](https://service.tesla.com/docs/Cybertruck/ServiceManual/en-us/GUID-423EB6D6-17F0-4D29-ADE2-355DFDE99317.html)
- [Golvmatta och fotutrymme](https://digitalassets-shop.tesla.com/image/upload/v1701367489/content/dam/tesla/manuals/Cybertruck_AllWeather_Floor_Liner_Instructions.pdf)

## Export och granskningsbilder

230 meshinstanser, 227 delade meshresurser, 99 164 trianglar per komplett bil (62 444 i unika resurser), 16 material. GLB: 2 921 308 byte.

GLB-varningarna omfattar 230 delade UV-/normalsömmar och 20 parvisa rapporter om dolda kontaktytor. Källan har 58 rapporter om n-gons och 20 rapporter om dolda kontaktytor. De två oanvända materialplatserna från Boolean-operationerna har tagits bort. Exportens sömmar och dolda kontaktytor är accepterade för denna granskning; de plana månghörningarna accepteras efter [mätning](sybertrak-wheelhouse-20261207/ngon-planarity.json). Inga oanvända materialplatser återstår efter ombygget.

![Fotutrymme](../screenshots/model-survey/sybertrak-wheelhouse-pedals-city.png)
![Föraren](../screenshots/model-survey/sybertrak-wheelhouse-driver-city.png)
![Kupé](../screenshots/model-survey/sybertrak-wheelhouse-cockpit-city.png)
![Material](../screenshots/model-survey/sybertrak-wheelhouse-material_three_quarter.png)
![Delar](../screenshots/model-survey/sybertrak-wheelhouse-random_three_quarter.png)
![Trådmodell](../screenshots/model-survey/sybertrak-wheelhouse-wire_three_quarter.png)
