"""Build smooth garment and face profiles in metres with Blender."""
import bpy
import math
import sys
import subprocess
import json
from tempfile import TemporaryDirectory
from pathlib import Path

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root / "tools"))
bpy.ops.wm.read_factory_settings(use_empty=True)

def joints():
    """Import Bob's closed, face-local ear, neck and seated hip bridge."""
    with TemporaryDirectory() as work:
        raw = Path(work)/'joints.glb'
        report = json.loads(subprocess.check_output([
            'bob','eval','--json','--scene','--out',raw,root/'tools'/'character_joints.bob'
        ],text=True))
        assert set(report['parts']) == {'Pinna','Neck','Pelvis','UpperSleeve','CuffSleeve'}
        bpy.ops.import_scene.gltf(filepath=str(raw))
    for name, stats in report['parts'].items():
        assert stats['watertight'] and stats['components']==1 and stats['volume']>0
        part = bpy.data.objects[name]
        bpy.ops.object.select_all(action='DESELECT')
        part.select_set(True)
        bpy.context.view_layer.objects.active = part
        bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
        for actual, lo, hi in zip(part.dimensions,stats['bbox_min'],stats['bbox_max']):
            assert abs(actual-(hi-lo))<.00001, (name,actual,lo,hi)
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.remove_doubles(threshold=.000001)
        bpy.ops.uv.smart_project(island_margin=.012)
        bpy.ops.object.mode_set(mode='OBJECT')
        bpy.ops.object.shade_smooth()
        finish = bpy.data.materials.new(name+'Finish')
        finish.diffuse_color = (.55,.32,.20,1) if name in ('Pinna','Neck') else (.16,.19,.23,1)
        part.data.materials.clear()
        part.data.materials.append(finish)
        bpy.ops.wm.obj_export(filepath=str(root / 'characters' / (name+'.obj')),
                              export_selected_objects=True,export_materials=True)

joints()

def sculpt(name, sections, folds=()):
    vertices, faces = [], []
    sides = 32
    for height, width, depth, forward in sections:
        for i in range(sides):
            angle = math.tau * i / sides
            lateral, facing = math.cos(angle), math.sin(angle)
            relief = 0.0
            for center, breadth, slope, amount, side in folds:
                # The crease runs diagonally and fades out around the side seam.
                profile = (height - center - slope * lateral) / breadth
                relief += amount * math.exp(-profile**2) * max(0.0, side * facing)**2
            vertices.append(((width + relief) * lateral, forward + (depth + relief) * facing, height))
    for j in range(len(sections) - 1):
        for i in range(sides):
            a = j * sides + i
            b = j * sides + (i + 1) % sides
            faces.append((a, b, b + sides, a + sides))
    faces.extend([tuple(reversed(range(sides))), tuple(range(len(vertices)-sides, len(vertices)))])
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    for face in mesh.polygons:
        face.use_smooth = True
    if name in ("Jacket", "Trouser", "Sleeve"):
        cloth = bpy.data.materials.new(name + "Fabric")
        cloth.diffuse_color = (.18, .19, .21, 1)
        mesh.materials.append(cloth)
    uv_map = mesh.uv_layers.new(name="UVMap")
    bottom, top = sections[0][0], sections[-1][0]
    for face in mesh.polygons:
        row, column = divmod(face.index, sides)
        if row < len(sections) - 1:
            for loop, (ring, step) in zip(face.loop_indices, (
                (row, column), (row, column + 1),
                (row + 1, column + 1), (row + 1, column),
            )):
                height = sections[ring][0]
                uv_map.uv[loop].vector = (
                    .025 + .70 * step / sides,
                    .025 + .95 * (height - bottom) / (top - bottom),
                )
        else:
            center_v = .25 if face.index == len(faces) - 2 else .75
            for loop in face.loop_indices:
                angle = math.tau * (mesh.loops[loop].vertex_index % sides) / sides
                uv_map.uv[loop].vector = (
                    .86 + .10 * math.cos(angle), center_v + .10 * math.sin(angle),
                )
    if name == "Trainer":
        for label, color in (("Outsole", (.06, .05, .045, 1)),
                             ("Midsole", (.36, .34, .30, 1)),
                             ("Canvas", (.12, .10, .09, 1))):
            material = bpy.data.materials.new(label)
            material.diffuse_color = color
            mesh.materials.append(material)
        for face in mesh.polygons:
            if face.center.z > -.020:
                face.material_index = 2
            elif face.center.z > -.043:
                face.material_index = 1
    smooth = obj.modifiers.new("Tailored contours", 'SUBSURF')
    smooth.levels = 1
    bpy.ops.wm.obj_export(filepath=str(root / 'characters' / (name + '.obj')),
                          export_selected_objects=True, export_materials=bool(mesh.materials))

