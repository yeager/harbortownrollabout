"""Birthday delivery bow. Run with blender -b --factory-startup -P tools/build_cake_bow.py."""
import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat
from build_vehicles import profile_loft


def ribbon(name, path, finish, root):
    """Sweep a folded ribbon with rounded selvedges along a centre line."""
    rings = []
    for i, (centre, across, half_width) in enumerate(path):
        tangent = path[min(i+1, len(path)-1)][0] - path[max(i-1, 0)][0]
        normal = tangent.cross(across).normalized()
        across = normal.cross(tangent).normalized()
        # A shallow crease across each face catches light at the fold.
        section = [(-1, 0), (-.94, .0012), (0, .003), (.94, .0012),
                   (1, 0), (.94, -.0012), (0, .0006), (-.94, -.0012)]
        rings.append([centre + across*(u*half_width) + normal*v for u, v in section])
    return profile_loft(name, rings, finish, root, unwrap=True)


def build():
    clear()
    root = bpy.data.objects.new("Birthday bow", None)
    bpy.context.collection.objects.link(root)
    satin = mat("Raspberry satin", (.39, .052, .139), rough=.36)
    # The origin sits on top of the existing ribbon on the carton lid.
    rings = []
    for x, radius in [(-.021, .014), (-.018, .018), (-.013, .019),
                      (-.005, .017), (.006, .018), (.013, .016), (.018, .017), (.021, .014)]:
        rings.append([(x, .024*math.cos(a), .018+radius*math.sin(a))
                      for a in (math.tau*i/16 for i in range(16))])
    knot = profile_loft("Gathered knot", rings, satin, root, unwrap=True)
    for side in (-1, 1):
        loop = []
        for i in range(21):
            a = math.pi*i/20
            reach = math.sin(a)
            x = side*(.015+.108*reach)
            y = .036*reach + .006*math.cos(a)
            z = .022+.009*math.cos(a)+.019*reach**2+.009*math.sin(2*a)
            loop.append((Vector((x, y, z)), Vector((0, 1, .32*math.cos(a))),
                         .012+.018*reach))
        ribbon("Satin loop", loop, satin, root)
        tail = []
        for i in range(10):
            t = i/9
            centre = Vector((side*(.012+.102*t), -.012-(.118+.009*side)*t,
                             .006-.007*t+.004*math.sin(math.tau*t)**2))
            tail.append((centre, Vector((1, .65*side, 0)), .012+.014*math.sin(t*math.pi/2)))
        ribbon("Ribbon tail", tail, satin, root)

    # Keep the five parts editable. Batch the static pieces only for the game.
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"CakeBow.blend"))
    bpy.ops.object.select_all(action="DESELECT")
    for obj in root.children:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = knot
    bpy.ops.object.join()
    knot.name = "Tied satin bow"
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(margin=.008)
    bpy.ops.object.mode_set(mode="OBJECT")
    export(root, str(Path(OUT)/"cake_bow.glb"))


if __name__ == "__main__":
    build()
