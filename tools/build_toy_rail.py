"""Build the wooden display train shared by the toy shop and shopping centre."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    windows = {"Cab": 1, "Body1": 3, "Body2": 3}
    train = import_assembly("toy_rail.pipe", "Engine", 55, windows, uv_angle=radians(50))
    train.name = "Wooden display railway"
    train.data.name = "Toy locomotive, coaches and track"
    assert abs(train.dimensions.x - 2.55) < .001
    assert abs(train.dimensions.y - .54) < .001
    save_assembly(train, "ToyRail", "toy_rail.glb")


if __name__ == "__main__":
    build()
