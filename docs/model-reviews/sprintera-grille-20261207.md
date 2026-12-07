# Sprintera – öppen grill och försänkt kylaryta

Granskad 2026-12-07 i Blender 5.3 och Godot 4.8 RC 2. Modellen är parkerad vid Kebabfabriken.

## Referenser

- [Doruk, grill A9108852600 för W907/W910 2018–2020](https://dorukoto.com/en/product/03958-mercedes-benz-sprinter-front-grill/): fristående reservdel som stöd för grillens indelning. Ingen originalsymbol används i spelet.
- [Original grillbeklädnad A91088526009K83](https://hirschvogel-autoteile.de/exterieur/anbauteile-optik/kuhlergrills/original-mercedes-benz-kuehlergrillverkleidung-sprinter-w907-w910-a91088526009k83.html): delidentitet och formreferens. Spelmodellens mått är uppskattningar, inte uppmätningar av reservdelen.

## Ändring

Den tidigare svarta plattan med fyra ljusa metallribbor har ersatts av en sluten, trapetsformad ram med öppet centrum. Karossen har ett verkligt urtag. Tre böjda grafitribbor ansluter till ramen och en separat kylaryta med 29 kylflänsar ligger bakom. Flänsarna delar en mesh och en materialplats. Från ramens främsta yta till kylarytans framsida är det 313 mm; flänsarna ligger framför kylarytan.

Karossens huv, huvudlampor och stötfångare är oförändrade. Detta är ett konstruktionssteg, inte en färdig ombyggnad av fronten. Grillramen framstår fortfarande som grov, och lampornas vita block och huvens långa sluttning är tydliga nästa brister.

## Verifiering

- Källmodell: **0 fel, 52 varningar**. 32 plana n-gon-rapporter, 12 rapporter om delade hörn, 7 dolda kontaktytor och det tidigare inneslutna höga bromsljuset. De plana ändlocken och kontaktytorna accepteras i detta pass; bromsljuset kvarstår som öppen brist.
- Återimporterad GLB: **0 fel, 151 varningar**. 143 rapporter om delade normal-/UV-hörn och 8 dolda kontaktytor. Kylflänsarnas första gemensamma mesh hade överlappande UV-öar. Den är nu ompackad och slutkontrollen rapporterar inga UV-varningar.
- Export: **143 meshresurser/instanser, 54 052 trianglar, 14 material, 2 272 952 byte**. Före: 142, 48 604, 12 och 2 007 132 byte. Flänsarna har 5 452 trianglar och kan förenklas vid senare optimering.
- Kaross: 16 422 trianglar; ram: 322; vardera ribban: 76; kylarytans bakstycke: 156. Den nya grillgruppen har totalt 6 158 trianglar.
- Material-, del- och trådnätsvyer av källgrillen och hela återimporten har granskats. Godot-importen passerade. Det ordinarie dekorprovet passerade för båda sidor på alla sju språk. Slutlig bildtagning i huvudscenen avslutades med exitkod 0. Tre fasta kameror visar samma placering före och efter. Ingen ny körfunktion har lagts till.

[Käll-QA](sprintera-grille-20261207/source-qa.json) · [GLB-QA](sprintera-grille-20261207/glb-qa.json)

![Grillens delar](sprintera-grille-20261207/assembly-material.png)
![Delkontroll](sprintera-grille-20261207/assembly-random.png)
![Trådnät](sprintera-grille-20261207/assembly-wire.png)
![Hela modellen](sprintera-grille-20261207/material.png)

## Betyg

Betyget kvarstår på **92/100**: form 21/25, konstruktion 25/25, material 18/20, detaljer 20/20 och funktion 8/10 enligt befintlig skala. Grillen har fått verkligt djup, men de kvarvarande frontproportionerna motiverar ingen höjning. De höga historiska delbetygen är inte ett bevis för att alla detaljer är färdiga. Målet 99/100 är inte uppnått.

![Helhet före och efter](sprintera-grille-20261207/comparison-0.jpg)
![Närbild från höger](sprintera-grille-20261207/comparison-1.jpg)
![Närbild från vänster](sprintera-grille-20261207/comparison-2.jpg)
