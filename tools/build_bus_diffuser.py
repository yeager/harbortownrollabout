"""Build the shared twin outlet panel for the saloon ceiling."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    panel = import_assembly("bus_diffuser.pipe", "Plate", 15,
                            {"FrontRim": 1, "RearRim": 1}, uv_angle=radians(50))
    panel.name = "Twin air outlet"
    panel.data.name = "Saloon diffuser panel"
    assert panel.dimensions.x < .12 and panel.dimensions.y < .24
    save_assembly(panel, "BusDiffuser", "bus_diffuser.glb")


if __name__ == "__main__":
    build()
