# Scene root inventory and cost isolation — 2026-12-12

Against source `9abc602ff`, local Godot 4.8 RC 2 / Compatibility / Radeon Renoir. No production defaults or released artifacts changed. Windows RTX 4060 performance remains unresolved.

## Method

The existing two held fuel-station views use the same setup as the [material/shadow investigation](render-cost-isolation-20261212.md): actual 960 × 600, daylight/dry, scale 1, no frame cap/V-Sync, original geometry, fresh user data. The main callback is stopped and time scale is zero while sampling. Each view has four blocks, 60 settling frames and 80 samples per block, in A/B/B/A or B/A/A/B order. B hides the 64 parked vehicle roots temporarily; original visibility is restored after the trial. It is an attribution diagnostic, not proposed gameplay behavior. Active vehicles, traffic and city geometry remain. Clean exit; 640/640 focused samples.

The inventory visits all MeshInstance3D nodes, excludes invisible/layer-masked geometry, and conservatively rejects world-space AABBs wholly outside a camera frustum plane. Remaining nodes are grouped by parked vehicle ancestry or direct city child. Surface counts are **frustum candidates**, not actual GPU draw calls: this does not model occlusion, native LOD, shadow submissions, pass count or a grouped renderer light limit. Native mesh/material counts refer to resource identities, not equal geometry/parameters. Anonymous root names are generated identifiers, not stable asset names.

## Held parked-visibility comparison

| View | Original → parked hidden median ms | Calls | Primitives |
| --- | ---: | ---: | ---: |
| Forecourt | 31.541 → 26.876 | 15828 → 14431 | 1313782 → 1256182 |
| Close pump | 43.084 → 32.712 | 24377 → 17627 | 2453048 → 1663809 |

Forecourt block medians were 26.502 / 26.134 / 27.824 / 34.501 ms. The large baseline drift limits its timing conclusion. Close-up blocks were 33.039 / 43.056 / 43.242 / 31.581 ms, supporting a local parked-vehicle cost. Even removing all parked models leaves expensive rendering; optimizing only them cannot be assumed sufficient. No cross-process timing percentages or normal-driving/Windows gains are inferred.

## Inventory

The scene had 87,565 mesh nodes, of which 75,142 were visible in the tree. The overview admitted 12,404 candidate surfaces, including 1,283 in parked roots. Its largest individual root was ShoppingCenter: 1,780 meshes/surfaces, 1,541 materials, 200 native mesh resources. Two anonymous roots followed with 1,149 and 1,006 surfaces; the active emergency vehicle had 707 and SuburbanVillas 608.

The close-up admitted 19,384 candidate surfaces, including 5,976 in parked roots. The largest anonymous root had 3,248 surfaces; ConstructionSite had 2,450, Work vehicle yard 930, another anonymous root 888 and PavingSite 769. These counts locate investigation targets, not measured per-root milliseconds. A subsequent same-scene provenance lookup identifies the large `@Node3D@22455` root as `scripts/tram.gd` and `@Node3D@24614` as `scripts/street_signals.gd`. Root IDs are diagnostic only. The parked-hidden close-up was visually inspected: city/pump/active tram geometry remains, while parked machinery disappears.

## Evidence and next experiment

Cache-local `render-root-cost-isolation.gd`, `render-root-parked.log`, and `render-root-parked-20261212/{paired.csv,summary.json,inventory-0.json,inventory-1.json,snapshot-*-block-*.png}`. Reproduce through the fresh-data launcher using graphics and `-- --diagnostic-parked --output-dir=/absolute/cache/path`. The generic CSV `batched` column means parked visibility is disabled; no batching is built by that mode.

The existing source-only `--experimental-shopping-materials` switch permits an immutable finish cache within the shopping centre factory. A follow-up should compare native instancing under that already-shared-material state; it must not mislabel that baseline as ordinary private-material gameplay. Door movement, per-instance material ownership, night lighting and view transitions remain required before any default activation.


## Shopping-centre follow-up probe

The existing immutable-finish switch was enabled before scene construction (`--experimental-shopping-materials`). The source `StaticMeshInstances` helper then accepted 1,555 details into 213 native groups within the mall. The A representation restores the original meshes **with already-shared materials**; B selects the instances. This run does not measure the switch's private-material → shared-material cost, and it does not install mall instancing into normal gameplay.

The same two city cameras completed another 640/640 focused samples and clean exit. Overview calls fell 15,828 → 14,486 with unchanged 1,313,782 primitives. Median frame time was 36.798 → 34.897 ms, but block medians were 38.872 / 34.558 / 35.096 / 34.046 ms: baseline drift prevents a reliable gain claim. In the close-up, the mall makes no submission difference: calls remain 24,377 and primitives 2,453,048. Timings nevertheless change 70.030 → 68.701 ms (blocks 66.169 / 70.606 / 68.607 / 70.910), illustrating why small pooled timing differences alone are insufficient evidence.

Both saved A/B city image pairs were pixel-identical (zero changed pixels). The overview candidate was inspected. These are distant/occluded city views, not a close interior/exterior or complete door/night review. They prove neither full model fidelity nor default readiness. Keep the candidate cache-only; direct mall views and functional review are required if it is pursued.

Local evidence: `shopping-native-instancing-profile.gd`, `shopping-native-instancing.log`, and `shopping-native-instancing-20261212/{paired.csv,summary.json,snapshot-*-block-*.png}`. The log also records large-root script/scene provenance. Reproduction requires the existing shared-finish flag, graphics, isolated user data and an absolute output directory. Original game sources remain unchanged.
