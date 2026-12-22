"""Generate shared right-hand meshes with Blender.

Run blender -b -P tools/build_hands.py -- --relaxed-only to update the walking hand.
"""
from math import cos, exp, radians, sin, tau
from pathlib import Path
from shutil import copyfile
from tempfile import TemporaryDirectory
import sys

ROOT = Path(__file__).resolve().parents[1]
CHARACTERS = ROOT / "characters"
FINGERS = ((-.026,.054,.010,-.005),(-.007,.061,.011,-.008),
           (.013,.055,.010,-.011),(.031,.043,.008,-.014))


def build_hand(gripping, running=False, directory=CHARACTERS):
    vertices, faces, uvs = [], [], []
    island = 0

    def loft(sections):
        nonlocal island
        first = len(vertices) + 1
        first_uv = len(uvs) + 1
        sides = 12
        column, row_offset = island % 3 / 3, island // 3 / 2
        island += 1
        for x, y, z, width, depth in sections:
            for step in range(sides):
                angle = tau * step / sides
                vertices.append((x + width*cos(angle), y, z + depth*sin(angle)))
        # Give each tube a separate strip and each end cap a separate island.
        uv_stride = sides + 1
        for row in range(len(sections)):
            for step in range(uv_stride):
                uvs.append((column + .014 + .302 * step / sides,
                            row_offset + .146 + .335 * row / (len(sections)-1)))
        for row in range(len(sections)-1):
            for step in range(sides):
                a = first + row*sides + step
                b = first + row*sides + (step+1)%sides
                uv = first_uv + row*uv_stride + step
                faces.append(((a,uv),(b,uv+1),(b+sides,uv+uv_stride+1),(a+sides,uv+uv_stride)))
        for end, vertex_start in enumerate((first, first+(len(sections)-1)*sides)):
            uv_start = len(uvs) + 1
            for step in range(sides):
                angle = tau * step / sides
                uvs.append((column + .076 + .148*end + .052*cos(angle),
                            row_offset + .071 + .052*sin(angle)))
            order = range(sides) if end else range(sides-1,-1,-1)
            faces.append(tuple((vertex_start+step,uv_start+step) for step in order))

    # Palm faces the thigh. Separate knuckles place the index toward the front.
    loft([(0,.073,0,.019,.024),(0,.054,0,.021,.027),(0,.043,0,.024,.031),
          (.004,.025,-.002,.024,.037),(.005,.010,.001,.025,.040),
          (.002,-.002,.003,.023,.040),(0,-.009,.002,.020,.039),
          (0,-.019,.004,.014,.034)])
    for z, length, radius, knuckle_y in FINGERS:
        if gripping:
            curl = .036 + (z+.026)*.09
            loft([(0,knuckle_y,z,radius,radius),(.002,-.023,z,radius,radius),
                  (-curl*.28,-.015-length*.60,z,radius*.98,radius),
                  (-curl*.63,-.014-length*.82,z,radius*.83,radius*.92),
                  (-curl*.91,-.012-length*.89,z-.001,radius*.79,radius*.80),
                  (-curl,-.011-length*.85,z-.002,.004,.005)])
            continue
        spread = z * (.03 if running else .10)
        curl = .032 + (z+.026)*.23 if running else .010 + (z+.026)*.16
        if running:
            length *= .72
        loft([(0,knuckle_y,z,radius,radius),
              (.002,-.023,z,radius*1.04,radius),
              (-curl*.22,-.015-length*.48,z+spread,radius*.85,radius*.88),
              (-curl*.45,-.015-length*.65,z+spread,radius*.91,radius*.90),
              (-curl*.80,-.015-length*.86,z+spread,radius*.73,radius*.79),
              (-curl*.94,-.015-length*.95,z+spread,radius*.67,radius*.73),
              (-curl,-.016-length,z+spread,radius*.54,radius*.61),
              (-curl-.001,-.018-length,z+spread,.002,.003)])
    loft([(-.004,.032,-.026,.015,.014),(-.012,.017,-.038,.014,.014),
          (-.020,.005,-.044,.013,.012),(-.026,-.004,-.043,.010,.011),
          (-.029,-.014,-.040,.009,.010),(-.031,-.018,-.038,.007,.008),
          (-.032,-.021,-.037,.003,.004)])
    name = 'GrippingHand' if gripping else ('RunningHand' if running else 'RelaxedHand')
    target = directory / (name+'.obj')
    with target.open('w') as out:
        out.write('mtllib HandSkin.mtl\no '+name+'\nusemtl HandSkin\ns 1\n')
        for point in vertices:
            out.write('v %.6f %.6f %.6f\n' % point)
        for u, v in uvs:
            out.write(f'vt {u:.6f} {v:.6f}\n')
        for face in faces:
            out.write('f '+' '.join(f'{vertex}/{uv}' for vertex, uv in face)+'\n')


