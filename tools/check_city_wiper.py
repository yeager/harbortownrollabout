"""Check parked blades against the rear windows in Blender sources and shipped GLBs."""
from pathlib import Path
import bpy

root = Path(__file__).resolve().parents[1]
def check(key, height, start, end, extension, sill=None):
    if extension == "blend":
        bpy.ops.wm.open_mainfile(filepath=str(root / f"source_blender/{key}.blend"))
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(root / f"vehicles/{key}.glb"))
    bpy.context.view_layer.update()
    glass = bpy.data.objects["Safety glazing"]
    trim = bpy.data.objects["Fittings"]
    # Model-local axes before the vehicle's half-turn. Start inside the blade
    # spine and measure its wiping edge against the outer pane at each station.
    compression = []
    for i in range(101):
        x = start + (end-start) * i / 100
        hit, pane, *_ = glass.ray_cast((x, -3, height), (0, 1, 0))
        assert hit
        hit, edge, *_ = trim.ray_cast((x, pane.y - .008, height), (0, 1, 0))
        assert hit
        compression.append(1000 * (edge.y - pane.y))
    if sill is not None:
        # Trace from the spindle to the blade clip, above the seal and pane.
        pivot = sill + .29 * (height - sill)
        clip = (end + .001) * .59
        for i in range(1, 51):
            x = clip * i / 50
            y = pivot + .039 * x / .086 if x <= .086 else (
                height - (height - pivot - .039) * (clip - x) / (clip - .086))
            hit, pane, *_ = glass.ray_cast((x, -3, y), (0, 1, 0))
            assert hit
            hit, arm, *_ = trim.ray_cast((x, -3, y), (0, 1, 0))
            assert hit and .018 < pane.y - arm.y < .14, (key, extension, x, y, pane, arm)
    print(key, extension, "blade compression in mm", min(compression), max(compression))
    assert min(compression) >= 0 and max(compression) < 1


for extension in ("blend", "glb"):
    check("fait_pinna", 1.10742, .077, .509, extension, .971)
    check("renaud_tindra", 1.30911845, .077, .509, extension, 1.148)
    check("toya_ylva", 1.37407292, .077, .509, extension, 1.261)
    check("dassa_dunge", 1.38271258, .077, .579, extension, 1.243)
