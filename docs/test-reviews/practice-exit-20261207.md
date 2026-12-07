# Körskoleprovets avslut, 2026-12-07

`tests/practice_driving.gd` använder nu spelets ordinarie `_finish_quit(false)` efter godkänt prov. Den stoppar ljud, köar bort spelscenen och väntar minst 0,4 sekunder före motoravslut. Tidigare anropades `SceneTree.quit()` direkt. Ingen av provets kör-, återställnings-, spar-/återupptagnings- eller i-/urstigningskontroller ändras. Testet sparar inte en extra checkpoint vid avslutet.

## Observation och avgränsning

[Den tidigare körningen](../model-reviews/fleet-parking-gardens-20261207/practice.log) rapporterade två ObjectDB-instanser och en resurs kvar vid avslut efter funktionell passage. Detta var anledningen till jämförelsen. Varningarna reproducerades inte i de två nya körningarna av det oförändrade provet. Därför är grundorsaken inte fastställd och ändringen bevisar inte att en läcka i spelet har rättats.

Både direkt avslut och ordinarie avslut provades med och utan `--verbose`, med fyra separata nya XDG_DATA_HOME under lokal cache. Alla fyra prov avslutades med kod 0 och samma godkända funktionsmeddelande. Ingen av de fyra nya körningarna rapporterade ObjectDB-/resursvarningarna. Båda utförliga körningarna rapporterade däremot 38 kvarvarande StringName-namn vid motoravslut; detta påverkades inte av ändringen och är inte utrett här.

Den provade experimentfilens innehåll kopierades oförändrat till det ordinarie provet. [Resultat och SHA-256](practice-exit-20261207/results.json).

- [Före, normal logg](practice-exit-20261207/before-normal.log).
- [Efter, normal logg](practice-exit-20261207/after-normal.log).
- [Före, utdrag ur utförlig logg](practice-exit-20261207/before-verbose-excerpt.log).
- [Efter, utdrag ur utförlig logg](practice-exit-20261207/after-verbose-excerpt.log).

Ändringen standardiserar testets normala avslut mot spelets egen livscykel. Den ändrar inga modellbetyg. Tidigare anteckning om intermittenta resursmeddelanden behålls som historisk observation.
