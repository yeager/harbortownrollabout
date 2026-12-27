# Emergency vehicle review

The [six-axis estimates](../Modellbetyg.md) cover the assembled vehicles. The Linux Godot NG Compatibility captures use fixed daylight, the refreshed driver pose and two opposing views in the city. Vehicles are staged for inspection. Wikimedia Commons photographs are linked as class references and are excluded from the build. Night visibility, weather and full interior fidelity remain open.

![Ambulance, police car, fire engine and police SUV](../verification/emergency-fleet-0.jpg)

- 0. The compartment seams, green blocks and blue lamp housings read well. The long bonnet and square patient box differ from the [Swedish ambulance](https://commons.wikimedia.org/wiki/File:Ambulans.jpg). The yellow roof loses detail in sun.
- 1. The [patrol SUV](https://commons.wikimedia.org/wiki/File:BMW_X5_Police.jpg) has a similar tall cabin and bumper treatment. The [Swedish police reference](https://commons.wikimedia.org/wiki/File:Polisbil_Volvo_V70.jpeg) supports the colour split. The dark wheels and bright rear glass obscure detail.
- 2. Compare the [crew cab and lockers](https://commons.wikimedia.org/wiki/File:Fire_engine_Scania_P114G_front.jpg). The steps, shutters and ladder distinguish the equipment bays. The front trim is simpler and the shutters look uniformly clean.
- 12. The [Stockholm patrol vehicle](https://commons.wikimedia.org/wiki/File:Stockholm,_Polis_31-9340_Volvo.jpg) has a similar blue bonnet stripe and bright flanks. Windshield reflections wash out the pillars, and the rear quarter graphics have blunt edges.

![Police motorcycle, emergency doctor SUV and armoured police vehicle](../verification/emergency-fleet-1.jpg)

- 60. The [police riders](https://commons.wikimedia.org/wiki/File:Swedish_police_on_motorcycles.jpg) informed the helmet contrast and fairing comparison. The bike has legible panniers and a beacon, but the fairing is narrow and the windscreen is too opaque. Rider clothing remains generic.
- 61. The [Stockholm medical SUV](https://commons.wikimedia.org/wiki/File:Akutbil_Region_Stockholm_Volvo_XC90_2024_%28front%29.jpg) carries distinct orange lower markings. The game has the stepped side pattern and tall rear lights, but simplified nose graphics and nearly flat yellow paint.
- 62. The [Göteborg photograph](https://commons.wikimedia.org/wiki/File:Sandcat_Polisen_G%C3%B6teborg_2009-06-24_1.jpg) shows inset lamp groups and dark armour. The game preserves the winch, rack and mirror arms. The panels still need more variation in finish.

## Lamp placement

![Old detached indicators above and corrected indicators below](../verification/armoured-lights.jpg)

The overall bounds include the winch and rear equipment. They previously placed amber boxes in mid-air. The four overlays now sit on the imported amber and red lens clusters. The driving test checks both turn directions, one front and one rear light per side and contact within 2 mm of the imported surface using triangle intersections. Camera distance and location differ between the two rows.

## Shared helmet

![Old and revised helmet followed by Axel and Alma close-ups](../verification/helmet-fit.jpg)

The previous hemisphere extended about 126 mm above the standard hair mesh. The replacement shares one rounded shell with a raised brow, lower ear coverage and a dark lining. The classic moped test checks both characters, visible headwear, crown clearance and the triangle budget. These images check the open face and glasses from two angles. The model still lacks a strap and visor.

The isolated test rotated one helmet at 900 × 720 using Godot NG 26443087b on Linux llvmpipe Compatibility. Two uncapped ABBA BAAB runs each used six settling frames then 30 timed frames per pass. The original 4,224 triangles became 864 with two reported frame draws in both cases. Median pass means across the runs fell from 2.13 to 1.61 ms. This measures the isolated shell only. City FPS, physical GPU and Windows performance remain unverified.
