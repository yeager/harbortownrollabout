"""Build the hospital transfer doors from the Bob-Pipe assembly."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    openings = {side + part: 1 for side in ("Left", "Right") for part in ("Leaf", "Gasket", "Bead")}
    doors = import_assembly("hospital_transfer.pipe", "Frame", 16, openings, uv_angle=radians(50))
    doors.name = "Closed inner transfer doors"
    doors.data.name = "Hospital handover pair"
    assert abs(doors.dimensions.x - 2.14) < .001
    assert doors.dimensions.y < .30, "Pulls must clear the ambulance apron"
    save_assembly(doors, "HospitalTransfer", "hospital_transfer.glb")


if __name__ == "__main__":
    build()
