# Venue window pendants, 21 December 2026

The [original salon review](venue-20261220.md) documents the owner's photograph and the existing double-height glazing. The new fixtures are an interior interpretation. The brass cap and opal finish take cues from the [Evora glass shade](https://theonlinelightingstore.co.uk/evora-brushed-aged-brass-with-opal-ribbed-glass-shade-wall-light/?setCurrencyId=1) and the [Atwood pendant](https://schoolhouse.com/products/atwood-pendant-1).

Run `blender -b --factory-startup --python-exit-code 1 -P tools/build_venue.py` with Blender 5.3.1 and Bob 0.1.5. Each stepped shade and socket uses two closed revolved solids from `tools/venue_pendant.bob`. The cord extends into the socket. All three fittings share the existing station mesh and its brass and opal finishes. Lighting remains emissive and static.

Blender game QA passed for the source and GLB reimport. The station mesh has 3,808 triangles, the facade 1,520, the sign 596, the stylist 4,256 and each chair 528. Total 11,236, up 1,128. Seven source warnings and nine reimport warnings cover coincident vertices at component joins and export seams, plus hidden opposing faces in the stairs and under the chairs. The closed components remain independently editable. No floating parts or coplanar surface conflicts were reported. Four-angle random-colour and wireframe checks included the station in isolation with thinner wire lines because the opaque inspection view hides it behind the glazing.

Godot NG 26443087b passed `tests/venue.gd` including both solids and 64 exterior approach points. The AMD X11 Compatibility views below show the actual city. Window posts can still occlude lamps from oblique angles. No performance measurement was made.

![Street views by day and night, with pendant detail](../verification/venue-pendants-20261221.jpg)
