# Sybertrak: reflekterat stadsljus på natten

Granskning 2026-12-07 i Godot 4.8 RC 2, Compatibility på Radeon Renoir. **92/100**, från 91: form 24 + konstruktion 24 + material 18 + detaljer 18 + spelanpassning 8. Material höjs ett steg för förbättrad nattläsbarhet efter kontroll av dagsljus och natt. Målet 99/100 är inte uppnått.

## Referenser

- [Godots materialdokumentation](https://docs.godotengine.org/en/latest/tutorials/3d/standard_material_3d.html): metallens färg beror på reflekterat ljus. Ökad diffus omgivningsbelysning är inte samma sak som en ljusare reflektionsmiljö.
- [Godots Sky-resurs](https://docs.godotengine.org/en/latest/classes/class_sky.html): himmelsmaterialets reflektionskarta används vid olika ytjämnheter.
- [Autoevolutions nattbilder från Los Gatos](https://www.autoevolution.com/news/tesla-cybertruck-gets-its-first-ticket-police-likely-struggled-to-raise-the-gigawiper-224408.html): referenssökning för synliga stålpaneler och reflexer i gatumiljö. Fotona visar en prototyp, inte alla detaljer på den senare produktionsbilen. Inga referensfoton kopieras till spelet.
- Spelets befintliga Portland Landing Pad av Greg Zaal, Poly Haven, CC0, behålls. Ingen ny HDR-bild eller textur införs.

## Ändring och avgränsning

Nattens reflektionskarta var tidigare dagpanoramat multiplicerat med 0,07. I jämförelsebilden blev ett obelyst område mitt på Sybertraks dörr helt svart, trots att plasten runt det gick att urskilja.

`environment/daylight.gdshader` lägger nu till ett brett kallt ljus i reflektionskartan. Färgen interpoleras mellan befintlig natthorisont och nattzenit med roten ur den positiva höjdriktningen och multipliceras med 1,8. Detta är ett valt bildmässigt minimum för en upplyst spelstad, inte en uppmätt fysisk ljusnivå. Övergången följer nattparametern kontinuerligt. Dagpanorama, molnblandning, synlig himmel, direktljus och materialens metallfaktor är oförändrade.

Ändringen gäller världens reflektionsmiljö och påverkar därför även andra blanka ytor. Den lägger inte till lokal avbildning av varje gatlykta eller hus. Glaset får också ett starkare kallt himmelsbidrag.

## Verifiering

- Före/efter i samma scen och kamera: närbild och helhet på natten, dagsljus samt mulen natt. Fyrtio renderade bilder väntades efter varje shaderbyte. Kontroll av ShaderMaterial visade att panorama och nattparametrar behölls vid bytet.
- Dörrutsnittet x=300–500, y=350–450 i 1200 × 750-bilden gick från RGB (0; 0; 0) till medelvärdet (51,77; 73,28; 108,60). Det är bildvärden, inte ljusmätning.
- Dagsljusparets genomsnittliga absoluta skillnad är 0,00584 av 255 per RGB-kanal; cirka 0,045 procent av bildpunkterna skiljer sig. Scenens animationer är inte frysta. Himlens nattutsnitt x=1000–1150, y=20–100 är exakt oförändrat.
- `tests/weather_transition.gd` passerade med exitkod 0 och färsk profil: årstidsbyten, snö, moln, dagsljus och kopplade effekter.
- `tests/vehicle_gallery_drive.gd -- --vehicle=Teslo Sybertrak` passerade med exitkod 0 och separat färsk profil: val från fordonsmenyn, framåt, styrning, broms, backning samt testets dag-/nattljus och blinkers.
- Ingen mesh, Blender-källa, GLB eller fordonsmaterial ändras. Geometrin är fortsatt 267 meshresurser, 270 instanser, 116 528 trianglar och 24 material enligt den tidigare stålgranskningen. Ingen ny Blender-geometrikontroll behövs för denna shaderändring.

Slutlig körning med ordinarie shader laddad från projektet passerade med exitkod 0. Växling dag–natt–dag–natt verifierades. Nya bilder av Sybertrak och gatumiljön samt akutläkarbilens sida granskades. Den sistnämnda vyn är delvis skymd av ett trafikljus och bevisar inte utseendet på hela fronten. Betyget gäller Sybertrak; andra objekt får ingen automatisk betygshöjning.

## Kvarvarande begränsningar

Det jämna kalla bidraget gör ytor läsbara men ersätter inte varierade lokala reflexer. Marknivåns belysning och alla stadsdelar har inte mätts. Prestanda på Android och Steam Deck är inte verifierad i detta pass. Baksoffa, glasåtergivning och fler kupédetaljer återstår.

## Bilder

![Panel natt](sybertrak-night-reflections-20261207/panel-night-comparison.jpg)

![Helhet natt](sybertrak-night-reflections-20261207/front-night-comparison.jpg)

![Dag](sybertrak-night-reflections-20261207/front-day-comparison.jpg)

![Mulen natt](sybertrak-night-reflections-20261207/panel-overcast-comparison.jpg)

![Slutlig nattvy](sybertrak-night-reflections-20261207/final-truck-night.jpg)

![Stadsvy](sybertrak-night-reflections-20261207/final-city-night.jpg)

![Akutläkarbil natt](sybertrak-night-reflections-20261207/final-doctor-night.jpg)

![Akutläkarbil dag](sybertrak-night-reflections-20261207/final-doctor-day.jpg)
