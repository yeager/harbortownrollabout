# Vehicle menu photography

The menu uses 105 pictures from the playable city. The first 66 road vehicles and three activities share the existing atlas. Twenty newer road vehicles use individual 256 × 128 pictures. Sixteen workplaces retain their 512 × 256 pictures. A local installation with fitted bodies replaces the applicable cards with 34 separate street views. These private pictures stay outside the repository.

## Reproducing the pictures

Use the pinned Godot NG build with a graphical display, fresh XDG paths and an empty HARBORTOWN_VEHICLE_BODIES. Render the road and activity sets at 960 × 760. The camera angles are randomized once per subject. Fixed seeds make partial retakes repeatable and avoid any capture cost while browsing the menu.

1. Run tools/capture_menu_locations.gd with MENU_CAPTURE_OUT pointing at a staging directory. Set MENU_CAPTURE_ONLY to a comma-separated list of road IDs for retakes. The [road log](../menu-road-portraits.csv) records the 86 street positions and camera positions in metres. Car height follows the surface. The framing calculation projects mesh bounds into the central 2:1 crop and includes exposed riders.
2. Run tools/capture_menu_extras.gd with MENU_EXTRA_CAPTURE_OUT set. Keep the excavator at the building site, tram on its rails and motorboat at the dock.
3. Pass the two directories as MENU_ROAD_CAPTURE_DIR and MENU_EXTRA_CAPTURE_DIR to tools/build_menu_gallery_atlas.gd. Set MENU_ATLAS_OUT to a staging PNG. Inspect the atlas and separate road thumbnails before replacing the corresponding files in vehicles.
4. Run tools/capture_workplace_gallery.gd at 1280 × 640 with WORKPLACE_CAPTURE_OUT set. Optional WORKPLACE_CAPTURE_KEYS limits the run to selected site IDs. Check the full images and copy only the small pictures to vehicles/menu_sites.

## Checks

Godot NG 26443087b on Linux rendered the portraits in Compatibility mode with llvmpipe. This was a visual check. The initial GPU capture stalled. Review rejected blocked sightlines, clipped riders and vehicles on tram tracks. Retakes included the articulated vehicles and both ends of the tram. The final set had 139 distinct pictures including local variants. All 69 atlas regions matched their staged PNGs, as did the 20 individual road thumbnails.

The gallery drive exercised all 86 road IDs, the three extra launches and a separate run with 34 local choices. The menu layout test and both police gallery locale scenarios passed. The two colour probes now sample the motorcycle fairing and the armoured vehicle's door and roadside verge at their new positions.

A graphical pass through all 11 vehicle categories found 105 distinct menu entries with nonempty pictures. The local menu was checked with the fitted variants enabled.
