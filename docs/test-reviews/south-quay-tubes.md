# Straight fittings at the south quay

Base e2d91ac7. The [east marina](marina-deck-fittings.md) removed four intermediate rings from the canopy supports at assembly time. Form all straight, constant-radius tubes made by `_add_moored_round_fitting` with zero intermediate rings at creation. Both caps, radial segments, normals, texture endpoints and side edges remain. A ten-sided fitting uses 40 triangles instead of 120. The shared helper also supplies hinges, fasteners, vehicle controls and building hardware. The test in `tests/south_quay.gd` checks the actual meshes of the 20 passenger guardrails, including their 21 mm radius.

## Visual review

The [Stockholm sightseeing launch](https://www.jtgtravel.com/stockholm-pass-save-up-to-50-includes-vasa-museum-ticket/) illustrates low freeboard, long glazing and a sheltered passenger space. The game has a readable saloon, benches, life rings and twin guardrails. Its thick flat roof edge and opaque looking window reflections lose the lighter framing and visible cabin depth of the photograph. The [15 m Tomay mooring boat](https://www.tomay.com.tr/detail/11/15m-15-dbp-mooring-boat) shows the relationship between the working deck, wheelhouse, winch and rubbing protection. The game's winch and hanging fenders read well, but the slab sides and straight cabin corners look too sharp. Both boats lack the distinct highlights and joined curves of [polished marine rails](https://www.umtmarine.com/equipment/railings/). These are class comparisons. The [provisional scores](../Modellbetyg.md) cover the visible exteriors. The topology change earns no extra visual points.

## Fixed views

Linux AMD Raphael, Godot NG 26443087b Compatibility, isolated profiles, 960 × 760, VSync and adaptive resolution off. Freeze the city after start, seed 74, traffic colour offset zero, hide HUD, clear wakes, wave time 18.5 s, update moorings at zero delta. Use the game camera with 52° vertical FOV, near 0.015 m, far 60 m. Aim at P (51, 0.7, 92) or W (84, 0.6, 66). Offsets are relative to the aim. Settle 18 frames then record 96 wall intervals between post-draw signals. Launch original, revised, revised, original. Both pairs below show original → revised mean milliseconds. OpenCV counts pixels differing by more than ten in any channel in each final PNG pair.

| Aim | Camera offset | Draws | Primitives | First | Reverse | Pixels |
|---|---|---:|---:|---:|---:|---:|
| P | 17, 7, −12 | 827 | 91230 → 64574 | 3.631 → 3.400 | 3.565 → 3.333 | 4 |
| W | −14, 6, 9 | 2354 | 530644 → 485940 | 6.361 → 6.013 | 6.174 → 5.464 | 10 |
| P minus 7.3 m in Z | 3.2, 1.3, −1.7 | 377 | 43202 → 31282 | 4.788 → 4.328 | 4.760 → 4.360 | 2 |
| W plus 4 m in Z | −3.6, 1.4, 1.8 | 1786 | 772130 → 743842 | 7.478 → 7.414 | 7.497 → 6.535 | 4 |
| P night | 9, 4, 8 | 838 | 144476 → 127260 | 5.435 → 5.392 | 5.483 → 5.007 | 0 |
| W night | −9, 4, −9 | 1724 | 446490 → 399722 | 8.725 → 9.575 | 8.762 → 8.727 | 6 |

Draw counts stayed fixed. The four daylight views together went from 179.7 to 189.1 FPS and 181.9 to 203.1 FPS. Including night gave 164.8 → 166.1 and 165.6 → 179.5 FPS. The first revised W night run included a 73.624 ms frame. Its median went from 8.732 to 8.681 ms. All frames count toward throughput.

## Moving views

Use the first P view and last W view. Rotate each offset around world Y by 0.42 radians times the sine of one cycle. Refresh the camera guard every frame. Run revised, original, original, revised with 35 warm frames then one 360-frame orbit per view. The camera moves while game simulation stays frozen.

| View | Original → revised total primitives | First pair ms | Reverse pair ms | Final pixels over ten |
|---|---:|---:|---:|---:|
| P | 48244244 → 38648084 | 3.927 → 4.010 | 3.601 → 4.044 | 3 |
| W night | 158172634 → 142481642 | 8.680 → 9.348 | 9.212 → 9.171 | 4 |

The passenger orbit slowed in both separate process comparisons. The workboat results changed sign. To isolate the vessel geometry from differences between launches, alternate the ring count on the 363 zero-ring cylinders under the two berth roots within the same process. Other city geometry remains revised. Use 32 settling frames and 180 measured frames per cycle in original, revised, revised, original, revised, original, original, revised order, then invert the order in a fresh launch.

| View | First median ms | Inverted median ms | First FPS | Inverted FPS |
|---|---:|---:|---:|---:|
| P | 3.721 → 3.616 | 3.719 → 3.699 | 254.3 → 271.3 | 260.8 → 252.6 |
| W night | 8.794 → 8.740 | 8.777 → 8.740 | 110.2 → 114.3 | 113.0 → 110.5 |

The interleaved comparison is a vessel-only sensitivity check. Its primitive totals differ from the full before and after runs. The first captured pair in each launch differed by two pixels over ten for P and five for W night. Median times fell slightly in both orders, while throughput changed sign. Retain the simpler geometry for the smaller primitive counts and repeatable fixed daylight improvement. Moving-camera throughput remains inconclusive, with a possible passenger orbit regression. These results do not establish normal gameplay or Windows FPS.

The south quay, boat wakes, vacuum tank saddles, ladder lockers, ambulance fittings and steering rake scenarios passed. The graphical comparisons cover the two berths only.

## Wheelhouse roofs

[Before and after, original on the left](../verification/south-quay-roofs.jpg). The [Stockholm canal boat](https://www.headout.com/sightseeing-cruises/stockholm-royal-bridges-and-cana-boat-tour-with-audio-guide-e-40139/) has a light, thin roof edge above the glazing. The [Damen harbour tug](https://www.damen.com/vessels/tugs/stan-tugs) has a green working surface inside a pale rim. Adapted those cues to the existing cabins with 240 mm corner radii, a rolled edge and a narrow lower stripe. Both roofs use the game's paint, normal and roughness textures.

Compared base 38e9f504 with two passes at the same camera settings as the fixed views above. Added close views at P + (0, 1, −5.5) from offset (2.4, 1.8, −1.7) and W + (0, 1, −0.5) from (−3.2, 1.5, −2.1). Also checked P from (0, 4, −17) and W from (−4, 1.8, 11) in time mode 2. OpenCV differences showed that the first pale paint lost surface detail in direct light. At the passenger close view, 14,681 pixels in the rectangle x 275–639 and y 190–330 exceeded 250 on all RGB channels. Darker paint with explicit UVs reduced this to zero. The mast shadows remain visible.

Each roof retains one surface and goes from 12 to 320 triangles. The eight day and night views retained the same draw counts. The two extra views had small differences in whole-scene counts. The 32-frame samples after 18 warm frames varied in both directions. No speed gain is claimed. The south quay scenario checks roof bounds, normals, tangents and materials. Bob 1.3.1 inspected OBJ exports from the running game. Each roof had 162 welded positions with no boundary or non-manifold edges. Width stays 3.16 m, thickness 0.19 m, and lengths 12.89 and 5.45 m. The mast mounting plane remains at local height 2.975 m.

The passenger boat rises from 60 to 65 for its revised profile and paint. The workboat also gains in shape and material but stays at 60 overall because its square cabin still departs from the reference. Glazing and rails need further review on both vessels.
