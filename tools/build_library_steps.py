"""Build the library side stair. Run blender -b --factory-startup -P tools/build_library_steps.py."""
from math import atan2, cos, pi, sin
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Library side entrance", None)
    bpy.context.collection.objects.link(root)
    verts, faces = [], []

    def sweep_xz(profile, y, width):
        # Clockwise XZ outline extruded along the width of the stair.
        base, n = len(verts), len(profile)
        for offset in (-width/2, width/2):
            verts.extend((x, y+offset, z) for x,z in profile)
        faces.extend([tuple(range(base,base+n)), tuple(reversed(range(base+n,base+n*2)))])
        for i in range(n):
            a,b = base+i, base+(i+1)%n
            faces.append((a,b,b+n,a+n))

    def finish(name, material):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        mesh.materials.append(material)
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent = root
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.uv.smart_project(island_margin=.004)
        bpy.ops.mesh.quads_convert_to_tris(ngon_method="BEAUTY")
        bpy.ops.object.mode_set(mode="OBJECT")
        verts.clear()
        faces.clear()

    # Front edge is x=0. Preserve the existing four rises and 1.144 m run.
    profile = [(1.144,0),(0,0)]
    for i in range(4):
        x,z = i*.245, (i+1)*.17
        if i:
            profile.extend([(x+.014,z-.17), (x+.014,z-.048), (x,z-.045)])
        profile.extend([(x,z-.018),(x+.0024,z-.009),(x+.009,z-.0024),(x+.018,z)])
        for groove in (.042,.066):
            profile.extend([(x+groove,z),(x+groove+.003,z-.004),
                            (x+groove+.009,z-.004),(x+groove+.012,z)])
    profile.append((1.144,.68))
    sweep_xz(profile,0,1.88)
    sweep_xz([(1.01,.677),(1.01,.749),(1.026,.765),(1.14,.765),(1.14,.677)],0,1.66)
    finish("Library granite flight", mat("Hewn granite", (.32,.35,.34), rough=.79))

    slope = .17/.245
    angle = atan2(.17,.245)
    for y in (-.875,.875):
        # Square posts with flared shoes on the first and fourth treads.
        for x,z in [(.127,.17),(.862,.68)]:
            sweep_xz([(x-.055,z-.004),(x-.055,z+.013),(x-.031,z+.032),
                      (x+.031,z+.032),(x+.055,z+.013),(x+.055,z-.004)],y,.104)
            sweep_xz([(x-.017,z+.012),(x-.017,z+.899),
                      (x+.017,z+.899),(x+.017,z+.012)],y,.034)

        # A continuous flat bar rolls under at the foot of the stairs.
        path = []
        for j in range(10):
            t = -pi/2-angle-j*(pi-2*angle)/9
            path.append((.071+.05*cos(t),.966+.05*sin(t),t))
        # Ascending tangent and transition to the short horizontal landing.
        for j in range(5):
            t = angle*(1-j/4)
            path.append((.888-.075*sin(t),1.503+.075*cos(t),pi/2+t))
        path.append((1.024,1.578,pi/2))
        bar = [(x+d*cos(t),z+d*sin(t)) for d,points in
               ((.015,path),(-.015,reversed(path))) for x,z,t in points]
        sweep_xz(bar,y,.046)
        sweep_xz([(.135,.343),(.135,.367),(.854,.367+.719*slope),(.854,.343+.719*slope)],y,.022)
        for i in range(1,7):
            x=.127+.105*i
            low=.355+(x-.135)*slope
            high=1.074+(x-.127)*slope
            sweep_xz([(x-.008,low),(x-.008,high),(x+.008,high),(x+.008,low)],y,.016)
    finish("Library iron railings", mat("Blackened iron", (.028,.038,.045), metallic=.55, rough=.42))
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"LibrarySteps.blend"))
    export(root, str(Path(OUT)/"library_steps.glb"))


if __name__ == "__main__":
    build()