# Shape the hips, waist, rib cage and shoulder girdle separately. The section
# centres trace lumbar lordosis and upper-back curvature in profile.
sculpt("Jacket", [(-.36,.166,.117,-.004),(-.35,.181,.126,-.005),
                  (-.335,.179,.124,-.006),(-.324,.185,.131,-.009),
                  (-.29,.185,.133,-.012),(-.21,.171,.124,-.006),
                  (-.13,.159,.112,.006),(-.04,.169,.117,.012),
                  (.07,.187,.135,.006),(.115,.197,.142,.001),(.16,.204,.140,-.007),
                  (.217,.222,.131,-.012),(.252,.221,.118,-.009),
                  (.275,.209,.111,-.004),(.302,.151,.101,.002),
                  (.329,.090,.085,.003)], folds=[
                      (-.221,.056,.050,.009,-1), (-.122,.051,-.041,-.005,-1),
                  ])
# Cuff, Achilles, calf, kneecap and thigh; anchor the silhouette
# around the existing ankle, knee and hip joints.
sculpt("Trouser", [(-.38,.059,.062,0),(-.354,.065,.069,.002),
                   (-.337,.062,.065,-.002),
                   (-.30,.055,.061,-.008),(-.23,.063,.078,-.020),
                   (-.158,.085,.098,-.026),(-.095,.079,.086,-.016),
                   (-.054,.067,.071,-.001),(-.018,.072,.077,.014),
                   (.014,.075,.087,.021),(.036,.073,.081,.017),(.060,.078,.084,.013),
                   (.16,.091,.105,.007),(.264,.100,.111,.002),
                   (.322,.101,.114,-.005),(.361,.095,.102,-.007),(.395,.074,.080,-.008)], folds=[
                       (-.052,.037,.021,.010,1), (-.005,.028,-.018,-.006,1),
                       (.052,.035,.023,.007,-1),
                   ])
# A tapered wrist, forearm and elbow separate the biceps from the deltoid.
sculpt("Sleeve", [(-.358,.040,.042,.025),(-.3263125,.047,.049,.024),
                  (-.311,.046,.048,.024),(-.297,.051,.056,.021),
                  (-.2695625,.050,.054,.021),(-.198,.055,.063,.017),
                  (-.1135,.061,.068,.011),(-.066,.055,.061,.001),(-.044,.056,.064,-.006),(-.019,.058,.068,-.011),
                  (.0070938,.060,.072,-.015),(.075,.063,.068,-.006),
                  (.153,.070,.078,.005),(.230,.073,.080,.002),
                  (.280,.076,.085,0),(.315,.071,.080,0),
                  (.340,.056,.065,0),(.357,.029,.041,0)], folds=[
                      (-.071,.035,.025,.007,1), (-.028,.028,-.023,-.005,1),
                      (.034,.040,.021,.008,-1),
                  ])
sculpt("Trainer", [(-.054,.069,.129,.035),(-.049,.079,.141,.035),
                  (-.044,.079,.141,.035),(-.043,.078,.140,.035),
                  (-.040,.080,.143,.035),(-.024,.080,.143,.035),
                  (-.020,.078,.142,.036),(-.017,.076,.139,.036),
                  (.006,.072,.115,.017),(.018,.069,.100,.004),
                  (.042,.064,.083,-.010),(.065,.056,.069,-.012)])
import runpy
build_portrait = runpy.run_path(str(root / 'tools' / 'build_portrait.py'))['build_portrait']
build_portrait(root)
build_portrait(root, alma=True)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(root / 'source_blender' / 'Characters.blend'))
