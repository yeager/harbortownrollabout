"""Rebuild Atlasgården's stone balcony and ironwork with Bob and Blender."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import bpy

ROOT = Path(__file__).resolve().parents[1]


def ironwork():
    # Mitred returns and paired uprights divide the front into three panels.
    posts = [(i * .19, -1.07) for i in range(-5, 6)]
    for side in (-1, 1):
        posts.extend((side * 1.20, -.10 - i * .18) for i in range(5))
        posts.append((side * 1.075, -.945))
        posts.append((side * .445, -1.07))
    for x, y in posts:
        yield f"box(.038,.038,.99,at=({x:.3f},{y:.3f},.655))"


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for name, material in (("Slab", "Stone"), ("Rail", "Iron")):
        with TemporaryDirectory() as work:
            source = Path(work) / "balcony.obj"
            recipe = source.with_suffix(".pipe")
            shape = "_slab" if name == "Slab" else "_top + " + " + ".join(ironwork())
            recipe.write_text((ROOT / "tools/atlas_balcony.pipe").read_text()
                              + f"\n{name} = {shape}\n")
            subprocess.run(["bob", "eval", "--out", str(source), str(recipe)], check=True)
            bpy.ops.wm.obj_import(filepath=str(source), forward_axis="Y", up_axis="Z")
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        bpy.ops.object.select_all(action="DESELECT")
        part = bpy.data.objects[name]
        bpy.context.view_layer.objects.active = part
        part.select_set(True)
        part.data.materials.append(bpy.data.materials.new(material))
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.dissolve_limited(angle_limit=.0001)
        bpy.ops.mesh.quads_convert_to_tris()
        bpy.ops.uv.smart_project(island_margin=.02)
        bpy.ops.object.mode_set(mode="OBJECT")
        bpy.ops.wm.obj_export(filepath=str(ROOT / f"environment/atlas_{name.lower()}.obj"),
                              export_selected_objects=True, export_materials=False)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender/AtlasBalcony.blend"))


if __name__ == "__main__":
    build()
