"""Run with blender -b --factory-startup --python-exit-code 1 -P tools/check_turbo_clearance.py."""

import math
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix
from mathutils.bvhtree import BVHTree


def tree(obj, transform):
    return BVHTree.FromPolygons(
        [transform @ vertex.co for vertex in obj.data.vertices],
        [tuple(face.vertices) for face in obj.data.polygons],
    )


def check_car(path, carpet_name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    objects = bpy.data.objects
    shell = objects["Pressed coupe body"]
    carpet = objects[carpet_name]
    obstacles = [(obj.name, tree(obj, obj.matrix_world)) for obj in (shell, carpet)]
    tyres = [obj for obj in objects if obj.name.startswith("Road tire") and obj.matrix_world.translation.y < 0]
    assert len(tyres) == 2
    for tyre in tyres:
        center = tyre.matrix_world.translation
        for degrees in range(-33, 34):
            turn = Matrix.Rotation(math.radians(degrees), 4, "Z")
            pose = Matrix.Translation(center) @ turn @ Matrix.Translation(-center) @ tyre.matrix_world
            wheel = tree(tyre, pose)
            for name, obstacle in obstacles:
                assert not wheel.overlap(obstacle), f"{tyre.name} hits {name} at {degrees} degrees"

    print(f"{path.stem} cleared the shell and carpet at 67 angles on both sides.")
    if path.stem == "bentli_continentale":
        check_intakes(objects)
        check_pillar_ends(objects)
        return

    # The glass and paint share an upper seam. Only the bottom and end caps are open.
    canopy = objects["Curved roof and glazing"]
    mesh = bmesh.new()
    mesh.from_mesh(canopy.data)
    bmesh.ops.remove_doubles(mesh, verts=list(mesh.verts), dist=1e-6)
    assert len({face.material_index for face in mesh.faces}) == 2
    for edge in mesh.edges:
        if not edge.is_manifold:
            assert max((canopy.matrix_world @ v.co).z for v in edge.verts) < .83, "Open upper canopy"
    mesh.free()
    print("Upper canopy seam closed.")

    trim = objects["Turbo fitted headliner"]
    liner = tree(trim, trim.matrix_world)
    assert not liner.overlap(tree(canopy, canopy.matrix_world)), "Trim breaks through roof"
    for name in ("Turbo windscreen rubber seal", "Turbo rear window rubber seal",
                 "Turbo side window anodized frame left", "Turbo side window anodized frame right"):
        seal = objects[name]
        assert liner.overlap(tree(seal, seal.matrix_world)), f"Lining detached from {name}"
    for x in (-.34, 0., .34):
        for y in (-.35, 0., .35):
            assert liner.ray_cast((x, y, 1.), (0, 0, 1))[0] is not None, "Open roof"
        for z in (.94, 1., 1.06):
            for direction in (-1, 1):
                assert liner.ray_cast((x, 0, z), (0, direction, 0))[0] is None, "Blocked end window"
                assert liner.ray_cast((0, x, z), (direction, 0, 0))[0] is None, "Blocked side window"
    print("Roof lined to all four seals with clear sightlines.")


def check_pillar_ends(objects):
    canopy = objects["Curved roof and glazing"]
    for side in ("left", "right"):
        for location in ("windscreen", "rear quarter"):
            pillar = objects[f"Continentale {location} pillar {side}"]
            transform = canopy.matrix_world.inverted() @ pillar.matrix_world
            offsets = []
            for vertex in pillar.data.vertices:
                point = transform @ vertex.co
                if -.24 < point.y < .23:
                    hit, surface, normal, _ = canopy.closest_point_on_mesh(point)
                    assert hit
                    offsets.append((point - surface).dot(normal))
            assert offsets and -.01 < max(offsets) < 0, f"Unseated {pillar.name}"
    print("All four pillar ends tuck beneath the crown.")


def check_intakes(objects):
    def surface(obj):
        return tree(obj, obj.matrix_world)

    bumper = surface(objects["Front bumper"])
    backings = []
    for suffix in ("", ".001", ".002"):
        bezel = surface(objects["Lower intake satin bezel" + suffix])
        backing = surface(objects["Lower intake dark backing" + suffix])
        assert bezel.overlap(bumper) and bezel.overlap(backing), f"Detached intake {suffix}"
        backings.append(backing)
    bars = [obj for obj in objects if obj.name.startswith("Lower intake clipped diamond bar")]
    assert len(bars) == 73
    for bar in bars:
        lattice = surface(bar)
        assert any(lattice.overlap(back) for back in backings), f"Detached {bar.name}"
    print("All three lower intakes meet the bumper and all 73 bars meet their backing.")


def main():
    if not bpy.app.background:
        raise RuntimeError("Run this check in a separate background Blender process.")
    vehicles = Path(__file__).resolve().parents[1] / "vehicles"
    check_car(vehicles / "porsje_911_turbo86.glb", "Turbo carpet floor")
    check_car(vehicles / "bentli_continentale.glb", "Continentale carpet floor")


if __name__ == "__main__":
    main()
