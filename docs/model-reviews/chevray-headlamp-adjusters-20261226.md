# Chevray headlamp retaining screws

The existing rectangular sealed-beam lamps had a retaining rim and recessed bucket, but no visible fasteners. The new source model adds four slotted screw heads around each lamp. Both lamps share one screw-head mesh and one slot mesh, limiting the added draw surfaces to two when visible. The stable vehicle identity and collision model are unchanged.

## Reference

The [H6054 product specification and photograph](https://assets.1000bulbs.com/pdf/IND-H6054.pdf#page=1) show the rectangular glass lamp and metal surround. The existing [G-series bezel reference](https://www.lmctruck.com/grilles/stock/vn-gm-1985-95-headlight-bezels) informs the lamp placement. These sources guide the general retaining hardware, not an exact screw position for this fictional vehicle.

## Verification

Blender 5.3.1 rebuilt `source_blender/chevray_g20.blend` and `vehicles/chevray_g20.glb` from `tools/build_retro_van.py`. The pinned Godot NG build `26443087b` reimported the GLB and confirmed one shared screw-head mesh and one shared slot mesh spanning both lamps. A close-up Compatibility render on the AMD host shows the fasteners clear of the glass and outer edges: [review image](../verification/chevray-headlamp-adjusters-20261226.png). The render and focused import checks exited successfully. The broad `vehicle_gallery_drive.gd` test stopped at an existing Work vehicles category scrolling assertion before reaching vehicle driving; this change has no full-gallery acceptance. Frame-time impact has not been measured.

The lamp glass, reflector optics and grille still need further refinement toward the 99/100 target. No new rating is claimed.
