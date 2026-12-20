# Harbor Fuel station canopy

This isolated candidate was built from game main `e3415742`. The colored fascia and light underside draw on [Shell Botswana's station photograph](https://www.shell.co.bw/about-us/the-shell-brand.html). A [street photograph published by WCNC](https://www.wcnc.com/article/traffic/gas-prices/report-price-gouging-north-carolina-south-carolina-gas-shortage-colonial-pipeline/275-f05a5cc4-3e98-4e3b-8b35-6f06940b700d) shows a continuous band around the corner. The game retains Harbor Fuel's own colors and signs.

## Model and rendering cost

Astra 6.3, Bob 0.1.5 and Blender 5.3.1 built the canopy. Run `blender -b -P tools/build_station_canopy.py` with Bob on PATH. Bob reports four small gaps between nonadjacent layers that have another layer between them; adjacent layers overlap by 10 mm. All five parts are closed. Blender's game QA of `Soffit` reported 508 triangles, four materials, one UV map, no errors and no warnings. Solid and wire views were reviewed.

One mesh with four surfaces replaces seven boxes totaling 84 triangles. The model adds 424 triangles; frame rate and draw-call impact were not measured. No new lights were added.

## In-game checks

Import with pinned Godot NG in an isolated absolute XDG profile. Then run `LIGHT_OUT=/absolute/image-directory godot-ng --display-driver x11 --audio-driver Dummy --script res://tools/review_station_canopy.gd` with an existing image directory.

Godot NG `a1e61e917` on AMD/OpenGL showed a 16.24 × 9.24 × 0.705 m canopy with its underside 4.34 m above ground. Both existing pillar collision volumes meet the roof. A continuous light strip shares the station lamps' material, with emission energy 0 by day and 2 at night. `pump_prices`, `world_name_signs`, `charge_audio` and `car_wash_audio` passed, covering fuel prices, seven-language signs, charging and the car wash. The station building and pumps still need a combined model review.

![Daylight corner](station-canopy-corner.png)
![Daylight station](station-canopy-day.png)
![Night station](station-canopy-night.png)
