"""Build the rounded Harbor Fuel canopy from Bob with Blender 5.3."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly

if __name__ == "__main__":
    canopy = import_assembly("station_canopy.bob", "Soffit", 5, {})
    for actual, expected in zip(canopy.dimensions, (16.24, 9.24, .705)):
        assert abs(actual - expected) < .0001
    save_assembly(canopy, "StationCanopy", "station_canopy.glb")
