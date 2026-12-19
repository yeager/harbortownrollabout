"""Build the stationary case. Godot animates both sets of hands."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    clock = import_assembly("tram_clock.pipe", "Foot", 23, {"Shell": 1})
    clock.name = "Station clock case"
    clock.data.name = "Two dials and roof pedestal"
    assert abs(clock.dimensions.z - 1.049) < .001
    save_assembly(clock, "TramClock", "tram_clock.glb")
