"""Build the mobile crane's reusable stabilizer foot."""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import bpy, clear_scene, material, profile_loft

ROOT = Path(__file__).resolve().parents[1]
SEGMENTS = 48


def ring(radius, height, rib_height=0.0):
    points = []
    for segment in range(SEGMENTS):
        angle = math.tau * segment / SEGMENTS
        rib = max(0.0, math.cos(8 * angle)) ** 4
        points.append((radius * math.cos(angle), radius * math.sin(angle),
                       height + rib_height * rib))
    return points


def build():
    clear_scene()
    rings = [
        ring(.218, 0), ring(.232, .012), ring(.232, .039),
        ring(.219, .053), ring(.189, .058, .012),
        ring(.141, .070, .023), ring(.113, .096), ring(.101, .110),
    ]
    steel = material("Satin cast steel", (.22, .25, .26), .52, .66)
    foot = profile_loft("Cast stabilizer foot", rings, steel, None, unwrap=True)
    foot.data.update()
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender/CraneFoot.blend"))
    bpy.ops.export_scene.gltf(
        filepath=str(ROOT / "environment/crane_foot.glb"),
        export_format="GLB",
    )


if __name__ == "__main__":
    build()
