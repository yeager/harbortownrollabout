"""Build the library's weather-protected book return in metres."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    chute = import_assembly("library_return.pipe", "Plate", 17, {}, uv_angle=radians(50))
    chute.name = "Book return mounting plate"
    chute.data.name = "Return flap, hood and open book"
    assert abs(chute.dimensions.x - .74) < .001 and chute.dimensions.y < .12
    save_assembly(chute, "LibraryReturn", "library_return.glb")


if __name__ == "__main__":
    build()
