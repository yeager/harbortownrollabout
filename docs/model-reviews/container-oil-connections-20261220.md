# Volva Flakväx 6×2 tank oil connections · 20 December 2026

The existing hooklift rams already have moving local hose loops. This addition models only two short tank-side feed and return connections, with steel outlet ferrules, rubber bends and frame clips. They turn inboard behind the aluminium side guard; they do not pretend to model the concealed full hydraulic circuit. The parts remain fixed to the chassis while the container and lifting frame move.

[HIAB MULTILIFT XR2S/XR3S/XR5S operator manual, page 50](https://cms.hiab.com/contentassets/319f6494b3a947f7ac6162f206de0fab/multilift---xr-3s-_-5s---operator-manual.pdf#page=50) identifies the oil tank, return filter and main cylinder on a hooklift vehicle. The fictional truck's positions and dimensions were fitted to its existing tank. `tools/container_oil_connections.bob` is the Bob 0.1.5 tube layout source; Blender 5.3.1 imported its GLB with two meshes. The production shapes are generated in `environment/container_truck_model.gd`. Astra 6.3 was not available locally.

![Close side view](../verification/container-oil-connections-side.png)
![Container loading view](../verification/container-oil-connections-loading.png)

## Isolated verification

A complete archive of published game main `6f032ca9` was modified only under `~/.cache/harbortown-flakvax-lines-1220/project`. Pinned Godot NG `a1e61e917` imported it with fresh absolute XDG paths. Container jobs passed pickup, loading, delivery, unloading and replay; container clearance passed. A cache-only test sampled 91 hooklift frame/arm poses and compared the new parts against 12 moving meshes and 75 wheel meshes using transformed AABBs: zero overlaps. The container job test sampled the cargo's actual loading/unloading poses at 0.1-second steps against the new meshes: zero overlaps after the placement revision. The original longer hard-line candidate collided with the container floor at loading 3.8–4.1 seconds and unloading 2.2–2.5 seconds; an outward reroute cleared the sweep but floated over a rear wheel, so both versions were rejected. The short tank-side connections passed graphical X11/AMD close side and raised-container checks. These are geometry and gameplay checks, not FPS or Windows evidence.
