"""Convert the Bob 0.1.5 intercom assembly into a single UV-mapped game mesh."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile

import bpy

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))
from build_environment import OUT, SOURCE, clear, export


def build():
    clear()
    with tempfile.TemporaryDirectory() as work:
        raw = Path(work) / "post.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", raw, TOOLS / "dax_intercom.pipe"
        ], text=True)
        parts = json.loads(result)["parts"]
        assert len(parts) == 13 and parts["Grille"]["genus"] == 6
        for name, part in parts.items():
            assert part["watertight"] and part["components"] == 1, name
            assert not part["boundary_edges"] and not part["non_manifold_edges"], name
            assert part["volume"] > 0, name
        bpy.ops.import_scene.gltf(filepath=str(raw))

    post = bpy.data.objects["Post"]
    bpy.context.view_layer.objects.active = post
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
    post.name = "Dax order post"
    post.data.name = "Dax intercom assembly"
    assert abs(post.dimensions.z - 1.833) < .001
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=.000001)
    bpy.ops.transform.translate(value=(0, 0, -.007))
    bpy.ops.uv.smart_project(island_margin=.003)
    bpy.ops.object.mode_set(mode="OBJECT")
    root = bpy.data.objects.new("DaxIntercom", None)
    bpy.context.collection.objects.link(root)
    post.parent = root
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE) / "DaxIntercom.blend"))
    export(root, str(Path(OUT) / "dax_intercom.glb"))


if __name__ == "__main__":
    build()
