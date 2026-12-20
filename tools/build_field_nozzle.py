"""Build the shared basalt fountain dome with a recessed outlet."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    dome = import_assembly("field_nozzle.pipe", "Basalt", 2, {"Insert": 1})
    assert abs(dome.dimensions.z - .46) < .0001
    assert abs(dome.dimensions.x - .918) < .0001
    save_assembly(dome, "FieldNozzle", "field_nozzle.glb")
