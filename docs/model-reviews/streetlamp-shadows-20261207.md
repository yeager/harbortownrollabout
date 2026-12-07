# Gatlyktor – sidoband på fordon

Granskad 2026-12-07 i Godot 4.8 RC 2, Compatibility, Radeon Renoir/Mesa. Ingen fordonsgeometri eller material har ändrats.

## Referenser

- [Godot, ljus och skuggor](https://docs.godotengine.org/en/latest/tutorials/3d/lights_and_shadows.html): självskuggning, bias och risken för att skuggor separeras från objektet.
- [Godot, Viewport och 16-bitars skuggdjup](https://docs.godotengine.org/en/stable/classes/class_viewport.html#class-viewport-property-positional-shadow-atlas-16-bits): djupformatets samband med precision och självskuggning.

## Diagnos och ändring

Det föregående provet visade att Sprinterans horisontella sidoband kom från lokala ljusskuggor. Två aktiva gatlyktor låg nära fordonet: (-93, 4,204, 39,92) och (-70, 4,204, 30,08). Båda hade bias 0,15, normalbias 2,0 och nattenergi 3,2.

Måttliga biasökningar ändrade bandningen men tog inte bort den. Bias 1,5–3 tog bort de tydliga banden i närbilden, men innebär större risk för separerade skuggor. Ett 32-bitars skuggdjup minskade bandningen utan att ta bort alla fina ränder i samma vy. Dessa alternativ har inte införts.

Gatlyktornas `shadow_reverse_cull_face` är nu `true`, så skuggkartan använder baksidorna. Det tar bort sidobanden på den slutna fordonskarossen utan att stänga av skuggorna eller höja bias. Befintliga värden 0,15/2,0, ljusenergi, räckvidd, skuggupplösning och djupformat är oförändrade. Ändringen gäller de 133 gatlyktor som byggs av `_build_lampposts`; sol och andra ljus påverkas inte.

![Jämförda alternativ](streetlamp-shadows-20261207/variants.jpg)

## Verifiering

- Slutligt grafiskt scenario avslutades med **exitkod 0**. Alla 133 gatlyktor hade skuggor och omvänd culling på vid normal start. Inställningen för gatlyktornas skuggor stängdes av och på genom den befintliga knappen; samtliga lampor följde valet.
- Tre fasta kameror jämförde normal inställning med den tidigare cullingen, både dag och natt. Sidobanden försvann, medan fordonens markskuggor fortfarande syns i den breda nattvyn.
- Det ordinarie `tests/weather_transition.gd` passerade med ny testprofil: väder, årstider, snö, spår, fotsteg, effekter och fontän. Spelarens sparningar användes inte.
- Ingen ny skuggkarta eller högre upplösning har lagts till. Prestanda på Android eller annan grafikbackend är inte uppmätt i detta pass.

[Grafisk körning](streetlamp-shadows-20261207/final.log) · [Väderprov](streetlamp-shadows-20261207/weather.log) · [Första jämförelsen](streetlamp-shadows-20261207/probe.log) · [Andra jämförelsen](streetlamp-shadows-20261207/probe-2.log)

## Bedömning och kvarvarande arbete

Sprinterans betyg kvarstår på **92/100** (21 + 25 + 18 + 20 + 8). Sidobanden från gatlyktorna är rättade i de granskade vyerna. Den breda nattvyn visar fortfarande ränder på taket; deras återstående ljus-/skuggorsak är inte verifierad eller rättad här. Grova lampinfattningar, förenklad optik, karossbredd, spegelplacering och upphöjd dekor kvarstår. Målet 99/100 är inte uppnått.

Omvänd culling kan bete sig annorlunda på ensidiga tunna ytor än på slutna karosser. Granskningen av dessa vyer är inte ett bevis för att alla stadens objekt och kameravinklar är färdigkontrollerade.

![Dag, närbild](streetlamp-shadows-20261207/comparison-day-0.jpg)
![Natt, höger](streetlamp-shadows-20261207/comparison-night-0.jpg)
![Natt, vänster](streetlamp-shadows-20261207/comparison-night-1.jpg)
![Natt, helhet och markskuggor](streetlamp-shadows-20261207/comparison-night-2.jpg)
