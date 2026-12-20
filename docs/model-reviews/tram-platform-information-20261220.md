# Tram platform information housing — 20 December 2026

The four shelters now carry a shallow steel information case beneath the analog clock at the ramp end. The face has two amber route strokes on dark glass. These are schematic graphics, not live service times. No new player-facing text or light was added.

The visual reference is [Region Stockholm's Tvärbanan design guide, page 40](https://www.regionstockholm.se/4a4a13/contentassets/17e162413c004fc692623688c9ada7d4/gestaltningsprogram-tvarbanan-till-helenelund-version-2.0.pdf#page=40), which depicts a rectangular information display below an analog clock. The game's case is an original, simplified model; it does not reproduce the guide's text or branding.

Bob 0.1.5 source is `source_blender/tram_platform_information/information.pipe`. Blender 5.3.1 source is `information.blend`, regenerated with `finish.py`. The exported `environment/tram_platform_information.glb` contains three shared material surfaces and is 12 KiB. It is instanced once per shelter in `scripts/tram.gd`, with its top mount below the canopy and its lower edge above head clearance. No collision or extra light is added.

Pinned Godot NG `4.8.stable_harbortown1.harbortown.a1e61e917` imported the model and passed `tests/tram_platform_alignment.gd` (36 platform cases) and `tests/tram_weather_shelter.gd`. The model was inspected in a graphical Godot front view and in the live stop scene at close range in day and night modes. The case is legible under the canopy in both lighting conditions. Saved images: [day](images/tram-platform-information-day-20261220.png) and [night](images/tram-platform-information-night-20261220.png).
