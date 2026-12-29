"""Run in Blender background mode. Build Bob step insert and unwrap each hard face."""
from pathlib import Path
import subprocess
import tempfile

import bpy

root = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
with tempfile.TemporaryDirectory() as work:
    mesh = Path(work) / "tread.glb"
    subprocess.run(["bob", "eval", "--strict", str(root / "tools/tipper_tread.pipe"),
                    "--out", str(mesh)], check=True)
    bpy.ops.import_scene.gltf(filepath=str(mesh))
obj = bpy.data.objects["Tread"]
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=0.00001)
bpy.ops.uv.smart_project(island_margin=0.003)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.export_scene.gltf(filepath=str(root / "vehicles/tipper_tread.glb"),
                          export_format="GLB", export_yup=True)
