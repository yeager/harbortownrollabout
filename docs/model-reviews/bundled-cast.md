# Fitted cast in the game pack

The export plugin reads an explicit list of eight player files and ten quay files. It ships the reduced heads, walking outfits, jacket masks and rendered portrait icons for Axel and Alma, plus two mesh levels for each of four neighbours and Lotten’s deckhand. The player models and icons were approved for distribution. Original photos, source downloads, account details and private project links remain outside this package.

## Fit and references

The [portrait reduction study](portrait-reduction-20261227.md) records the source comparison and the [quay study](quay-tripo-standing.md) records the standing poses, gait and greeting checks. The user-supplied player portraits guide face shape, hair, cap and glasses. The [crewneck reference](https://ascolour.com/mens-relax-crew-5160/) shows the ribbed opening and shoulder line. No web image is used as a texture.

The walking fit anchors each head at the crown. The game retains the existing seated body and arm controls for the helm, road vehicles and machinery. The hidden walking rig still drives the dressed body. Legacy hats and scarves attached to the original walking jacket do not appear on the fitted outfit. Check seasonal clothing separately before raising the integration scores.

## Verification

- An isolated Linux debug export from the Git index passed the pack path and digest check. All 18 fitted files were present. The editor and templates used NG 26443087b.
- Fresh data directories exercised both icons at 320 × 320, head and outfit changes, cached bodies, jacket colour reset, gait, the moped, motorcycle, doctor’s vehicle and combine. The ladder truck passed the gallery driving test. The motorboat sunshade cleared the fitted heads by 0.252 m for Axel and 0.375 m for Alma. Both police boat helm checks passed.
- Ferry cabin and warehouse loading scenarios changed character twice while the walking meshes were masked. Both kept the new meshes out of view. Ferry tests covered both crossings and eight passenger resume cases. The quay route check recorded three, three and four reversals with at least 0.80 m centre separation.
- Graphical review used a clean pack with the Linux Radeon Compatibility renderer on NG e6772c032 at 960 × 760. No player override directory was populated. Source and pack checks are separate from release qualification. No Windows, macOS or frame-rate result is inferred.

## Walking collar check

The gait is created on the first step, so the walker is identified directly when fitting the head. Axel uses a uniform scale of 0.374 when walking and 0.34 when seated. Alma uses 0.367 and 0.35 respectively. The crown reference stays at 1.794 local units. The standing height settings remain 1.75 m and 1.65 m.

In matched Axel close-ups, the strongest vertical colour transition across columns 497–503 between rows 530 and 590 moved from row 536 to 571. The collar stayed at row 624. The visible gap decreased from 88 to 53 pixels. This measures the projection at one camera angle. A full-body view, side view and three-quarter view confirmed contact with the collar. The straight neck edge still shows in profile. Alma's braids meet the jacket but the lower neck seam is still visible. Both walkers retain provisional 65/100 scores because the material transitions need work.
