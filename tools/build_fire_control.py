"""Build the three-way control for the fire station bay piers."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    panel = import_assembly("fire_control.pipe", "Box", 20, {}, uv_angle=radians(50))
    panel.name = "Bay switch housing"
    panel.data.name = "Three-button control and conduit"
    assert panel.dimensions.x < .19 and panel.dimensions.y < .12
    save_assembly(panel, "FireControl", "fire_control.glb")


if __name__ == "__main__":
    build()
