"""Build the hospital entrance planter from its Bob-Pipe source."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    planter = import_assembly("hospital_planter.pipe", "Wall", 11, {"Coping": 1, "Reveal": 1},
                              uv_angle=radians(50))
    planter.name = "Hospital planting bed"
    planter.data.name = "Hospital planter assembly"
    assert abs(planter.dimensions.y - 1.84) < .001
    assert planter.dimensions.x < .84, "Sedge must stay out of the entrance walk"
    save_assembly(planter, "HospitalPlanter", "hospital_planter.glb")


if __name__ == "__main__":
    build()
