# Current vehicle-menu atlas audit

The committed menu loads `vehicles/menu_gallery_atlas.png` through `scripts/main.gd`; the standalone `vehicles/*thumbnail.png` files are legacy/fallback art, not the current gallery source. The atlas generator `tools/build_menu_gallery_atlas.gd` lists 66 road vehicles and three extra entries.

I inspected all 69 committed atlas tiles at their 256×128 source resolution. The 66 road entries are posed on marked roads; the excavator is at a work site, the tram on its tracks, and the motorboat on water. No obvious floating vehicle, head through a roof, or framing defect was visible at menu resolution. This audit does not prove that every pose is physically correct at full scene resolution; it found no specific tile that justified recapture. No product art changed.
