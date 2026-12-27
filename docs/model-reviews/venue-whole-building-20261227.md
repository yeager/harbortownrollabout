# Venue whole-building review, 27 December 2026

This is a provisional review of the **placed building** on current main `e755d412`, not a new model. The owner's original night photograph was viewed privately and is not included here. Independent architectural context comes from the [Manchester City Council shopfront and signage guide, page 34](https://www.manchester.gov.uk/__data/assets/file/0021/125175/shopfront_and_signage_design_guide.pdf#page=34), which shows how large glazing, dark framing, timber-coloured panels and signage relate to the whole street frontage. That guide is a design reference, not a photograph of Venue. Earlier [Venue construction notes](venue-20261220.md) and [timber review](venue-timber-20261221.md) describe the asset and finish.

## Current-city visual evidence

The paired captures use the same positions and camera aim in daytime and fixed night mode: front near/far, rear near/far and stair side near/far. They are from the actual playable city in Godot NG `26443087b`, AMD OpenGL Compatibility at 1280 × 800. Each left image is day; each right image is night. The order is front near, front far, rear near, rear far, side near, side far. These captures are game imagery and contain none of the owner's photograph. Seasonal variants remain unreviewed.

![Venue in the current city from six paired day and night viewpoints](../verification/venue-whole-building-20261227.jpg)

The double-height glazed corner, narrow dark mullions, vertical sign, dark horizontal timber and stair are recognizable from the owner's reference. From the front at near range, the styling chairs and blonde worker are visible. At street distance the sign remains legible, but the salon occupies a small isolated pavilion in an open green lot. The owner's photograph shows a lower commercial volume joined to a much larger urban building mass and a hard paved forecourt. The detached massing, broad lawn, simplified neighboring buildings and exposed back wall therefore limit **whole-building likeness**. The rear is an unarticulated timber box; night lighting reveals the interior but gives less of the original warm storefront glow. The side stair and bright plinth are visible, although the stair's solid parapet looks heavy from the street side. No obvious clipping or floating foundation was seen in these twelve views.

## Provisional six-axis score

| Axis | Score | Basis |
| --- | ---: | --- |
| Silhouette and proportions (S) | 65 | Recognizable compact glass salon, but detached pavilion rather than the photographed integrated street frontage. |
| Modeled detail (D) | 62 | Mullions, sign, stair, chairs and worker read well near camera; back and roof are plain at equal distance. |
| Color (C) | 70 | Dark timber, pale plinth and white sign follow the reference; overall surrounding palette differs strongly. |
| Material response (M) | 55 | Day/night timber variation and transparent glazing are visible; glass and interior lighting remain stylized, and the rear finish is very uniform. No roughness/normal-map close review was completed. |
| Likeness (L) | 50 | Distinctive front cues survive, but the whole building's context and massing depart substantially from the private owner photograph. |
| In-game integration (I) | 70 | Placed beside Petal Power with street path, lit interior and tested exterior solids; broad empty apron and simplified rear lessen site fit. |

**Provisional overall: 50/100** (lowest axis, per [scorecard rubric](../Modellbetyg.md)). Gap to 99: 49 points. These are conservative visual judgments rather than measured geometric similarity; they should be revisited after whole-building geometry and surroundings change. The independent public guide supports storefront design assessment, while exact Venue likeness was judged against the private owner reference without reproducing it.

## Functional and technical checks

`tests/venue.gd` passed on pinned Godot NG `26443087b`: sign, corner glazing, stylist, two stations, two solid envelopes and 64 exterior approach points. `tests/city_infill_access.gd` passed: 39 existing destinations retained 2 m clearance, with 29 paths and four young trees accounted for. These checks cover path clearance and collision at sampled points; they do not prove every possible pedestrian route or night exposure setting. No frame-rate change, Windows result or new asset is claimed.
