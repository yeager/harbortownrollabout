# In-city material coverage for older buildings — 23 December 2026

The [imported GLB inventory](imported-material-coverage-20261223.md) precedes city assembly. I loaded `main.tscn` with pinned Godot NG build2 `26443087b`, started the game, and counted active material slots under two older building nodes after runtime frontage, glass, masonry and other additions. These are counts of **surface uses**, not unique textures or materials. The police-station subtree includes runtime children, so its counts are not directly comparable with only `environment/polisstation.glb`.

| City subtree | Meshes | Surfaces | Detail albedo slots | Shader surfaces | Material overrides | Standard normal/detail-normal/roughness texture slots |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Biblioteket | 248 | 256 | 101 | 28 | 44 | 0 |
| Polisstationen | 1,636 | 1,675 | 294 | 29 | 540 | 0 |

The zero in the last column applies to `StandardMaterial3D` texture properties, **not** to the whole rendered surface. `environment/library_brick.gdshader` calculates brick/mortar roughness and normal variation procedurally using screen derivatives. Other shader surfaces and glass require their own visual and performance review before adding image maps. This confirms that raw GLB texture slots alone understate delivered material detail, especially for the older library and police station. No asset or rendering default changed.

Reproduce from the project root with the pinned editor and fresh absolute XDG directories:

```bash
XDG_DATA_HOME=/tmp/ht-city-material-data XDG_CONFIG_HOME=/tmp/ht-city-material-config \
XDG_CACHE_HOME=/tmp/ht-city-material-cache godot-4.8 --headless --path . \
  --script res://tools/diagnostics/city_material_inventory.gd
```

The diagnostic also accepts `-- --nodes=Biblioteket,Polisstationen` to select exact city-node names. It reports delivered active materials after `_start_game`; it does not grade appearance, texture memory or every procedural prop. Those require targeted city views and frame-time checks under the [rendering standard](../rendering-standard.md).
