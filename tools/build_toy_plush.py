"""Build the shared window, tabletop and handheld bear from Bob-Pipe."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    bear = import_assembly("toy_plush.pipe", "Body", 35, {}, uv_angle=radians(50))
    bear.name = "Cinnamon bear"
    bear.data.name = "Seated plush bear"
    assert bear.dimensions.x < .85 and .96 < bear.dimensions.z < 1
    save_assembly(bear, "ToyPlush", "toy_plush.glb")


if __name__ == "__main__":
    build()
