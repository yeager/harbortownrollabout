# Road grader engine hood · 26 December 2026

The generic road grader's rear engine hood had a flat rear face and nearly straight shoulder line in the close model views. Independent references were checked again: the [Volvo G930 archive and photos](https://www.volvoce.com/global/en/products-and-services/past-products/motor-graders/volvo/g930/) and [G930B series brochure, cover](https://www.volvoce.com/-/media/volvoce/global-site/products-and-services/past-products/documents/10-motor-graders/07-volvo/v-g930b-960b/productbrochure_g930btog960b_en_21_20025150-c.pdf?v=_q0_Pw#page=1) show the long power compartment behind the cab and its soft shoulders. The game machine remains an original stylised grader without manufacturer marks.

Bob 1.3.1 now builds a closed loft with rounded shoulders and a tapered, softened rear end. The existing top-level `Rounded engine cover` node receives its mesh, so the fixed-body material batching still applies. The service panel, cooling slots, exhaust, cab, six wheels, blades, ripper, driver and mission nodes retain their positions. The source and export command are:

```sh
bob eval --strict tools/road_grader_engine_hood.pipe --out environment/road_grader_engine_hood.glb
```

The final Bob mesh has 812 triangles, one closed component, zero boundary edges and zero nonmanifold edges. A first loft without a softened rear rim looked more faceted than the original and was rejected before promotion. Astra 6.3 was not available locally.

![Previous left side](../verification/road-grader-hood-control-left-20261226.png)
![Rounded left side](../verification/road-grader-hood-candidate-left-20261226.png)
![Previous right side](../verification/road-grader-hood-control-right-20261226.png)
![Rounded right side](../verification/road-grader-hood-candidate-right-20261226.png)
![Previous rear](../verification/road-grader-hood-control-rear-20261226.png)
![Rounded rear](../verification/road-grader-hood-candidate-rear-20261226.png)

## Verification and limits

The isolated comparison used exact `main` revision `1db75e05` and pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`. Matched AMD Linux OpenGL Compatibility front, left, right and rear views show a softer hood profile without a change to the work equipment or wheel layout. The 960×540 viewport retained **96 visible draw calls** and changed from 9,726 to 10,200 primitives (+474). The focused `road_grader_job`, `road_grader_steering`, `road_grader_coverage` and `road_grader_completion` checks passed in the isolated candidate with fresh XDG profiles. Whole-game frame-rate impact, Windows performance and a 99/100 likeness score remain unmeasured.
