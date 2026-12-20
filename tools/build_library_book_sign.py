"""Build the library's projecting book sign in metres."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    sign = import_assembly("library_book_sign.pipe", "Plate", 9, {}, uv_angle=radians(50))
    sign.name = "Library blade sign"
    sign.data.name = "Bracket and enamel book"
    assert sign.dimensions.x < .19 and abs(sign.dimensions.y - 1.62) < .001
    save_assembly(sign, "LibraryBookSign", "library_book_sign.glb")


if __name__ == "__main__":
    build()
