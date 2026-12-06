"""Fit zippered hand pockets to the shared player jacket."""

import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_jacket_yoke import ROOT, jacket_surface
from build_vehicles import cube, material, profile_loft


def build():
    shell = jacket_surface()
    welt = material("Pocket woven binding", (.043,.061,.071), 0,.80)
    teeth = material("Pocket zipper teeth", (.018,.024,.030), .16,.48)
    alloy = material("Pocket brushed slider", (.19,.23,.26), .52,.39)

    def fitted_y(x, z):
        hit, _, _, _ = shell.ray_cast(Vector((x,1,z)), Vector((0,-1,0)))
        if hit is None:
            raise ValueError(f"Pocket missed the jacket at {x}, {z}")
        return hit.y

    for side in (-1,1):
        for name, width, offset, inset, finish in [
            ("Pocket bound opening",.011,.003,0.0,welt),
            ("Pocket zipper chain",.003,.005,.035,teeth),
        ]:
            rings = []
            for index in range(13):
                t = inset + (1-2*inset)*index/12
                z = -.220 + .102*t
                x = side*(.113-.032*t)
                half_width = width*(.74 if index in (0,12) else 1)
                rings.append([
                    (edge, fitted_y(edge,z)+depth, z)
                    for edge,depth in [(x-half_width,offset-.0035),
                                       (x+half_width,offset-.0035),
                                       (x+half_width,offset+.0015),
                                       (x-half_width,offset+.0015)]
                ])
            profile_loft(name, rings, finish, None, unwrap=True)
        for name, z, width, length in [
            ("Pocket zipper slider",-.129,.013,.012),
            ("Pocket zipper pull",-.141,.008,.018),
        ]:
            x = side*(.113-.032*(z+.220)/.102)
            pull = cube(name, (x,fitted_y(x,z)+.008,z), (width,.005,length),alloy,.002)
            pull.rotation_euler.y = -side*.30


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build()
    output = Path(sys.argv[-1]) if "--" in sys.argv else ROOT/"characters"/"JacketPockets.glb"
    bpy.ops.export_scene.gltf(filepath=str(output), export_format="GLB")
