# Utility and leisure vehicles

[Daylight views 36–41](../verification/north-fleet-0.jpg) and [42–45](../verification/north-fleet-1.jpg) show the original vehicles from two angles. Numbers identify road IDs. The photographs serve as visual comparisons, with equipment variants and viewpoint differences limiting precision.

| Road ID | Reference | Assessment |
| --- | --- | --- |
| 36 | [Ladder apparatus](<https://commons.wikimedia.org/wiki/File%3ABrandbil_sk_h%C3%A4vare.JPG>) | The lattice, basket and hydraulic struts read well. The reference shows a raised platform, so folded ladder clearance remains unverified. Flat scarlet turret and locker fronts. |
| 38 | [Paint carrier](<https://commons.wikimedia.org/wiki/File%3ADY-TMAL_cold_paint_road_marking_truck.jpg>) | The paint vessels and trailing applicator are clear. Missing perimeter boards, work rails and visible hose connections leave an empty deck. |
| 39 | [Sewer jetter](<https://commons.wikimedia.org/wiki/File%3ASewage_vacuum_jetting_truck_C_IMG_8679.JPG>) | Plausible tank bands and reel. The tank ends look flat and the immaculate white cylinder lacks the pipework and side protection visible in the photograph. |
| 41 | [Log carrier](<https://commons.wikimedia.org/wiki/File%3ALogging_truck.webp>) | The stakes and crane establish function. Logs are unusually uniform in colour and diameter. The high reference angle limits cab comparison. |
| 42 | [Folded pump](<https://commons.wikimedia.org/wiki/File%3ALKW_mit_Betonpumpe-zusammengefaltet.JPG>) | The deployed mechanism has four distinct sections. The folded stack is much more open than the reference and the cabinet initially lacked service panels. |
| 43 | [Compact sweeper](<https://commons.wikimedia.org/wiki/File%3ABucher_CityCat_2020_in_Moscow.JPG>) | The brush colours, hopper curve and tall glazing read clearly. Cab corners are square and the front brush linkages look thin. The capture includes local sweeper work outside this patch. |
| 44 | [Touring car](<https://commons.wikimedia.org/wiki/File%3A1913_Ford_Model_T_Touring.jpg>) | The brass surround, spoked wheels and green body match the period. Low sides, rectangular rear upholstery and a sparse folded top weaken the outline. Check the four signal mounts. |
| 45 | [Roadster](<https://commons.wikimedia.org/wiki/File%3ALamborghini_Aventador_LP_700-4_Roadster_%2854193820008%29.jpg>) | The orange finish and rear vents are recognisable. The high blunt nose, shallow windshield and little side sculpting lose the pronounced wedge and triangular intakes. |

## Concrete pump revision

The [folded assembly and safety strip](<https://commons.wikimedia.org/wiki/File%3ASany_concrete_pump_trucks1.jpg>) informed the treatment of the deck equipment. The [revised vehicle](../verification/pump-service.jpg) has rounded cabinet edges, latches, vents and reflective bands. Two saddles and bands per pipe follow the separate hinges. The cabinet, inlet and pipe fittings group by material within each rigid section. The inlet alone went from 16 individual surfaces to two. This is a structural saving. Frame rate remains unmeasured.

The original provisional 40 for material response rises to 50. The open zigzag, simple hopper and lack of visible flexible hoses remain. The full gallery still needs night and moving views.

Pinned Linux headless checks passed the pump and timber sequence with the default Swedish locale and with the English language flag. Both runs reported 301 concrete flow frames and completed the log delivery. The gallery drive checked 77 road vehicles and three special launches.

## Timber load

[Before and after](../verification/timber-load-20261228.jpg) from the cab quarter, side, crane and rear cut faces. The [logging truck reference](https://commons.wikimedia.org/wiki/File:Logging_truck.webp) informs the parallel stack and stakes. The goal is natural variation in diameter, bark and pith position. The chosen sizes are game dimensions. Material response rises from 45 to 50. The longitudinal grain and annual rings are still too regular, with no broken bark or knots.

The previous lower row penetrated the steel bunks by 80–104 mm. The new 394–502 mm diameter logs use tangent circular sections. After assisted loading, tests/assisted_work_jobs.gd checks each lower log against the actual bunk height and each upper log against both supporting logs within 1 mm. This checks nominal cylinders, excluding small differences from the 24-sided approximation. The crane collected, secured and delivered the log. The seven independent pivots remain intact. Shading the existing caps eliminates fourteen secondary cylinders.

An initial shader using angular coordinates throughout looked striped and took longer in three separate process comparisons. The revised shader uses side UVs and limits the angle calculation to the ends. For the final comparison one paused city alternated the original and revised assemblies in ABBA BAAB order. Linux Godot NG 26443087b, Compatibility, eight llvmpipe workers, 900 × 720, three settling frames then eight measured frames per block. Each mean covers 32 frames per assembly. Draws include the city and shadow passes.

| View | Original draws | Original ms/frame | Revised draws | Revised ms/frame |
| --- | ---: | ---: | ---: | ---: |
| Cab quarter | 1709 | 52.69 | 1681 | 51.05 |
| Side | 1647 | 42.38 | 1632 | 42.82 |
| Crane | 1250 | 42.19 | 1236 | 42.04 |
| Cut ends | 2826 | 55.29 | 2802 | 55.02 |

Draw counts fell in every view. Timing was mixed, including a small side-view regression. These samples do not establish an overall gameplay or Windows speedup.
