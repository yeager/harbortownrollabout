# Tram platform display weather seal

The four shelter displays had a flat glass rectangle against the steel case. This revision gives each display a narrow black perimeter gasket and a shallow lower drip lip. The route strokes and clock placement stay unchanged.

## Reference

[Region Stockholm's Tvärbanan design guide, page 40](https://www.regionstockholm.se/4a4a13/contentassets/17e162413c004fc692623688c9ada7d4/gestaltningsprogram-tvarbanan-till-helenelund-version-2.0.pdf#page=40) establishes the display below the analog platform clock. [TfL's approved product catalogue, page 186](https://trueform.com/wp-content/uploads/2013/08/Trueform-Products-and-Services-Catalogue-2014.pdf#page=186) shows weather-framed passenger information panels. The game's gasket and lip are original details based on that enclosure pattern.

## Build and verification

Bob 1.3.1 built five closed solids from `source_blender/tram_platform_information/information.pipe`. Blender 5.3.1 joined the four gasket rails into one shared finish and exported the edited source blend and GLB. The finishing script now finds the Principled shader by node type, which works with the installed Blender build. The resulting GLB has four material surfaces instead of three and adds 140 bytes. No collision or light was added.

Pinned Godot NG `26443087b` reimported the GLB. `tests/tram_platform_alignment.gd` passed 36 platform cases and `tests/tram_weather_shelter.gd` passed. A graphical AMD Compatibility close-up shows the inset seal and lower lip [after the change](../verification/tram-platform-display-seal-20261226.png). A matched isolated render of committed main made the difference visible; 14,501 pixels changed within the display area. The first candidate render exited cleanly. A later repeat wrote the image but lingered during Godot shutdown until its 90-second timeout, so that repeat is excluded as a clean runtime check. Game-wide FPS cost and native platform rendering remain unmeasured. No 99/100 rating is claimed.
