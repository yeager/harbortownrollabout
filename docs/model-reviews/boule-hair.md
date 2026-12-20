# Boule player and thermos owner's hair

The first of the three boule players now has short silver hair and a two-point chevron moustache, making him easier to distinguish from the other players even with a winter hat. A [gray chevron moustache reference](https://beardstyle.net/black-men-mustache-styles/) informed the taper above the lip, and [short hairstyles for older men](https://www.hairtical.com/hairstyles-for-men-in-their-70s-18-classic-low-maintenance-cuts/) informed the close sides around the ears.

![Front, profile, winter hat and boule game views](boule-hair.webp)

## Model and rendering cost

With Bob 0.1.5, run `bob eval --scene --out hair.glb tools/boule_hair.bob` to rebuild the two closed source parts. The editable parts are also in `source_blender/BouleHair.blend` for Blender 5.3.1. Select both and join an export copy before OBJ export with −Z forward, Y up, and no materials. The game applies the hair color.

Blender Asset QA passed `Crop` (512 triangles) and `Chevron` (260) separately. Each has one closed island, consistent normals and no UV overlap. Ground-plane warnings are expected because the origin is at the face. Random-color and wire views were reviewed from four sides.

Pinned Godot NG `a1e61e917` on AMD/X11 reported one surface and 772 triangles at full detail, versus one surface and 4,608 triangles for the former `Hair.obj`. No nodes or collision shapes were added. FPS impact was not measured.

## Gameplay checks

Front and profile views show a clear mouth and visible ears after rounding the nape. The winter hat covers the crown. The wide view shows the player in the ring with a boule ball and returned thermos. `boule_rounds` and `foot_item_audio` passed with separate fresh absolute XDG profiles. Reusing an earlier profile changed the saved map key and thermos state, so those runs were not used as verification.
