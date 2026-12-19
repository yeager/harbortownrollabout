"""Convert the Bob 0.1.5 assembly into a single UV-mapped game mesh."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile

import bpy

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))
from build_environment import OUT, SOURCE, clear, export


def import_assembly(script, primary, count, holes, floor=0, uv_angle=None):
    clear()
    with tempfile.TemporaryDirectory() as work:
        raw = Path(work) / "assembly.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", raw, TOOLS / script
        ], text=True)
        parts = json.loads(result)["parts"]
        assert len(parts) == count
        for name, part in parts.items():
            assert part["watertight"] and part["components"] == 1, name
            assert not part["boundary_edges"] and not part["non_manifold_edges"], name
            assert part["genus"] == holes.get(name, 0), name
            assert part["volume"] > 0, name
        bpy.ops.import_scene.gltf(filepath=str(raw))

    assembly = bpy.data.objects[primary]
    bpy.context.view_layer.objects.active = assembly
    bpy.ops.object.select_by_type(type="MESH")
    # Bob writes one material record per part, even for identical finishes.
    finishes = {}
    for obj in bpy.context.selected_objects:
        finish = parts[obj.name]["material"]
        obj.active_material = finishes.setdefault(finish, obj.active_material)
    for obj in list(bpy.context.scene.objects):
        if obj.type != "MESH":
            bpy.data.objects.remove(obj, do_unlink=True)
    assert {obj.name for obj in bpy.context.selected_objects} == set(parts)
    bpy.ops.object.join()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=.000001)
    if floor:
        bpy.ops.transform.translate(value=(0, 0, -floor))
    options = {} if uv_angle is None else {"angle_limit": uv_angle}
    bpy.ops.uv.smart_project(island_margin=.003, **options)
    bpy.ops.object.mode_set(mode="OBJECT")
    return assembly


def save_assembly(assembly, root_name, filename):
    root = bpy.data.objects.new(root_name, None)
    bpy.context.collection.objects.link(root)
    assembly.parent = root
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE) / f"{root_name}.blend"))
    export(root, str(Path(OUT) / filename))
