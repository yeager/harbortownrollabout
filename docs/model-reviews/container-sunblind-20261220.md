# Volva Flakväx 6×2 interior sunblind · 20 December 2026

The restored procedural cab already has formed glazing, mirrors and a detailed instrument panel. This addition places a short interior blind in a rounded cassette at the upper windscreen edge. It has a textile panel, lower rubber hem and two end caps. The blind is fixed in a partly extended position; no player control is implied. The external visor and the other Flakväx 460 remain unchanged.

[Volvo's FMX Day Cab fact sheet, page 3](https://stpi.it.volvo.com/STPIFiles/Volvo/FactSheet/FMX-DAY6_Eng_01_333502149.pdf#page=3) identifies an integrated sun visor above the windscreen. The fictional truck uses this as a layout reference; the model dimensions are fitted to the game cab. The Bob 0.1.5 source is `tools/container_sunblind.bob`; production rebuilds those same dimensions in the procedural cab. Blender 5.3.1 imported the Bob GLB successfully. Astra 6.3 was not available.

![Daylight driver view](../verification/container-sunblind-day.png)
![Night driver view](../verification/container-sunblind-night.png)

## Isolated verification

A complete disposable copy of the active game was used; the 331-entry active worktree was not touched. Pinned Godot NG `a1e61e917` imported the copy using fresh absolute XDG paths. `container_fixed_parts`, `container_clearance` and `container_jobs` passed. The latter measured 108 mm of headroom for Axel and 147 mm for Alma and passed pickup, loading, delivery, unloading and replay. The X11 AMD graphical `container_review` completed and a second capture compared visible/hidden blind in identical day/night views. Pixel differences remained within the upper windscreen band: daylight x=520..1873, y=199..312; night x=518..1873, y=199..338 at 1874×901. The road and instrument panel remain visible. Exterior front view was also inspected. These are visual/functional checks, not FPS or Windows evidence.
