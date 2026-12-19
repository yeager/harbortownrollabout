"""Build the two-sided bus stop. Godot supplies the localized text."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    flag = import_assembly("bus_flag.pipe", "Foot", 25, {})
    flag.name = "Bus stop flag"
    flag.data.name = "Double-sided stop and post"
    assert abs(flag.dimensions.z - 2.83) < .001
    save_assembly(flag, "BusFlag", "bus_flag.glb")
