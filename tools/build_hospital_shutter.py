"""Build the raised ambulance door and its curved tracks in hospital coordinates."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    door = import_assembly("hospital_shutter.pipe", "Left", 95, {})
    door.name = "Raised ambulance shutter"
    door.data.name = "Sectional door and guides"
    assert abs(door.dimensions.x - 7.994) < .001
    assert abs(door.dimensions.z - 4.127) < .001
    save_assembly(door, "HospitalShutter", "hospital_shutter.glb")


if __name__ == "__main__":
    build()
