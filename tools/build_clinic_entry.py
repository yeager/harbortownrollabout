"""Build the post shared by both sides of the clinic entrance."""
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    post = import_assembly("clinic_entry.pipe", "Column", 23, {}, uv_angle=radians(50))
    post.name = "Clinic canopy support"
    post.data.name = "Column with base, gussets and bolted head"
    assert post.dimensions.x < .25 and abs(post.dimensions.z - 2.7695) < .001
    save_assembly(post, "ClinicEntry", "clinic_entry.glb")


if __name__ == "__main__":
    build()
