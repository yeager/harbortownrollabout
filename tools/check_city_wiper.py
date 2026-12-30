"""Check the city hatchback's parked rear wiper in Blender and its exported GLB."""
from pathlib import Path
import bpy

root = Path(__file__).resolve().parents[1]
for extension in ("blend", "glb"):
    if extension == "blend":
        bpy.ops.wm.open_mainfile(filepath=str(root / "source_blender/fait_pinna.blend"))
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(root / "vehicles/fait_pinna.glb"))
    bpy.context.view_layer.update()
    glass = bpy.data.objects["Safety glazing"]
    trim = bpy.data.objects["Fittings"]
    # Model-local axes before the vehicle's half-turn. Start inside the blade
    # spine and measure its wiping edge against the outer pane at each station.
    compression = []
    for i in range(101):
        x = -.091 - .448 * i / 100
        hit, pane, *_ = glass.ray_cast((x, -2, 1.236), (0, 1, 0))
        assert hit
        hit, edge, *_ = trim.ray_cast((x, pane.y - .008, 1.236), (0, 1, 0))
        assert hit
        compression.append(1000 * (edge.y - pane.y))
    print(extension, "blade compression in mm", min(compression), max(compression))
    assert min(compression) >= 0 and max(compression) < 1
