"""Dock cleat for the eastern pontoons. Run blender -b --factory-startup -P tools/build_dock_cleat.py."""
from math import cos, sin, tau
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Mooring cleat base", None)
    bpy.context.collection.objects.link(root)
    vertices, faces = [], []

    def loft(sections, along=False, sides=12):
        # Cross sections run along Y for the horns and Z for the fittings.
        start = len(vertices)
        for row, (distance, offset, width, depth) in enumerate(sections):
            for j in range(sides):
                x = width*cos(tau*j/sides)
                y = depth*sin(tau*j/sides)
                vertices.append((x, distance, offset-y) if along else (x, offset+y, distance))
                if row:
                    a = start+row*sides+j
                    b = start+row*sides+(j+1) % sides
                    faces.append((a-sides, b-sides, b, a))
        for ring, direction in [(start, -1), (len(vertices)-sides, 1)]:
            for j in range(1, sides-1):
                faces.append((ring, ring+j*direction % sides, ring+(j+1)*direction % sides))

    # The standing line ends 62 mm above the original plate centre.
    half = [(.044,.084,.026,.026), (.064,.085,.023,.020),
            (.123,.095,.016,.014), (.136,.097,.014,.012), (.140,.097,.009,.007)]
    loft([(-y,z,w,h) for y,z,w,h in reversed(half)] + [(0,.082,.026,.025)] + half, along=True)
    loft([(-.020,0,.063,.104), (-.008,0,.063,.104), (.001,0,.057,.098)], sides=20)
    for side in (-1, 1):
        y = side*.044
        loft([(-.003,y,.036,.035), (.012,y,.026,.024), (.043,y,.019,.018),
              (.067,y,.024,.022), (.079,y,.022,.021)])
    hardware_start = len(vertices)
    for y in (-.044, .044):
        loft([(.107,y,.012,.012), (.111,y,.012,.012)])
        loft([(.110,y,.009,.009), (.117,y,.009,.009), (.119,y,.007,.007)], sides=6)

    mesh = bpy.data.meshes.new("Galvanised horns and foot")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat("Galvanised iron", (.43,.49,.52), metallic=.55, rough=.42))
    for face in mesh.polygons:
        face.use_smooth = len(face.vertices) == 4 and face.vertices[0] < hardware_start
    obj = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"DockCleat.blend"))
    export(root, str(Path(OUT)/"dock_cleat.glb"))


if __name__ == "__main__":
    build()
