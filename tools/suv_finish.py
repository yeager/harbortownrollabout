"""Seat layered trim on the worked body and map solid-color meshes before export."""
import bmesh
import bpy
from mathutils import Vector
from vehicle_export_faces import map_solid_parts


def close_lamp_carrier(part):
    """Return the smoked lens edges into the hatch and the curved rear wing."""
    mesh = bmesh.new()
    mesh.from_mesh(part.data)
    extrusion = bmesh.ops.extrude_face_region(mesh, geom=list(mesh.faces))
    for vertex in extrusion["geom"]:
        if not isinstance(vertex, bmesh.types.BMVert):
            continue
        x = abs(vertex.co.x)
        # The outer corner is furthest from the sheet metal. Turn the
        # return inwards as the lens wraps onto the side of the car.
        turn = max(0., min(1., (x - .80) / .10))
        depth = .024 + .040 * max(0., 1. - abs(x - .812) / .125)
        inward = Vector((-turn if vertex.co.x > 0 else turn, turn - 1., 0.))
        vertex.co += inward.normalized() * depth
    bmesh.ops.recalc_face_normals(mesh, faces=list(mesh.faces))
    if not all(edge.is_manifold for edge in mesh.edges):
        raise ValueError("Rear lamp housing has an open seam")
    mesh.to_mesh(part.data)
    mesh.free()
    part.data.update()


def broaden_inner_guides(part):
    """Expand each lens along the hatch slope, tapering before the indicator."""
    vertices = part.data.vertices
    for i, gain in enumerate((.65, .48, .42, .25, .10)):
        low, high = vertices[2*i], vertices[2*i+1]
        delta = (high.co - low.co) * (.5 * gain)
        low.co -= delta
        high.co += delta
    part.data.update()


def prepare(root):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in root.children_recursive:
        if obj.type in ("MESH", "CURVE", "FONT"):
            obj.select_set(True)
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.convert(target="MESH")
    parts = list(bpy.context.selected_objects)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    offsets = {
        # Millimetres outboard, longitudinal, vertical after the arch scaling.
        "Bonnet shut line": (0, -.5, 1.6),
        "Radiator shadow": (0, -2, 0),
        "Bumper air inlet": (0, -3.2, 0),
        "Outer bumper air curtain": (3.6, -2.7, 0),
        "Painted bumper cheek": (3.6, -2.7, 0),
    }
    for obj in parts:
        if root.name == "BWM Y5 N70i":
            if obj.name.startswith(("Upper ruby light guide", "Lower ruby light guide")):
                broaden_inner_guides(obj)
            elif obj.name.startswith("Smoked rear lamp carrier"):
                close_lamp_carrier(obj)
        data = obj.data
        frame = obj.matrix_world
        side = 1 if (frame @ data.vertices[0].co).x > 0 else -1
        for name,(x,y,z) in offsets.items():
            if obj.name.startswith(name):
                obj.location += Vector((side*x, y, z))*.001
        bm = bmesh.new()
        bm.from_mesh(data)
        if obj.name.startswith(("Radar cover face", "Radar cover surround")):
            for face in list(bm.faces):
                if all(abs((frame @ v.co).x) < .00001 for v in face.verts):
                    bm.faces.remove(face)
        bmesh.ops.dissolve_degenerate(bm, edges=list(bm.edges), dist=.000001)
        for f in list(bm.faces):
            if f.calc_area() < 1e-10:
                bm.faces.remove(f)
        if obj.name.startswith("Blågul reflex"):
            for vertex in list(bm.verts):
                if not vertex.link_edges:
                    bm.verts.remove(vertex)
        bm.to_mesh(data)
        bm.free()
        data.update()
        for layer in list(data.uv_layers):
            if layer != data.uv_layers.active:
                data.uv_layers.remove(layer)
        uv = data.uv_layers.active or data.uv_layers.new()
        uv.name = "UVMap"
    map_solid_parts(parts)
