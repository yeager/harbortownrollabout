"""Build the western parking entrance sign and two mast clamps."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    sign = import_assembly("fleet_sign.pipe", "Back", 13, {})
    sign.name = "FleetSignPlate"
    sign.data.name = "Fleet entrance plate and mast straps"
    assert abs(sign.dimensions.x - .65) < .001
    save_assembly(sign, "FleetSign", "fleet_sign.glb")
