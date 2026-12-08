# OpenGL-avslut: omprov 7 december 2026

Arbetslistans punkt 075 begärde omprov vid motoruppgradering. Ett separat tomt projekt kördes i Godot 4.8 RC 2 (`5ba7e0ac4`) med Compatibility, färska sparprofiler och nedanstående skript. Kameran renderar tre bilder, frigörs, och ytterligare tre bilder renderas före avslut.

```gdscript
extends SceneTree
func _initialize() -> void:
 run.call_deferred()
func run() -> void:
 var camera := Camera3D.new()
 root.add_child(camera)
 camera.current = true
 for i in 3:
  await RenderingServer.frame_post_draw
 camera.queue_free()
 for i in 3:
  await RenderingServer.frame_post_draw
 print("Camera rendered and freed; exiting after three more frames.")
 quit()
```

Båda processerna avslutades med kod 0. Inga texturläckor rapporterades. Radeon-körningen använde AMD Radeon Graphics, radeonsi/Renoir. Programvarukörningen använde `LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a` och llvmpipe LLVM 22.1.8. Båda använde Mesa 26.2.4. Xvfb gav varningar om inmatningsmetod och VSync; dessa är inte läckmeddelanden.

Tidigare fynd på 87 376 och 65 532 byte reproduceras alltså inte i denna motor- och drivrutinskombination. Motor och Mesa har båda ändrats sedan det äldre provet; orsaken kan inte tillskrivas en enskild ändring. Hela spelets minneshantering är inte verifierad av det tomma projektet.

## Radeon-logg

```text
Godot Engine v4.8.rc2.official.5ba7e0ac4 - https://godotengine.org
OpenGL API 4.6 (Core Profile) Mesa 26.2.4 - Compatibility - Using Device: AMD - AMD Radeon Graphics (radeonsi, renoir, ACO, DRM 3.64, 7.3.0-11-generic)

Camera rendered and freed; exiting after three more frames.
```

## llvmpipe-logg

```text
Godot Engine v4.8.rc2.official.5ba7e0ac4 - https://godotengine.org
WARNING: Failed to create wd.xic as the input method or its xim server may not have started yet.
     at: _create_xic (platform/linuxbsd/x11/display_server_x11.cpp:6409)
WARNING: Could not set V-Sync mode, as changing V-Sync mode is not supported by the graphics driver.
     at: set_use_vsync (platform/linuxbsd/x11/gl_manager_x11.cpp:372)
OpenGL API 4.6 (Core Profile) Mesa 26.2.4 - Compatibility - Using Device: Mesa - llvmpipe (LLVM 22.1.8, 256 bits)

Camera rendered and freed; exiting after three more frames.
```


## Hela skördeprovet 9 december

Första körningen av `res://tests/harvest_delivery.gd` på Radeon med Wayland och Compatibility avslutades med kod 0, men renderaren rapporterade två texturer om 349 524 byte vardera vid avslut. Testet laddade om flera fullständiga spelscener i samma process. En separat kontroll som renderade och frigjorde fyra skyar med stadens ordinarie shader avslutades utan motsvarande meddelanden.

Det grafiska skördeprovet renderar nu en bild efter spelstart och efter varje omladdning före nästa steg i testet. Godot 4.8 RC 2 körde igenom samtliga tre omladdningar och avslutades med kod 0 utan läckmeddelanden. Omprovet använde Radeon, Wayland och Compatibility i 960 × 600 med en färsk sparprofil. En passiv väntan på `frame_post_draw` kunde fastna i testet, så testet använder `RenderingServer.force_draw()` efter en processbild. Testläget utan grafik hoppar över den renderingen. Den underliggande orsaken till ursprungsloggen är fortfarande okänd.
