"""Assign shared finishes and export the Bob platform display."""
from pathlib import Path
import bpy

here = Path(__file__).resolve().parent
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(here / "information-raw.glb"))
for obj in list(bpy.context.scene.objects):
    if obj.type in {"LIGHT", "CAMERA"}:
        bpy.data.objects.remove(obj, do_unlink=True)


def finish(name, color, metallic=0.0, emission=None):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = next(node for node in mat.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = 0.6
    if emission:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = 0.55
    return mat

frame = finish("Traffic grey steel", (0.25, 0.31, 0.33), 0.45)
screen = finish("Dark glass face", (0.015, 0.024, 0.029), 0.1)
seal = finish("Display weather gasket", (0.012, 0.018, 0.020), 0.0)
amber = finish("Amber route strokes", (0.9, 0.51, 0.15), emission=(1.0, 0.42, 0.06))
for obj in bpy.context.scene.objects:
    if obj.type != "MESH":
        continue
    obj.data.materials.clear()
    obj.data.materials.append(screen if obj.name.startswith("Screen") else seal if obj.name.endswith("Seal") else amber if obj.name.startswith(("LeftRoute", "RightRoute", "UpperLine", "LowerLine")) else frame)
for group in (("Housing", "Mount", "DripLip"), ("TopSeal", "BottomSeal", "LeftSeal", "RightSeal"), ("LeftRoute", "RightRoute", "UpperLine", "LowerLine")):
    parts = [obj for obj in bpy.context.scene.objects if obj.type == "MESH" and obj.name in group]
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(here / "information.blend"))
bpy.ops.export_scene.gltf(filepath=str(here / "../../environment/tram_platform_information.glb"), export_format="GLB", export_apply=True)
