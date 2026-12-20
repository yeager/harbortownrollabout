"""Build both public door frames around the game's transparent panes."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    openings = {name: 2 for name in ("Left", "Right", "LeftSeal", "RightSeal")}
    doors = import_assembly("hospital_entry.pipe", "Left", 20, openings)
    doors.name = "Public entrance doors"
    doors.data.name = "Glazed entrance hardware"
    assert abs(doors.dimensions.z - 2.462) < .001
    assert abs(doors.dimensions.x - 2.772) < .003
    save_assembly(doors, "HospitalEntry", "hospital_entry.glb")


if __name__ == "__main__":
    build()
