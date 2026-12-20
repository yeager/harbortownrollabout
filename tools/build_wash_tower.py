"""Build the wash cabinet and locate the three spray origins on the nozzle rims."""
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    tower = import_assembly("wash_tower.pipe", "Shoe", 34, {f"Tip{i}": 1 for i in range(3)})
    tower.name = "Wash spray column"
    tower.data.name = "Triple nozzle side washer"
    # The three 12-sided outlet rims are the innermost points facing the lane.
    edge = max(v.co.x for v in tower.data.vertices)
    rims = sorted((v.co for v in tower.data.vertices if abs(v.co.x - edge) < .00001), key=lambda v: v.z)
    assert len(rims) == 36 and abs(edge - .210) < .0001
    for i in range(3):
        ring = rims[i*12:(i+1)*12]
        centre = sum(ring, Vector()) / len(ring)
        assert all(abs((v - centre).length - .024) < .0001 for v in ring)
        jet = bpy.data.objects.new(f"Jet{i}", None)
        bpy.context.collection.objects.link(jet)
        jet.empty_display_size = .035
        jet.parent = tower
        jet.location = centre
    save_assembly(tower, "WashTower", "wash_tower.glb")
