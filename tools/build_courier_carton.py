"""Striped bicycle courier parcel. Run with Blender in background factory mode."""
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat
from build_vehicles import cube, profile_loft


def handling_label(root, side, paper, ink):
    # Both long faces use the same wordless upright symbol between the stripes.
    cube("Handling label", (0, side*.1405, .178), (.103, .004, .109),
         paper, .0015, root, bevel_segments=1)
    cube("Arrow baseline", (0, side*.143, .138), (.081, .004, .007),
         ink, 0, root)
    outline = [(-.008,.148), (.008,.148), (.008,.197), (.019,.197),
               (0,.222), (-.019,.197), (-.008,.197)]
    count = len(outline)
    for x in (-.022, .022):
        verts = [(x+dx, y, z) for y in (side*.141, side*.145) for dx, z in outline]
        faces = [(i, (i+1)%count, (i+1)%count+count, i+count) for i in range(count)]
        faces += [tuple(reversed(range(count))), tuple(range(count, 2*count))]
        mesh = bpy.data.meshes.new("Upright arrow")
        mesh.from_pydata(verts, [], faces)
        mesh.materials.append(ink)
        arrow = bpy.data.objects.new(mesh.name, mesh)
        bpy.context.collection.objects.link(arrow)
        arrow.parent = root


def build():
    clear()
    root = bpy.data.objects.new("Courier parcel", None)
    bpy.context.collection.objects.link(root)
    kraft = mat("Kraft board", (.591,.314,.122), rough=.84)
    blue = mat("Parcel blue", (.022,.098,.162), rough=.69)
    tape = mat("Packing tape", (.475,.235,.074), rough=.43)
    paper = mat("Label paper", (.87,.815,.665), rough=.79)
    ink = mat("Handling red", (.65,.026,.016), rough=.76)

    carton = cube("Carton", (0,0,.125), (.38,.28,.25), kraft,.004,root,bevel_segments=2)
    # Continuous blue bands round the upper corners and meet the base.
    for side in (-1, 1):
        rings = []
        for y, z, dy, dz in [(-.14,0,-1,0), (-.14,.246,-1,0), (-.139,.249,-.7,.7),
                             (-.136,.250,0,1), (.136,.250,0,1), (.139,.249,.7,.7),
                             (.14,.246,1,0), (.14,0,1,0)]:
            rings.append([(side*.09+u*.0225, y+dy*v*.0015, z+dz*v*.0015)
                          for u, v in ((-1,-1),(1,-1),(1,1),(-1,1))])
        profile_loft("Parcel stripe", rings, blue, root)
        handling_label(root, side, paper, ink)

    # A single tape strip turns down both short ends over the flap joint.
    rings = []
    for x, z, dx, dz in [(-.190,.193,-1,0), (-.190,.247,-1,0), (-.188,.250,-.7,.7),
                         (-.184,.252,0,1), (.184,.252,0,1), (.188,.250,.7,.7),
                         (.190,.247,1,0), (.190,.193,1,0)]:
        rings.append([(x+dx*v*.002, -.005+u*.027, z+dz*v*.002)
                      for u, v in ((-1,-1),(1,-1),(1,1),(-1,1))])
    profile_loft("Packing tape", rings, tape, root)
    cube("Flap joint", (0,-.005,.254), (.368,.003,.003), kraft,0,root)
    cube("Address label", (-.036,.079,.252), (.108,.069,.005), paper,.001,root,bevel_segments=1)
    for row in range(3):
        cube("Address line", (-.047,.098-row*.012,.255), (.072-row*.013,.004,.004), blue,0,root)

    # Unwrap the editable components together before merging for export.
    bpy.ops.object.select_all(action="DESELECT")
    for obj in root.children:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = carton
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"CourierCarton.blend"))
    bpy.ops.object.join()
    export(root, str(Path(OUT)/"courier_carton.glb"))


if __name__ == "__main__":
    build()
