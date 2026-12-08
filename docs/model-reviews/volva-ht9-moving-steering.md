# Rörlig ratt i Volva HT-9

Rattkrans, ekrar, nav och knappar går runt samma infästningspunkt. Den övre delen lutar mot vindrutan och den nedre mot föraren. Godot använder samma styrutslag för rattens rörelse och förarens handplacering. Fordonsprovet mätte handflatornas grepp för Axel och Alma och kontrollerade att båda händerna stannar på sin sida av ratten. [Bildreferens för ratt och knappar](https://www.volvocars.com/en-sa/support/car/xc90/19w17/article/a80ed1278c1d576bc0a8cc72776008dd/6f7d1f50c7e5f530c0a81f6f17098b05/a2329ade8a13af39c0a801512335d1dc/).

Exporten har 78 nätdelar, 38 material och 183 062 trianglar. Av dessa hör 2 240 trianglar till den rörliga ratten. Hela bilen har samma triangelantal som före ändringen. Blender 5.3 rapporterade noll fel i källan och i den återimporterade GLB-filen. Källans 24 varningar gäller oanvända materialplatser och dolda kontaktytor. Exportens 140 varningar gäller delade hörn vid normal- och UV-sömmar, staplade UV-ytor på otexturerade material samt dolda kontaktytor. Varningarna accepteras för den här exporten efter granskning av material- och trådvyerna.

Förarvyn granskades med vänster och höger styrutslag i Godot 4.8 RC 2. Vid stora utslag kan en eker täcka delar av enheten km/h på instrumentdisplayen. Körprovet och sjukhusöverlämningen passerade.

### Hastighetsprojektion

Instrumentdisplayen behåller sin aktiva visning. En separat projektion i förarens siktfält visar samma uppmätta hastighet med lokaliserad enhet och döljs när spelaren växlar till utvändig kamera. Den är placerad ovanför ratten. Godot-provet kontrollerade 105 punkter över det tresiffriga värdet, inklusive enheten, vid 41 rattvinklar mellan fulla styrutslag. Ingen punkt skymdes av ratten. Båda ytterlägena granskades också i spelvyn. [Instruktionsbokens bild av projektion och instrumentpanel](https://ldgsvccassets.blob.core.windows.net/pdfs/19w46/XC90_TWINENGINE_OwnersManual_MY20_en-INT_TP30866/XC90_TWINENGINE_OwnersManual_MY20_en-INT_TP30866.pdf#page=37).

### Ytor i förarens närfält

Rattkransen har en grövre läderstruktur och navet en finare, mattare yta. Instrumentpanelen har tätare ytstruktur än stolarnas läderklädsel. Materialen använder spelets befintliga detaljkartor, projicerade i tre riktningar på den importerade modellen. Rattens material verifierades på både körbar och parkerad bil. Förarvyn och rattens närbild granskades i Godot. [Referens för svart läderratt och instrumentpanelens ytstruktur](https://personalizeyourvolvo.com/PDF_Brochures/2020%20Volvo%20XC90%20Quick%20Guide.pdf#page=10).

### Nedre instrumentpanel och fotutrymme

Sidornas formade paneler löper från ytterkanterna vid dörrarna till mittkonsolen och viker in mot fotutrymmet. Mörka fotutrymmesinsatser täcker den gula plåt som tidigare syntes under rattkransen. Godot-provet verifierade mer än 50 mm längsgående frigång mellan krans och panel vid provets styrutslag. Förarvyn och panelerna granskades från två vinklar. [Reservdelsritning för instrumentpanelen](https://www.volvopartscounter.com/v-2020-volvo-xc90--t8-momentum--2-0l-l4-electric-gas/body--dashboard?assembly=4).

Spelexporten har 82 nätdelar, 38 material och 184 774 trianglar. Panelerna har 668 trianglar vardera och fotutrymmesinsatserna 188 vardera. Blender 5.3 rapporterade noll fel i källan och den återimporterade GLB-filen. Källans 24 varningar gäller oanvända materialplatser och dolda kontaktytor. Exportens 144 varningar gäller delade hörn vid normal- och UV-sömmar, staplade UV-ytor på otexturerade material och dolda kontaktytor. De fyra nya varningarna gäller exportsömmarna på de nya delarna och accepteras efter granskning av exporten. Fordonsprovet och sjukhusöverlämningen passerade.

[Modellbetyg 100/100](../Modellbetyg.md#akutläkarbil-volva-ht-9).
