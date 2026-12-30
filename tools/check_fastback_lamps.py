"""Run with Blender in background mode against the exported fastback."""
from pathlib import Path

import bpy
from mathutils import Vector


def check_roof(cabin):
    # Compare geometric edges across split normals on the roof and side panes.
    roof, sides = set(), set()
    for face in cabin.data.polygons:
        if face.normal.z > .7:
            edges = roof
        elif abs(face.normal.x) > .7:
            edges = sides
        else:
            continue
        for a, b in face.edge_keys:
            pair = tuple(sorted(tuple(round(v, 5) for v in cabin.data.vertices[i].co)
                                for i in (a, b)))
            edges.add(pair)
    for sign in (-1, 1):
        rail = [edge for edge in roof & sides
                if all(x*sign > .5 and -.49 <= y <= 1.09 and z >= 1.18 for x, y, z in edge)]
        points = sorted({(y, z) for edge in rail for _, y, z in edge})
        assert len(rail) >= 16 and len(points) == len(rail)+1, (sign, points)
        assert points[0] == (-.49, 1.345) and points[-1] == (1.09, 1.185)
        slopes = [(b[1]-a[1])/(b[0]-a[0]) for a, b in zip(points, points[1:])]
        assert all(0 < a-b < .10 for a, b in zip(slopes, slopes[1:])), slopes
    print("Both roof edges match the curved side panels from windscreen to rear glass.")


