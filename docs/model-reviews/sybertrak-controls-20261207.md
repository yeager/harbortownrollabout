# Teslo Sybertrak – förarplats 7 december 2026

Betygslistan visade Sybertrak som lägst granskade modell på **87/100**, under Volva HT-9:s 88. Därför prioriterades den i denna granskning.

Den runda, fasetterade rattringen och enkla tvärslån har ersatts av en sluten, rundat rektangulär ratt med mjukt grepp, vadderat signalhornsnav, två kontrollvingar, två rullreglage, fyra små knappar och en nedre eker. Kolumnens fasta kåpa ansluter till instrumentbrädan; rattens övriga delar följer spelets befintliga rattvridning. Knappar och rullreglage har ingen egen interaktiv funktion.

Ratt, pedaler, förare och kupékamera har flyttats från den spegelvända högra förarplatsen till vänster sida. Kameran riktas något mot mittskärmen. Körprovet kontrollerar nu uttryckligen vänsterplacering för ratt och kamera, utöver förarens position bakom ratten.

Fotutrymmet har en upphängd bromspedal och en golvmonterad gaspedal med sockel, nedre gångjärn och två fästen. Båda har separata greppremsor. Pedalerna är statiska modeller; spelets befintliga gas och broms styr fortfarande körningen. Pedalerna passades om efter närbilder så att de sitter bakom frontblocket, i det fria utrymmet framför sätet.

## Bedömning

Betyget höjs till **88/100**: **23 + 23 + 17 + 17 + 8**. Detaljer får ett poäng för den mer kompletta, referensbaserade förarplatsen. Form, konstruktion, material och spelvy behåller sina tidigare delbetyg. Rattens reglage saknar ännu symboler och finare ytstruktur. Instrumentpanelen är fortfarande en förenklad hylla; fotutrymmet saknar färdiga hjulhusbeklädnader och däck syns från den låga närbilden. Stålkarossens finish, övriga kupédetaljer och flera anslutningar behöver fortsatt granskning. Förbättringen innebär inte att helheten når 99.

## Geometri och kontroll

Blender-källan har **214 nätdelar**. GLB-filen har **211 delade meshresurser i 214 meshinstanser, 14 material och 2 451 580 byte**. En komplett instans av fordonet omfattar **86 012 trianglar**; de unika meshresurserna omfattar 49 292. Skillnaden kommer från däckgeometri som delas mellan fyra hjul. Före ändringen hade exporten 191 meshinstanser, 80 952 trianglar per komplett fordon och 2 270 208 byte. Ingen förbättring av FPS påstås.

[Källkontrollen](sybertrak-controls-source-qa.json) och [GLB-återimporten](sybertrak-controls-glb-qa.json) passerade i Blender 5.3 utan fel. Källans 70 varningar gäller 50 meddelanden om plana n-gonändytor på fasta hårda delar och 20 om dolda kontaktytor. N-gonerna accepteras i den redigerbara källan eftersom de är plana och delarna inte deformeras; exporten triangulerar dem. Exportens 234 varningar gäller 214 meddelanden om delade UV-/normalhörn och 20 om dolda kontaktytor. Dessa accepteras för modellen med otexturerade färgmaterial; dolda ytor är fortfarande en optimeringsmöjlighet.

[Materialvy](../screenshots/model-survey/sybertrak-controls-material-20261207.png), [delindelning](../screenshots/model-survey/sybertrak-controls-random-20261207.png) och [trådvy](../screenshots/model-survey/sybertrak-controls-wire-20261207.png) granskades från fyra håll. Jämförelsebilder visar ratten [före](../screenshots/model-survey/sybertrak-controls-wheel-before-20261207.png) och [efter](../screenshots/model-survey/sybertrak-controls-wheel-after-20261207.png), vardera från motsvarande förarplats; kameran flyttades med förarplatsen vid sidbytet. [Pedaler i fristående Godot-vy](../screenshots/model-survey/sybertrak-controls-pedals-after-20261207.png).

Slutexporten importerades och granskades i Godot 4.8 RC 2/Compatibility: [normal förarvy](../screenshots/model-survey/sybertrak-controls-cockpit-city-20261207.png), [föraren bakom ratten](../screenshots/model-survey/sybertrak-controls-driver-city-20261207.png) och [fotutrymme](../screenshots/model-survey/sybertrak-controls-pedals-city-20261207.png).

Med separata sparprofiler passerade `tests/vehicle_gallery_drive.gd -- --vehicle=Teslo Sybertrak`: fordonet valdes via bildmenyn, startade, körde, styrde, bromsade och backade. Förarplacering, vänster kupékamera och växlingen mellan hastighetsvisning och backkamera kontrollerades. `tests/steering_rake.gd` passerade för båda väginstanserna av 32 fordon, nio importerade modeller samt arbetsfordon och båtarnas styrplatser. Detta är inte ett nytt körprov av samtliga uppdrag.

## Referenser

- [Tillverkarens rattillustrationer och reglage](https://www.tesla.com/ownersmanual/cybertruck/en_pr/GUID-46420EE2-F6B0-4E95-88D5-E50CB3061101.html).
- [Tillverkarens översikt av kupé, pedaler och mittkonsol](https://www.tesla.com/ownersmanual/cybertruck/en_us/GUID-202270FA-CE78-403F-A989-858D3F0D0320.html).
- [Gaspedalens montering och två fästen](https://service.tesla.com/docs/Cybertruck/ServiceManual/en-us/GUID-18A00B65-4539-4123-BAAD-663990B8B98E.html).
- [2024 års bulletin som identifierar den golvmonterade pedaltypen](https://static.nhtsa.gov/odi/rcl/2024/RCRIT-24V276-0775.pdf).

Referenserna vägleder form och komponentindelning. Mått, färgfinish och förenklingar är modellval. Inga tillverkarlogotyper eller kopierade referensbilder har lagts i spelet.
