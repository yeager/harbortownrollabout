# Mobile vacuum waste truck

Open Sickla Udde and select **5** to replay the 2.4-second docking stroke. Drag to orbit and scroll to zoom. This district demonstration loads on first use and hides during walking and driving. It leaves the playable drain truck, garbage route, road IDs and saved games unchanged.

[Six district views](../verification/mobile-waste.jpg) show the four-axle arrangement from the supplied side and front photographs. The first supplied photograph informed the curved overhead pipe, corrugated sleeve and coupling. The [Envac collection vehicle photograph](https://www.mynewsdesk.com/se/envac/pressreleases/envac-scandinavia-ab-blir-ny-entreprenoer-i-stockholm-foer-insamling-av-hushaallsavfall-med-mobil-sopsug-980557) provided an additional comparison for the enclosed machinery. See the [district project](https://www.envacgroup.com/se/projekt/hammarby-sjostad/) for context. Street placement is illustrative. The side graphic depicts buildings connected to a collection main. It uses no copied artwork or branding.

Provisional 60/100. Shape 75, detail 70, color 75, material 60, reference likeness 65 and integration 65. The roof tube and three rear axles give the intended silhouette. The shared cab is shorter than the reference and the panels need more variation in finish. The intake moves vertically over a fixed socket. Side reach, driving and waste transfer are outside this model demonstration.

The pinned Linux Compatibility renderer used 421–443 total draw calls across the six district views on llvmpipe. These include the district and interface. The body, boom and moving shoe use separate cached geometry with LODs. No gameplay FPS improvement is claimed. The headless Sickla Udde menu test covered two visits, eight wheel centers, the 1.18 m stowed lip, the 0.10 m landing height, hiding and reuse. All six localization catalogs passed.

## Printed side panels

![Original on the left and revised on the right, with close views of the wrap and landed coupling](../verification/mobile-waste-wrap.jpg)

The supplied truck photographs show printed flat panels. The [pneumatic waste collection illustration](https://www.straitstimes.com/singapore/housing/first-smart-hdb-homes-in-punggol-to-go-for-as-low-as-28000) helped distinguish the building connections from the underground main. The new original drawing shows flow toward the street connection. Two outward-facing sheets share a mipmapped 512 × 264 texture. The steel frame projects 3.5 mm less than the printed surface. Enamel, alloy and rubber use separate roughness and normal responses. Native UVs avoid the visible bands that the first triplanar metal trial introduced on the sill.

The body went from 160 source parts to 110, seven surfaces to six and 2,832 triangles to 2,212. The shoe went from 896 triangles to 720. Its slip tube stays inside the adapter and corrugated hose at both ends of the stroke. The bottom faces of eight studs sit inside the seat flange. Only local copies omit these caps. The shared yard cylinders and 7,404-triangle roof assembly are unchanged.

On Linux Godot NG 26443087b, two headless series pinned to CPU 5 timed fresh body and boom assembly including LOD generation after clearing the mesh cache. After four warmup blocks, take six builds per block and compare median block medians across ABBA BAAB ABBA BAAB, then invert the order. Times fell from 16.01 to 14.41 ms and 15.56 to 13.81 ms. This affects first construction. Cached display restores skip that work.

On Radeon Compatibility at 960 × 760 five paired views of the exhibit saved two draw calls each and 968–1,160 submitted primitives including shadows. With four settling frames and eight timed frames per block, median times for the default, panel and front oblique views were 58.60 → 47.11, 44.47 → 57.67 and 46.33 → 58.33 ms under competing GPU load. These results do not establish a frame-rate improvement. Six additional llvmpipe views also saved two calls each. OpenCV comparisons of the shoe change alone at raised, halfway and seated positions gave maximum channel differences of 3, 2 and 0 out of 255. The district menu test passed twice, checking all eight wheels, the new surfaces and socket alignment within 0.1 mm.

Material and overall scores rise to 65/100. The shorter cab and vertical-only stroke still limit the comparison with the full-size truck.
