# Imported material coverage for existing models — 23 December 2026

The earlier [raw GLB inventory](legacy-glb-material-inventory-20261223.md) counts glTF texture references. It omits Godot's `tools/model_surface_import.gd` post-import finishes. I loaded every tracked, deliverable GLB with pinned Godot NG build2 `26443087b` and counted each imported mesh surface's **active** material and texture slots. This is a material-use count, not the number of unique textures or materials. Three tracked `source_blender/*` GLBs are raw source intermediates and were skipped; all 173 delivered GLBs loaded. Current game runtime code matches the sampled `7e55f81e` game copy used in the initial check; the final run below used the current main checkout directly.

| Imported group | Models | Surfaces | Base color | Detail albedo | Normal | Detail normal | Roughness | Shader surfaces |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Vehicles | 94 | 23,699 | 63 | 3,912 | 44 | 6 | 9 | 40 |
| Environment | 73 | 3,011 | 6 | 825 | 0 | 31 | 0 | 3 |
| Characters | 6 | 39 | 4 | 8 | 0 | 2 | 0 | 0 |

Examples: the existing library has 222 imported surfaces, 101 with shared detail albedo, two brick-shader overrides, and no standard normal or roughness texture slots. The police station has 287 surfaces, 122 with detail albedo and one brick-shader override. The police SUV has 82 surfaces, ten with detail albedo, and no normal or roughness slots. The older `fait_pinna` and `volva_sal` GLBs each have eleven flat-color surfaces. The Alma portrait has one fabric detail-normal use among sixteen surfaces. These counts do not judge whether each smooth painted surface needs a texture.

`art/surfaces/model_finish.gd` supplies shared detail albedo tiles by named finish and detail normals for selected fabrics. The library and police masonry use `environment/library_brick.gdshader`. Additional in-city material changes, including library frontage and glazing, occur after GLB import and are outside this count. Before adding maps to older assets, review those final city instances and near/moving/distant images; adding maps everywhere would add texture memory and sampling without necessarily improving the appearance.

Reproduce from the project root using the pinned editor and fresh absolute XDG directories:

```bash
git ls-files '*.glb' > /tmp/harbortown-glbs.txt
XDG_DATA_HOME=/tmp/ht-material-data XDG_CONFIG_HOME=/tmp/ht-material-config \
XDG_CACHE_HOME=/tmp/ht-material-cache godot-4.8 --headless --path . \
  --script res://tools/diagnostics/imported_material_inventory.gd -- \
  --paths=/tmp/harbortown-glbs.txt
```

The full run produced 173 model rows, three explicit source-only skips, no load or script errors, and the totals above. No asset, material, rendering default, or engine pin changed in this audit.
