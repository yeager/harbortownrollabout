# Bärgningsrundan på Godot 4.8 RC 2

Verifierat 2026-12-07 mot commit `2c462653`, med Godot `4.8.rc2.official.5ba7e0ac4` och färsk separat sparprofil.

## Helrunda med trafikfrö 3

Kommando: `godot-4.8 --headless --fixed-fps 60 --script res://tests/recovery_route.gd -- 3`.

Provet körde till båda hämtningarna och båda leveranserna med aktiv trafik. Under andra hämtningen lämnade bärgaren plats nära (105,91; −45,91) och fortsatte. Vinschning, rampkontakt och lastens hjul kontrollerades av det ordinarie provet. Båda leveranserna gav ett kvitto och en belöning var. Nästa last sparades och återställdes vid omladdning i samma process, med korrekt saldo och poäng. Processen avslutades med exitkod 0 utan SCRIPT ERROR eller ERROR i loggen.

## Sparning i ny process

Kommando med samma testsparprofil: `godot-4.8 --headless --script res://tests/recovery_route.gd -- --verify-reopen`.

En ny process återställde bilen på flaket, 40 mynt, 40 leveranspoäng och exakt två kvitton. Exitkod 0 utan SCRIPT ERROR eller ERROR i loggen.

## Begränsning

Detta är ett lyckat headless-omprov med ett trafikfrö. Tidigare sporadiska stopp och motorfel är fortsatt öppna; ingen kodändring eller visuell granskning ingick. Det bevisar inte att alla trafiklägen eller alla fordonsuppdrag fungerar.
