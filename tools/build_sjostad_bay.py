"""Rebuild the recessed Sjöstad window bay with Bob and Blender."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import bpy


ROOT = Path(__file__).resolve().parents[1]


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with TemporaryDirectory() as work:
        source = Path(work) / "bay.obj"
        subprocess.run(["bob", "eval", "--out", str(source),
                        str(ROOT / "tools/sjostad_bay.pipe")], check=True)
        bpy.ops.wm.obj_import(filepath=str(source), forward_axis="Y", up_axis="Z")
    bay = bpy.context.object
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    assert bay.name == "Bay" and len(bay.data.vertices) == 16
    assert all(abs(a - b) < .001 for a, b in zip(bay.dimensions, (.54, 2.74, 2.7)))
    bay.data.materials.append(bpy.data.materials.new("Stucco"))
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")
    assert len(bay.data.polygons) == 28
    bpy.ops.wm.obj_export(filepath=str(ROOT / "environment/sjostad_bay.obj"),
                          export_materials=False)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender/SjostadBay.blend"))


if __name__ == "__main__":
    build()
