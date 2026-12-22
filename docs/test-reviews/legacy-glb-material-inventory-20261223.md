# Existing GLB material inventory — 23 December 2026

The rendering standard includes older vehicles, buildings, characters and props. This source-level inventory parsed the JSON chunk of every tracked GLB and counted standard glTF texture references in each material. It is a reproducible baseline for choosing material pilots, not an assertion about final imported Godot materials: runtime scripts and scenes can override or add textures, and procedural objects are outside this GLB list.

| Tracked GLB group | Files | Material records | Base-color slots | Normal slots | Metallic-roughness slots |
| --- | ---: | ---: | ---: | ---: | ---: |
| Vehicles | 94 | 1,796 | 23 | 6 | 1 |
| Environment | 73 | 369 | 4 | 0 | 0 |
| Characters | 6 | 34 | 4 | 0 | 0 |
| Other | 3 | 17 | 0 | 0 | 0 |

These are material-slot counts, not counts of fully textured models; several slots may share one image. The environment group includes older buildings as well as vegetation and props. For example, the delivered library GLB has 219 mesh records and 20 materials with no standard glTF texture slots; the police station has 286 meshes and 12 such materials. Smooth painted and glass surfaces do not automatically need added normal noise. Before changing either asset, inspect actual Godot overrides, the editable master and independent visual references, then measure near and road-distance views, texture memory, draw work and matched AMD frame times. Windows and macOS performance require native checks. No asset or rendering default changed in this audit.

Method: `git ls-files '*.glb'` followed by reading each GLB JSON chunk and testing `pbrMetallicRoughness.baseColorTexture`, `normalTexture` and `pbrMetallicRoughness.metallicRoughnessTexture` for each material. All 176 tracked GLBs parsed without error.
