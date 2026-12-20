# City granite wall review — AMD Linux, 2026-12-20

The existing `CityPerimeter` model uses eight collision-backed masonry runs, a granite block shader, continuous corner joins, bedding and separate profiled coping slabs. The game's masonry is regular and stylized. Visual references were [Naturstenskompaniet's Swedish granite masonry](https://www.naturstenskompaniet.se/produkt/mur-med-rubbelmonster/) and [Molnsätra's grey granite coping](https://molnsatra.se/produkt/3157-avtackning_granit_gra_03). The references support the stone/coping construction, while the game keeps its own simpler block pattern.

On an exact archived main project with pinned Godot NG `a1e61e917`, `tests/city_perimeter.gd` passed 36 junctions, 53 road segments, 217 asphalt meshes, eight wall runs and corner collisions. X11/OpenGL day and night views at the practice-yard corner showed a continuous base, corner and coping with no script errors. The worklist's specified structural item is complete. This review changes no geometry or rendering default and makes no FPS or Windows claim.

![Day view of the granite wall](../verification/granite-wall-day-20261220.png)

![Night view of the granite wall](../verification/granite-wall-night-20261220.png)

Private logs: `/home/yeager/.cache/granite-wall-audit/test.log` and `/home/yeager/.cache/granite-wall-run.log`.
