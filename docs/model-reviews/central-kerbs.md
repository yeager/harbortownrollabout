# Central zebra approaches

The [Stockholm kerb reference](https://www.funka.com/projekt/myter-om-tillganglighet/finns-det-losningar/finns-det-losningar-som-passar-alla-manniskor--oavsett-funktionsformaga/) shows a lowered section for passage beside a raised edge. The game has level asphalt and paving at these crossings. The original separate kerb continued across each landing, 11 cm above both surfaces.

[Crossing comparison](../verification/central-kerbs.jpg) shows the original at left and the revised layout at right. The close views use the same seeded drive at step 900 and two poses. The lower row shows the opposite approach and the two boulevard crossings. A tree obscured the fourth overhead angle.

At the south crossing all four ankle centres were at 0.03 m. All four ground queries returned −0.02 m. Raising the rear feet would leave the separate kerb intersecting other walkers. The revised layout uses the edge paint spans for the kerb mesh and its collision boxes. The two boulevard crossings at x = ±12 and two side street crossings at z = ±6.35 each have two clear approaches. No changes to walking speed, animation, signal timing or route choice.

The provisional score is **55/100**. Shape 65, detail 55, color 65, material 55, reference likeness 60 and integration 70. The raised ends still have square profiles and uniform color. The landing lacks tactile paving and stone joints.

Godot NG 26443087b on AMD Linux passed city_perimeter headless and in Compatibility with llvmpipe. Physics rays cleared 24 approach samples and hit eight adjacent raised sections. The graphical run matched all twelve runtime box instances to collision bounds and verified 1,215 zebra paint samples. The capture-only scene disabled physics and was unsuitable for collision testing. No frame-rate change was measured.