def shape_hand_back(mesh):
    for vertex in mesh.vertices:
        outward, height, depth = vertex.co
        dorsal_weight = min(1.0, max(0.0, (outward - .008) / .012))
        hand_relief = 0.0
        fingertip_relief = 0.0
        for finger, length, radius, knuckle in FINGERS:
            drift = finger * (.75 + .25 * max(0.0, 1 - height/.033))
            line = exp(-((depth - drift) / (radius*.41))**2)
            tendon = .00135 * exp(-((height - .014) / .019)**2)
            joint = .0024 * exp(-((height - knuckle + .004) / .008)**2)
            hand_relief += line * (tendon + joint)
            # Broaden the flattened dorsal pad at each curled fingertip.
            curl = .010 + (finger + .026)*.16
            tip = -.015 - length*.87
            nail_weight = exp(-((height-tip)/.0055)**4 - ((depth-finger*1.10)/(radius*.51))**4)
            nail_weight *= min(1.0, max(0.0, (outward + curl*.80)/.003))
            fingertip_relief += .0009 * nail_weight
        vertex.co.x += dorsal_weight * hand_relief + fingertip_relief


def nail_profile(point, margin=1.0):
    outward, height, depth = point
    for finger, length, radius, _ in FINGERS:
        curl = .010 + (finger + .026) * .16
        tip = -.015 - length * .89
        # The nail plate has straighter sides and rounder corners than an ellipse.
        if (outward > -curl * .80 and
                abs((height - tip) / (.0048 * margin))**3
                + abs((depth - finger * 1.10) / (radius * .50 * margin))**3 < 1):
            return True
    return (outward < 0 and
            abs((height + .015) / (.0046 * margin))**3
            + abs((depth + .039) / (.0044 * margin))**3 < 1)


def assign_nail_surfaces(mesh, finish):
    mesh.materials.append(finish)
    for face in mesh.polygons:
        if face.normal.x >= .40 and nail_profile(face.center):
            face.material_index = 1


def refine_nail_contours(mesh):
    import bmesh

    surface = bmesh.new()
    surface.from_mesh(mesh)
    edges = [edge for edge in surface.edges
             if all(vertex.normal.x >= .35 for vertex in edge.verts)
             and nail_profile((edge.verts[0].co + edge.verts[1].co) * .5, 1.35)]
    bmesh.ops.subdivide_edges(surface, edges=edges, cuts=1, use_grid_fill=True)
    bmesh.ops.triangulate(surface, faces=list(surface.faces))
    surface.to_mesh(mesh)
    surface.free()
    mesh.update()


def finish_hand(gripping=False, running=False):
    import bpy

    with TemporaryDirectory() as temporary:
        source = Path(temporary)
        copyfile(CHARACTERS / "HandSkin.mtl", source / "HandSkin.mtl")
        build_hand(gripping, running, directory=source)
        name = "GrippingHand" if gripping else ("RunningHand" if running else "RelaxedHand")
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.wm.obj_import(filepath=str(source / (name+".obj")))
        hand = bpy.context.selected_objects[0]
        bpy.context.view_layer.objects.active = hand
        # Fuse palm, knuckles and thumb into a continuous skin surface.
        hand.data.remesh_voxel_size = .00110
        bpy.ops.object.voxel_remesh()
        soften = hand.modifiers.new("Soften finger webbing", "SMOOTH")
        soften.factor = .55
        soften.iterations = 5
        bpy.ops.object.modifier_apply(modifier=soften.name)
        relaxed = not gripping and not running
        if relaxed:
            shape_hand_back(hand.data)
        reduce = hand.modifiers.new("Walking mesh", "DECIMATE")
        reduce.ratio = min(1.0, (2700 if relaxed else 1600) / (2 * len(hand.data.polygons)))
        bpy.ops.object.modifier_apply(modifier=reduce.name)
        if relaxed:
            refine_nail_contours(hand.data)
        bpy.ops.object.shade_smooth()
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=radians(55), island_margin=.025)
        bpy.ops.object.mode_set(mode="OBJECT")
        if relaxed:
            assign_nail_surfaces(hand.data, bpy.data.materials.new("NailPlate"))
        # Export both surface groups with Godot's Y-up orientation.
        target = source / (name+".obj")
        bpy.ops.wm.obj_export(filepath=str(target), export_selected_objects=True,
                              export_materials=True)
        geometry = target.read_text().splitlines()
        geometry = ["mtllib HandSkin.mtl" if line.startswith("mtllib ") else line
                    for line in geometry]
        (CHARACTERS / target.name).write_text("\n".join(geometry) + "\n")


if __name__ == '__main__':
    finish_hand()
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if "--relaxed-only" not in arguments:
        finish_hand(True)
        finish_hand(False, running=True)
