"""Build the shared villa door. Godot selects the paint and lit glazing."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    door = import_assembly("villa_door.pipe", "Leaf", 23, {})
    door.name = "Front door"
    door.data.name = "Glazed entrance with lever and cylinder"
    assert abs(door.dimensions.z - 2.05) < .001
    save_assembly(door, "VillaDoor", "villa_door.glb")
