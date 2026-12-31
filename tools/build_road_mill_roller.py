"""Run from the project root in Blender background mode with Bob on PATH."""

import subprocess
import tempfile
from pathlib import Path

import bpy

bpy.ops.wm.read_factory_settings(use_empty=True)
with tempfile.TemporaryDirectory() as work:
    source = Path(work) / "roller.glb"
    subprocess.run(
        ["bob", "eval", "--strict", "tools/road_mill_roller.pipe", "--out", source],
        check=True,
    )
    bpy.ops.import_scene.gltf(filepath=str(source))

roller = bpy.data.objects["Roller"]
mesh = roller.data
# Linear RGB on the turned steel cap, recessed seal and dark rolling surface.
colors = mesh.color_attributes.new(name="Finish", type="FLOAT_COLOR", domain="POINT")
for vertex in mesh.vertices:
    x, y, z = vertex.co
    radius = (x*x + y*y) ** .5
    if radius < .036 and z > 0:
        rgb = (.31, .29, .24)
    elif radius < .051:
        rgb = (.012, .015, .018)
    elif z > .008:
        rgb = (.085, .098, .11)
    else:
        rgb = (.032, .039, .048)
    colors.data[vertex.index].color = (*rgb, 1.0)

# Supply separate UV islands for the rim, seal and cap.
bpy.context.view_layer.objects.active = roller
roller.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.012)
bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.export_scene.gltf(
    filepath=str(Path("environment/road_mill_roller.glb").resolve()),
    export_vertex_color="ACTIVE",
)
