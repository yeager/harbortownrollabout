"""Recovery truck deck details. Run on the original Bargare.blend to retain the authored cab."""
from math import cos, pi, sin
from pathlib import Path
import sys

import bpy


def add_lashing_rail(root, centers, steel, graphite):
    """Share three recessed D-rings per section so distant pockets can simplify independently."""
    vertices, faces, floors = [], [], []

    def strip(rows, closed=False):
        start = len(vertices)
        count = len(rows[0])
        for row in rows:
            vertices.extend(row)
        for i in range(len(rows) if closed else len(rows)-1):
            a = start + i*count
            b = start + (i+1) % len(rows)*count
            for j in range(count):
                k = (j+1) % count
                faces.append((a+j, a+k, b+k, b+j))

    pitch = centers[1]-centers[0]
    if len(centers) != 9 or any(abs(y-centers[0]-i*pitch) > .00001 for i, y in enumerate(centers)):
        raise ValueError("Expected nine equally spaced pockets")
    for center in (-pitch, 0, pitch):
        # Rounded lip between the two edge rails, folded down to a dark well.
        # Extend the flange underneath the webs and lips to cover the red bed.
        edge = [(.036, .047), (.036, .090), (.023, .090), (.012, .090),
                (0, .090), (-.012, .090), (-.023, .090), (-.036, .090), (-.036, .047)]
        rim = [[(side*x, center+side*y, 1.248) for side in (1, -1) for x, y in edge]]
        for radius, z in ((.034, 1.249), (.032, 1.253),
                          (.029, 1.252), (.028, 1.248), (.028, 1.225)):
            rim.append([(radius*cos(a), center+end*.047+radius*sin(a), z)
                        for end in (1, -1) for i in range(9)
                        for a in [i*pi/8 + (pi if end < 0 else 0)]])
        strip(rim)
        floors.append(len(faces))
        faces.append(tuple(range(len(vertices)-18, len(vertices))))

        # Sweep round stock around a straight hinge and a semicircular bow.
        path = [(.014, -.013, -pi/2), (.018, -.011, -pi/4), (.020, -.007, 0)]
        path += [(.020*cos(i*pi/12), .016+.020*sin(i*pi/12), i*pi/12) for i in range(13)]
        path += [(-.020, -.007, pi), (-.018, -.011, 5*pi/4), (-.014, -.013, 3*pi/2)]
        strip([[(x+.0055*cos(a)*cos(t), center+y+.0055*cos(a)*sin(t), 1.234-.0055*sin(a))
                for a in (i*pi/4 for i in range(8))] for x, y, t in path], closed=True)

        # Pressed bridge over the hinge pin, with a foot on either side.
        profile = [(dy, 1.234+height) for dy, height in
                   [(-.016, -.010), (-.010, -.010), (-.007, .002), (0, .007),
                    (.007, .002), (.010, -.010), (.016, -.010), (.010, .005),
                    (.0045, .010), (-.0045, .010), (-.010, .005)]]
        start = len(vertices)
        strip([[(x, center-.013+y, z) for y, z in profile] for x in (-.011, .011)])
        n = len(profile)
        faces.extend([tuple(reversed(range(start, start+n))), tuple(range(start+n, start+2*n))])
        for y in (-.054, .054):
            strip([[(r*cos(i*pi/3), center+y+r*sin(i*pi/3), z) for i in range(6)]
                   for r, z in ((.008, 1.224), (.008, 1.229), (.006, 1.231))])
            faces.append(tuple(range(len(vertices)-6, len(vertices))))

    mesh = bpy.data.meshes.new("Recessed tie-downs")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(steel)
    mesh.materials.append(graphite)
    for face in mesh.polygons:
        face.use_smooth = len(face.vertices) == 4
    for index in floors:
        mesh.polygons[index].material_index = 1
    mesh.update()
    for side in (-1, 1):
        for center in centers[1::3]:
            rail = bpy.data.objects.new("Lashing rail", mesh)
            bpy.context.collection.objects.link(rail)
            rail.parent = root
            rail.location = (side*1.197, center, 0)


def update_original(destination):
    """Upgrade the original mesh source without rebuilding the donor fire engine."""
    objects = bpy.data.objects
    grip = objects["Deck grip"]
    root = grip.parent
    if "Lashing rail" in objects or "Lashing eye" not in objects:
        raise ValueError("Expected the original deck with separate lashing eyes")
    centers = sorted(part.location.y for part in root.children
                     if part.name.startswith("Lashing eye") and part.location.x > 0
                     and not part.name.startswith("Lashing eye support"))
    if len(centers) != 9:
        raise ValueError("Expected nine pockets on each side")
    for part in list(root.children):
        if part.name.startswith(("Lashing eye", "Lashing pocket floor")):
            bpy.data.objects.remove(part, do_unlink=True)
    # End the tread plate at the inner lips, retaining its original bevel.
    for vertex in grip.data.vertices:
        vertex.co.x += -.035 if vertex.co.x > 0 else .035
    # Match the keeper, ferrule and spring gate on parked and drivable models.
    for vertex in objects["Winch hook keeper loop"].data.vertices:
        vertex.co.y -= .047
        if vertex.co.z > 1.28:
            vertex.co.z += .012
    for vertex in objects["Stowed recovery hook"].data.vertices:
        vertex.co.z += .007
    objects["Winch cable swage"].location.y += .016
    for vertex in objects["Recovery hook safety latch"].data.vertices:
        vertex.co.z += .007
        vertex.co.y = .074 + (vertex.co.y-.074)*1.56
    add_lashing_rail(root, centers, bpy.data.materials["Brushed equipment metal"],
                     bpy.data.materials["Graphite trim"])
    destination.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(destination / "Bargare.blend"))
    bpy.ops.export_scene.gltf(filepath=str(destination / "bargare.glb"), export_format="GLB",
                              export_apply=True, export_yup=True, export_texcoords=True,
                              export_normals=True, export_materials="EXPORT")


if __name__ == "__main__":
    update_original(Path(sys.argv[sys.argv.index("--")+1]).resolve())
