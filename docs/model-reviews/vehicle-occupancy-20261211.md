# Vehicle occupancy and construction access — 2026-12-11

The loading-bay trucks now have seated crews. The construction site no longer has a perimeter fence or its six collision barriers. Existing structural and work-equipment collisions remain.

## Occupancy correction

The initial runtime audit found two actual missing crews: `Warehouse/LoadingTruck` and `Warehouse/StandbyTruck`. Both now reuse the existing construction-truck cab and traffic-crew builders. Driver and passenger positions derive from the actual cushion and footwell AABBs. The pelvis is 8 mm below the cushion top; feet use the existing shoe-sole geometry; the driver's hands follow the steering-wheel grips. Passenger-side cab parts have explicit names so both seats can be found reliably. Mixers using that same cab also receive the fitted seated pose.

The independent [Volvo FM/FMX driving-package reference](https://stpi.it.volvo.com/STPIFiles/Volvo/FactSheet/DRIVEFM_Eng_04_2110593.pdf) was consulted for the driver-seat/control layout. No manufacturer dimensions or images were copied into the game; pose dimensions come from the existing runtime cab geometry. This is crew integration, not a full vehicle-quality rerating.

`tests/vehicle_occupancy.gd` passed 124 road selections (62 vehicles, Axel and Alma), the three special gallery activities for both characters, automatic road traffic and cyclists/mopeds, both tram directions, motorboat/police-boat skipper, ferry skipper, helicopter crews, forklift, construction mixer and combine. It checks exterior-view driver/body visibility and that the player driver moves with its vehicle. Warehouse pelvis height is checked against the actual cushion. This structural audit does not replace a close ergonomic review of every cabin.

The initial audit also falsely rejected two baked cyclist heads because its geometry query omitted the node itself; the test was corrected without adding duplicate riders. The first fitted-cab attempt exposed unnamed duplicate passenger-side parts; explicit names and wildcard lookups fixed it. Final headless and graphical logs contain no script/shader errors.

Graphical Compatibility checks at 1280 × 800 reviewed the warehouse crews in daylight and night:

- [Truck fronts](../verification/warehouse-crew-front-day-20261211.jpg).
- [Driver and passenger in daylight](../verification/warehouse-crew-driver-day-20261211.jpg).
- [Night view](../verification/warehouse-crew-driver-night-20261211.jpg).

## Open construction perimeter

Removed the six `_fence()` construction calls and their collision registration. `tests/construction_site_open.gd` passed 13 walking samples along the former boundary and drove a vehicle across the former front fence line using the normal driving code. The running game was visually checked in an [overview](../verification/construction-open-20261211.jpg).

The full `construction_site.gd` and `warehouse_loading.gd` scenarios passed after the final changes, including mixer delivery, site workers, bulldozer access, forklift loading/unloading, three-pallet delivery and truck return. Fresh user-data directories protected player saves.

Reproduce with Godot 4.8 RC 2 and fresh XDG_DATA_HOME directories:

```sh
godot-4.8 --headless --script res://tests/vehicle_occupancy.gd
godot-4.8 --headless --script res://tests/construction_site_open.gd
```

The occupancy test accepts `-- --warehouse-images=/absolute/directory` in a graphical session; `--warehouse-only` skips the road-gallery loop for a shorter close visual check. The site test accepts `-- --image=/absolute/path.png`.
