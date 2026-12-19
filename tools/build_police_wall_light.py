"""Cast housing for the station's three rear path lights."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    housing = import_assembly("police_wall_light.pipe", "Hood", 15,
                              {"Frame": 1}, uv_angle=radians(50))
    housing.name = "Rear light housing"
    housing.data.name = "Wall plate, cutoff hood, lens frame and side plugs"
    assert housing.dimensions.x < .42 and housing.dimensions.z < .25
    save_assembly(housing, "PoliceWallLight", "police_wall_light.glb")


if __name__ == "__main__":
    build()
