"""Convert the Bob waiting bench into a single game mesh."""
import bpy
from math import radians
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    openings = {seat: 9 for seat in ("Left", "Centre", "Right")}
    bench = import_assembly("hospital_beam.pipe", "Rail", 15, openings, uv_angle=radians(50))
    # Remove coplanar divisions from the perforation cutters.
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.dissolve_limited(angle_limit=radians(.1))
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.uv.smart_project(angle_limit=radians(50), island_margin=.003)
    bpy.ops.object.mode_set(mode="OBJECT")
    # Rebuild normals after retriangulating the punched backs.
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
    bpy.ops.object.shade_flat()
    bench.name = "Vestibule waiting bench"
    bench.data.name = "Hospital beam seating"
    assert abs(bench.dimensions.x - 1.405) < .001
    assert bench.dimensions.y <= .51
    save_assembly(bench, "HospitalBeam", "hospital_beam.glb")


if __name__ == "__main__":
    build()
