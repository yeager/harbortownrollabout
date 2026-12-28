"""Generate the shared bus casing in a fresh background Blender session."""
from pathlib import Path
import json
import subprocess
import tempfile

import bpy

TOOLS = Path(__file__).resolve().parent


def build():
    with tempfile.TemporaryDirectory() as work:
        raw = Path(work) / "tyre.glb"
        report = json.loads(subprocess.check_output([
            "bob", "eval", "--full", "--out", raw, TOOLS / "city_bus_tyre.pipe"
        ], text=True))
        part = report["parts"]["Tyre"]
        assert part["watertight"] and part["components"] == 1 and part["tris"] <= 1280
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(raw))
    tyre = bpy.data.objects["Tyre"]
    bpy.context.view_layer.objects.active = tyre
    assert all(abs(a-b) < .0001 for a, b in zip(tyre.dimensions, (.92, .92, .21)))
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.003)
    bpy.ops.object.mode_set(mode="OBJECT")
    rubber = tyre.active_material
    rubber.name = "Tire rubber"
    shader = next(n for n in rubber.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = (.025, .032, .034, 1)
    shader.inputs["Metallic"].default_value = 0
    shader.inputs["Roughness"].default_value = .87
    bpy.ops.export_scene.gltf(filepath=str(TOOLS.parent / "vehicles/city_bus_tyre.glb"),
                              export_format="GLB", export_normals=True, export_texcoords=True)


if __name__ == "__main__":
    build()
