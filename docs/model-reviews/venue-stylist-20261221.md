# Venue stylist, 21 December 2026

A high blonde bun and a wide sage tie give the stylist a distinct silhouette above the chair. A swept fringe, shorter curls and angled brows open up the face. The shape draws on [Insiderlyfe’s top knot with a scrunchie](https://www.insiderlyfe.com/hairstyles/21-adorable-summer-hairstyles-for-girls-that-will-rule-2025/). The face is fictional. The [existing shop](venue-20261220.md) and [pendants](venue-pendants-20261221.md) guided the colours and scale.

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_venue.py` with Blender 5.3.1 and Bob 0.1.5. Both revolved pieces in `tools/venue_topknot.bob` are closed solids. Lower tessellation on the nose, earrings and eyes keeps the stylist at 4,162 triangles, down 94, with the same seven materials. The facade uses 1,520 triangles, sign 596, stations 3,808 and each chair 528, totalling 11,142.

The editable source and reimported GLB passed Blender game QA. Seven source warnings and nine reimport warnings cover coincident vertices at component joins and export seams and hidden opposing faces in the stairs and under the chairs. These preserve separate closed parts and chair placement. Four-angle random-colour and wireframe checks included a thinner wire pass to inspect small features.

Pinned Godot NG 26443087b passed `tests/venue.gd`, including 64 approach points and both collision envelopes. X11 Compatibility captures on AMD show the high bun through the glazing. The tie, eyebrows and tools are clearest near the window. No FPS or Windows comparison was made.

![Street and window views by day and night](../verification/venue-stylist-20261221.jpg)