def check_door_gaps(parts, body):
    gaps = [p for p in parts if p.name.startswith("Saav door shut line")]
    assert len(gaps) == 2
    sides = set()
    for gap in gaps:
        finish = gap.data.materials[0]
        shader = next(n for n in finish.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        assert shader.inputs["Metallic"].default_value < .01
        assert shader.inputs["Roughness"].default_value > .9
        assert len(gap.data.polygons) <= 800
        local = body.matrix_world.inverted() @ gap.matrix_world
        side = 1 if (local @ gap.data.vertices[0].co).x > 0 else -1
        sides.add(side)
        # Keep the seam embedded in the panel with a visible outer edge.
        offsets = []
        for face in gap.data.polygons:
            point = local @ face.center
            hit, surface, normal, _ = body.ray_cast((side*1.1, point.y, point.z), (-side, 0, 0))
            assert hit, point
            offsets.append((point-surface).dot(normal))
        assert -.002 < min(offsets) < 0 < max(offsets) < .0045
    assert sides == {-1, 1}
    print("Both matte door gaps straddle the body surface.")


def check_trim(parts, body):
    from mathutils.bvhtree import BVHTree

    def tree(obj, material=None):
        vertices = [obj.matrix_world @ v.co for v in obj.data.vertices]
        faces = [f.vertices[:] for f in obj.data.polygons
                 if material is None or f.material_index == material]
        return BVHTree.FromPolygons(vertices, faces)

    def pair(prefix):
        items = [obj for obj in parts if obj.name.startswith(prefix)]
        assert len(items) == 2, prefix
        return sorted(items, key=lambda obj: (obj.matrix_world @ obj.data.vertices[0].co).x)

    for lens in pair("Headlamp lens"):
        assert max((lens.matrix_world @ v.co).y for v in lens.data.vertices) < -2.114
    for base, stem, mirror in zip(pair("Mirror door gasket"), pair("Mirror angled stalk"),
                                  pair("Fastback wing mirror")):
        assert tree(body).overlap(tree(base)), base.name
        assert tree(stem).overlap(tree(base)), stem.name
        assert tree(stem).overlap(tree(mirror, 0)), mirror.name
        assert not tree(stem).overlap(tree(mirror, 2)), mirror.name
    strip = next(obj for obj in parts if obj.name == "Fastback side moulding")
    for wing in pair("Fastback rolled rear wing"):
        assert tree(body).overlap(tree(wing)), wing.name
        assert not tree(strip).overlap(tree(wing)), wing.name
        for cap in (obj for obj in parts if obj.name.startswith("Saav fuel cap")):
            assert not tree(cap).overlap(tree(wing)), wing.name
    for cap in (obj for obj in parts if obj.name.startswith("Saav fuel cap")):
        assert not tree(strip).overlap(tree(cap)), cap.name
    assert len(strip.data.materials) == 2
    assert len(strip.data.polygons) < 1600
    local = body.matrix_world.inverted() @ strip.matrix_world
    for face in strip.data.polygons:
        if face.material_index != 1:
            continue
        p = local @ face.center
        side = 1 if p.x > 0 else -1
        hit, q, _, _ = body.ray_cast((side*1.1, p.y, p.z), (-side, 0, 0))
        assert hit and .005 < side*(p.x-q.x) < .015, (p, q)
    print("Both mirrors meet their mounts and clear the glass. Side strips follow the shell.")


def check_heater(parts, cabin):
    import bmesh

    heaters = [p for p in parts if p.name.startswith("Saav rear window heater")]
    assert len(heaters) == 1
    grid = heaters[0]
    assert len(grid.data.materials) == 1 and len(grid.data.polygons) <= 320
    mesh = bmesh.new()
    mesh.from_mesh(grid.data)
    bmesh.ops.remove_doubles(mesh, verts=list(mesh.verts), dist=.000001)
    assert all(e.is_manifold and e.is_contiguous for e in mesh.edges)
    assert mesh.calc_volume(signed=True) > 0
    # Seven openings separate eight connected traces.
    assert len(mesh.verts)-len(mesh.edges)+len(mesh.faces) == 2-2*7
    local = cabin.matrix_world.inverted() @ grid.matrix_world
    for v in mesh.verts:
        p = local @ v.co
        hit, q, normal, _ = cabin.closest_point_on_mesh(p)
        assert hit and .0014 < (p-q).dot(normal) < .0036, (p, q, normal)
    print("Heater clearance verified at", len(mesh.verts), "vertices.")
    mesh.free()


def check_quarters(parts, body):
    import bmesh

    wings = [p for p in parts if p.name.startswith("Fastback rolled rear wing")]
    liners = [p for p in parts if p.name.startswith("Fastback inner arch")]
    assert len(wings) == len(liners) == 2
    sides, axles = set(), set()
    for part in wings + liners:
        assert part.data.uv_layers.active
        mesh = bmesh.new()
        mesh.from_mesh(part.data)
        mesh.transform(body.matrix_world.inverted() @ part.matrix_world)
        bmesh.ops.remove_doubles(mesh, verts=list(mesh.verts), dist=1e-6)
        assert all(e.is_contiguous for e in mesh.edges)
        assert mesh.calc_volume(signed=True) > .001
        assert min(f.calc_area() for f in mesh.faces) > 1e-11
        if part in liners:
            # Front tire sweeps a sphere of radius hypot(.32, .105) about x = ±.67.
            assert max(abs(v.co.x) for v in mesh.verts) < .31
            axle = 1.23 if next(iter(mesh.verts)).co.y > 0 else -1.23
            axles.add(axle)
            local = part.matrix_world.inverted() @ body.matrix_world
            for y in (-.12, 0, .12):
                assert part.ray_cast(local @ Vector((1, axle+y, .665)), (-1, 0, 0))[0]
        else:
            side = 1 if next(iter(mesh.verts)).co.x > 0 else -1
            sides.add(side)
            lip = min(v.co.z for v in mesh.verts if abs(v.co.y-1.23) < .001)
            assert .575 < lip < .585
            for face in mesh.faces:
                # Reject even partial overlap with the rotating tire or metal rim.
                points = [v.co for v in face.verts]
                dy = max(0, min(p.y for p in points)-1.23, 1.23-max(p.y for p in points))
                dz = max(0, min(p.z for p in points)-.32, .32-max(p.z for p in points))
                radius = (dy*dy + dz*dz)**.5
                assert radius > .237
                assert radius > .32 or min(side*p.x for p in points) > .775, points
        mesh.free()
    assert len(sides) == len(axles) == 2
    # Sample the interior above each tire independently of polygon ordering.
    for axle in (-1.23, 1.23):
        for x in (-.72, .72):
            for slope in (-.6, -.3, 0, .3, .6):
                hit, point, normal, index = body.ray_cast((x, axle, .32), (0, slope, 1))
                assert hit and normal.z < -.75, (point, normal)
                slot = body.data.polygons[index].material_index
                assert body.data.materials[slot].name == "Saav charcoal carpet", (point, slot)


def check():
    asset = Path(__file__).resolve().parents[1] / "vehicles/classic_fastback.glb"
    bpy.ops.import_scene.gltf(filepath=str(asset))
    parts = bpy.context.selected_objects
    check_roof(next(part for part in parts if part.name == "Cabin"))
    check_heater(parts, next(part for part in parts if part.name == "Cabin"))
    body = next(part for part in parts if part.name == "Painted bodyshell")
    check_quarters(parts, body)
    check_door_gaps(parts, body)
    check_trim(parts, body)
    lamps = [part for part in parts if part.name.startswith("Rear combination lamp housing")]
    assert len(lamps) == 2, "Expected two rear housings"
    sides = set()
    for lamp in lamps:
        local = body.matrix_world.inverted() @ lamp.matrix_world
        corners = [local @ Vector(v) for v in lamp.bound_box]
        low, high = [Vector([op(p[k] for p in corners) for k in range(3)])
                     for op in (min, max)]
        sides.add(low.x > 0)
        # Exclude the bevels. The shell should cross the housing behind the lens.
        for i in range(1, 10):
            for j in range(1, 10):
                start = low.lerp(high, i / 10)
                start.z = low.lerp(high, j / 10).z
                start.y = high.y + .1
                hit, surface, _, _ = body.ray_cast(start, (0, -1, 0))
                assert hit and low.y <= surface.y <= high.y, (lamp.name, i, j, surface)
    assert len(sides) == 2, "Both lamps on the same side"
    print("Both rear housings intersect the shell at all 162 samples.")
    carriers = [part for part in parts if part.name.startswith("Fastback painted lamp carrier")]
    assert len(carriers) == 2
    for side in (-1,1):
        carrier = next(part for part in carriers if part.bound_box[0][0]*side > 0)
        local = carrier.matrix_world.inverted() @ body.matrix_world
        for height in (.492, .57, .61, .657, .70, .74):
            for column in range(-4,5):
                x = side*(.501+column*(.021 if height < .5 else .034))
                hit, surface, _, _ = body.ray_cast((x,-3,height), (0,1,0))
                assert hit
                # Both the front and back of the carrier must enclose the body skin.
                for direction in (-1,1):
                    hit, point, _, _ = carrier.ray_cast(local @ surface, (0,direction,0))
                    assert hit, (side, height, column, direction)
                    if direction < 0:
                        assert abs(point.y+2.114) < .001, point
    print("Both front carriers enclose the shell at 108 samples.")


if __name__ == "__main__":
    check()
