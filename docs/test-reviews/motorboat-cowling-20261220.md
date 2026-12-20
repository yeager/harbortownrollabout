# Motorbåtens motorkåpa, 20 december 2026

[Suzukis DF115B-bilder och luftintagsritning](https://www.globalsuzuki.com/marine/lineup/df140b-115b-100c/) och [Borastores ljusa och mörka motorer](https://www.borastore.com/it/motore-fuoribordo-df115b-suzuki) gav vägledning för den välvda överdelen, delningen mot underkåpan och sidornas kontrast. Den egna kilformen använder skrovets blå färg. Inga fotografier eller tillverkarlogotyper ingår.

![Motorkåpan från kaj och akter i Godot](../verification/motorboat-cowling-20261220.png)

Bob 0.1.5 bygger sju delar i `tools/motorboat_cowling.bob`. Blender 5.3.1 sammanfogar delarnas triangelsömmar och skapar UV-kartor. Bygg från projektroten med `PYTHONHASHSEED=0 blender -t 1 -b --factory-startup --python-exit-code 1 -P tools/build_motorboat.py`. För att stabilisera exporten avrundas båtens UV-koordinater till fem decimaler. Tre byggen, varav ett i en separat katalog, och en ny export från återöppnad `Motorboat.blend` gav samma GLB med SHA-256 `758bce34bc68c7b57837ce16235e9e416e8b53a05ac9581c4c39c285b9ae0d0a`.

Blender-kontrollen för spel godkände samtliga sju delar. Kåpan har 428 trianglar, tätningen 188, luftintaget 92, låset 92, lamellerna 132, sidofälten 24 och accentlisterna 16. Den enda varningen gäller att nederkanten ligger 0,285 m över nollplanet, vilket följer motorns infästning vid aktern. Granskning med delfärger och trådnät visade inga lösa delar.

Godot NG 4.8 a1e61e917 klarade `boat_helm_fit`, `boat_steps`, `boat_wakes` och `gamepad_controls` med nya profiler. Fyra vyer i spelet på AMD med X11 och OpenGL visade båten vid kaj och motorn i mittläge samt vid ±0,52 radianer. Styrled och propeller har kvar sina fästpunkter. En lanternstolpe skymmer en del av den ena sidovyn.
