"""Paint the Nordic cross on both sides of Bob's continuous cloth."""
from pathlib import Path
import sys
import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly

if __name__ == "__main__":
    cloth = import_assembly("midsummer_flag.pipe", "Cloth", 1, {})
    mesh = cloth.data
    assert len(mesh.polygons) == 128 and all(p.area > 0 for p in mesh.polygons)
    # Sample sRGB albedo instead of linear glTF vertex colours, which appear
    # too dark in the Compatibility renderer. Preserve the unwrapped islands.
    palette = bpy.data.images.new("FlagPalette", width=8, height=4, alpha=False)
    blue = (18/255, 100/255, 160/255, 1)
    yellow = (245/255, 198/255, 56/255, 1)
    palette.pixels[:] = (blue * 4 + yellow * 4) * 4
    palette.pack()
    uv = mesh.uv_layers.active.data
    for face in mesh.polygons:
        cross = .15 < face.center.x < .21 or .12 < face.center.z < .18
        for corner in face.loop_indices:
            uv[corner].uv.x = (.625 if cross else .125) + .25 * uv[corner].uv.x
    tree = cloth.active_material.node_tree
    paint = tree.nodes.new("ShaderNodeTexImage")
    paint.image = palette
    paint.interpolation = "Closest"
    paint.location = (-500, 300)
    tree.links.new(paint.outputs["Color"], tree.nodes.get("Principled BSDF").inputs["Base Color"])
    save_assembly(cloth, "MidsummerFlag", "midsummer_flag.glb")
