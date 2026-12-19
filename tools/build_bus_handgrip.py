"""Export the bus strap once for all six overhead mounts."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    grip = import_assembly("bus_handgrip.pipe", "Loop", 4,
                           {"Collar": 1, "Loop": 1}, uv_angle=radians(50))
    grip.name = "Suspended handgrip"
    grip.data.name = "Rail clamp, pivot, loop and sleeve"
    assert .14 < grip.dimensions.x < .16 and .23 < grip.dimensions.z < .24
    save_assembly(grip, "BusHandgrip", "bus_handgrip.glb")


if __name__ == "__main__":
    build()
