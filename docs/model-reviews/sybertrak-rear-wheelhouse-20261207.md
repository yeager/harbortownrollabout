# Sybertrak: bakre hjulhus

Slutgranskad i Godot och Blender. Betyget höjs till **89/100**: **23 + 24 + 17 + 17 + 8**. Konstruktion får ett poäng för slutna hjulhus, urtag med verifierad frigång och hjulens anslutningar fram och bak. Form, detaljer, material och spelvy behåller tidigare delbetyg. Materialstruktur, kupétrim, bromsar och komplett fjädring återstår.

Bakdäcken kunde skära in i flakgolvet. Två slutna innerskärmar och urtag i flakgolvet skiljer nu däckutrymmet från lastytan. De yttersta flakribborna slutar före hjulhusen. En förenklad bakre drivenhet med axlar, yttre knutar, tvärbalk och två infästningstorn binder hjulen till bilen. Komplett fjädring och bromsdetaljer återstår.

## Referenser

- [Bakre innerskärm, tillverkarens reparationsmanual](https://service.tesla.com/docs/Cybertruck/BodyRepair/BodyRepairProcedures/en-us/GUID-0FC287D1-FFCB-4AEB-ABE2-265118E40AE3.html)
- [Bakre hjulhusets struktur](https://service.tesla.com/docs/Cybertruck/BodyRepair/BodyRepairProcedures/en-us/GUID-C987B794-5A9C-46BD-9C4F-69C56586E44B.html)

Former och infästningsprinciper används som inspiration; ingen uppmätt kopia av tillverkarens konstruktion hävdas.

## Kontroller

Godot-provet omfattar nu alla fyra hjulen: framhjulen styrs mellan −33 och +33 grader i steg om 3 grader, bakhjulen står rakt som i spelets körning. Åtta rullningsvinklar per styrläge ger totalt 384 provlägen och 4 224 konvexa kollisionsfrågor mot innerskärmar, flak, ribbor och utvalda omgivande karossdelar. Båda pedalernas frigång och torkarens sida kontrolleras också. Diskreta provlägen bevisar inte kontinuerlig frigång i alla tänkbara lägen.

Den första versionens geometrikontroll hittade restytor vid flakribbor och överlappande ytor vid infästningstornen. De är rättade. Den slutliga Blender-källan och återimporterad GLB passerade utan fel. 81 källvarningar gäller 61 rapporter om plana månghörningar och 20 om dolda kontaktytor. Exportens 262 varningar gäller 242 delade UV-/normalhörn och 20 rapporter om dolda kontaktytor. Samtliga accepteras för fasta, otexturerade delar: 221 månghörningar har mätts, med största avvikelse från respektive face-plan på 0,000000324 m. Dolda kontaktytor återstår som optimeringsmöjlighet.

Export: 242 meshinstanser, 239 meshresurser, 106 728 trianglar per komplett bil (70 008 i unika resurser), 17 material, 3 178 988 byte GLB. Ordinarie körprov passerade start, framåtkörning, styrning, bromsning och backning.

![bed-city](../screenshots/model-survey/sybertrak-rear-wheelhouse-bed-city.png)

![rear-wheel-city](../screenshots/model-survey/sybertrak-rear-wheelhouse-rear-wheel-city.png)

![material_three_quarter](../screenshots/model-survey/sybertrak-rear-wheelhouse-material_three_quarter.png)

![random_three_quarter](../screenshots/model-survey/sybertrak-rear-wheelhouse-random_three_quarter.png)

![wire_three_quarter](../screenshots/model-survey/sybertrak-rear-wheelhouse-wire_three_quarter.png)
