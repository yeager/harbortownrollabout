# Hospital entrance glass markings

The doors and fixed panes had no markings above or below the horizontal bars. The [paired doors in Hull](https://www.solarfrost.co.uk/post/safety-window-film-and-glazing-manifestations-installed-at-respite-centre-in-hull) and [Northwick Park Hospital](https://www.archetech.org.uk/northwick-park-hospital/) inspired the light dots. The [two-row installation photograph](https://www.windowfilms2000.co.uk/wp-content/uploads/2020/04/Regulation14_manifestations_datasheet.pdf#page=1) informed the spacing. The game uses enlarged 72 mm dots on 168 mm centres at heights of 0.90 and 1.59 m. A cut-out cross in each upper disc picks up the hospital sign. The film leaves the handgrip mounts clear.

## Build

The [Bob source](../../tools/hospital_film.pipe) was built with Astra 6.3 and defines 14 closed solids per pane. With Bob 0.1.5 on PATH, run the [builder](../../tools/build_hospital_film.py) from the project root.

```sh
blender -b --factory-startup --python-exit-code 1 -P tools/build_hospital_film.py
```

The builder validates positive volumes and the single cross-shaped opening. It keeps only the street-facing surfaces. The [Blender source](../../source_blender/HospitalFilm.blend) and reimported [GLB](../../environment/hospital_film.glb) each had 174 triangles, 200 vertices, one material, no loose vertices and zero detected UV overlap in Blender 5.3.1. Godot places four copies in one MultiMesh, 1 mm in front of the glass, with shadows off and a 28 m visibility limit. The glass, entrance lighting and collision shapes are unchanged.

## Verification

The isolated 2e4bbded archive used pinned Godot NG build 2 (26443087b) and fresh profiles. Headless checks passed for hospital_handoff, hospital_helicopter, ambulance_fittings, ambulance_seating, ambulance_wheels and walker_bounds_reuse. The handoff test covers the accessible path, collision with both planters, the closed ward, a single patient handoff and the doctor car route. Only graphical Godot reports MultiMesh instance transforms, so the four film positions are checked there.

AMD OpenGL views covered the approach, the door pulls and an oblique angle by day and at night. The dark bench remains visible. The vestibule light reduces contrast on one central disc at night depending on viewing angle. Rain, Windows and frame cost were not measured.

![Hospital approach by day](../verification/hospital-film-day.jpg)

![Hospital approach at night](../verification/hospital-film-night.jpg)
