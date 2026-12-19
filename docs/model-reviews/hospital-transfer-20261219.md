# Hospital patient handover doors · 19 December 2026

[Page 27 of KCC's Elite Doors brochure](https://thekccgroup.com/wp-content/uploads/2022/05/KCC-Group_Elite-Doors-brochure-2021_Email.pdf#page=27) shows yellow paired hospital doors with narrow vertical vision panels, protection plates and a separate overhead sign. The game uses a warm ochre finish, recessed blue-green panes, charcoal seals, metal glazing beads and curved tubular pulls on the steel plates. The panels are opaque to keep the sealed ward behind them out of view. The sign backing now reaches the wall while retaining the original translated text position.

## Build and verification

[Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) generates the entire [door assembly](../../tools/hospital_transfer.pipe). The sign remains a separate Godot object. Run with Bob on PATH from the project root.

```sh
bob eval --json --scene --out /tmp/transfer.glb tools/hospital_transfer.pipe
bob render --size 430x420 --spp 20 --out /tmp/transfer.png tools/hospital_transfer.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_hospital_transfer.py
```

All 16 solids have positive volume and form one connected assembly by surface contact. Bob verified an opening through each leaf, seal and glazing bead. The Blender mesh has 1,560 triangles and four material surfaces. Blender 5.3.1 game QA passed with no source warnings and no UV overlap. The only GLB reimport warning covers 1,286 duplicate vertices along split seams, with no loose vertices. Six random-colour and wireframe views were inspected. Disabling even offset in a second wireframe check confirmed that spikes in the default overlay came from its wire modifier.

Godot NG a1e61e917 in an isolated main archive passed the ambulance handover, doctor car and hospital helicopter scenarios. The new checks cover contact with the apron, alignment under the sign, clearance from the stop marking and blocked pedestrian access. X11 inspection covered the approach, a three-quarter view and the front at night. The existing handover interaction and ward collision remain unchanged. The doors are stationary and do not open during the mission.

![Paired doors at the ambulance handover point](../verification/hospital-transfer-20261219.png)
