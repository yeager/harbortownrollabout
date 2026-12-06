"""Build smooth garment and face profiles in metres with Blender."""
import bpy
import math
from pathlib import Path

root = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)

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
    smooth.levels = 2
    bpy.ops.wm.obj_export(filepath=str(root / 'characters' / (name + '.obj')),
                          export_selected_objects=True, export_materials=bool(mesh.materials))

# Shape the hips, waist, rib cage and shoulder girdle separately. The section
# centres trace lumbar lordosis and upper-back curvature in profile.
sculpt("Jacket", [(-.36,.166,.117,-.004),(-.35,.181,.126,-.005),
                  (-.335,.179,.124,-.006),(-.324,.185,.131,-.009),
                  (-.29,.185,.133,-.012),(-.21,.171,.124,-.006),
                  (-.13,.159,.112,.006),(-.04,.169,.117,.012),
                  (.07,.187,.135,.006),(.115,.197,.142,.001),(.16,.204,.140,-.007),
                  (.217,.220,.128,-.012),(.252,.218,.115,-.009),
                  (.275,.202,.108,-.004),(.302,.143,.098,.002),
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
                   (.16,.093,.106,.007),(.264,.105,.116,.002),
                   (.334,.105,.114,-.006),(.37,.090,.099,-.006)], folds=[
                       (-.052,.037,.021,.010,1), (-.005,.028,-.018,-.006,1),
                       (.052,.035,.023,.007,-1),
                   ])
# A tapered wrist, forearm and elbow separate the biceps from the deltoid.
sculpt("Sleeve", [(-.3546875,.042,.044,.025),(-.3263125,.047,.049,.024),
                  (-.311,.046,.048,.024),(-.297,.051,.056,.021),
                  (-.2695625,.050,.054,.021),(-.198,.055,.063,.017),
                  (-.1135,.061,.068,.011),(-.044,.053,.058,-.004),
                  (.0070938,.060,.072,-.015),(.075,.063,.068,-.006),
                  (.153,.070,.078,.005),(.230,.073,.080,.002),
                  (.280,.074,.082,0),(.315,.065,.076,0),
                  (.339,.044,.060,0),(.350,.022,.038,0)], folds=[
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
