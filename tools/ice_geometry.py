"""Small indexed meshes for the rink and resurfacer. Coordinates use game axes."""
from math import cos, sin, tau
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
UP = Vector((0, 1, 0))
RIGHT = Vector((1, 0, 0))


def xyz(v):
    return Vector((v[0], -v[2], v[1]))


def attach(item, parent, position):
    bpy.context.collection.objects.link(item)
    item.parent = parent
    item.location = xyz(position)
    return item


def pivot(name, parent=None, at=(0, 0, 0)):
    item = attach(bpy.data.objects.new(name, None), parent, at)
    item.empty_display_size = .08
    return item


def finish(name, metal=0, rough=.42, alpha=1, palette=None):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    surface = next(n for n in nodes if n.type == 'BSDF_PRINCIPLED')
    surface.inputs['Metallic'].default_value = metal
    surface.inputs['Roughness'].default_value = rough
    surface.inputs['Alpha'].default_value = alpha
    if alpha < 1:
        material.surface_render_method = 'BLENDED'
    colour = nodes.new("ShaderNodeVertexColor")
    colour.layer_name = "Finish"
    material.node_tree.links.new(colour.outputs["Color"], surface.inputs["Base Color"])
    if palette:
        # Eight padded tiles keep one surface per joint. G = roughness,
        # B = metallic. R is neutral ambient occlusion.
        image = bpy.data.images.new(name+" ORM", width=64, height=32, alpha=False)
        image.colorspace_settings.name = 'Non-Color'
        pixels = []
        for y in range(32):
            for x in range(64):
                roughness, metallic = palette[y//16*4+x//16][:2]
                pixels.extend((1,roughness,metallic,1))
        image.pixels[:] = pixels
        image.pack()
        texture = nodes.new("ShaderNodeTexImage")
        texture.image = image
        texture.location = (-690, -310)
        separate = nodes.new("ShaderNodeSeparateColor")
        separate.location = (-330, -310)
        links = material.node_tree.links
        links.new(texture.outputs["Color"], separate.inputs[0])
        links.new(separate.outputs[1], surface.inputs["Roughness"])
        links.new(separate.outputs[2], surface.inputs["Metallic"])
        colour.location = (-360, 230)
        material["tiles"] = {c:i for i,(_,_,codes) in enumerate(palette) for c in codes}
    return material


class Batch:
    """One draw surface per rigid assembly. Colour boundaries follow the faces."""

    def __init__(self):
        self.vertices, self.faces, self.colours = [], [], []

    def add(self, vertices, faces, colour):
        first = len(self.vertices)
        self.vertices.extend(vertices)
        for face in faces:
            self.faces.append(tuple(first+i for i in face))
            self.colours.append(colour)

    def loft(self, rings, colour, closed=False):
        count = len(rings[0])
        facets = []
        steps = len(rings)
        for k in range(steps if closed else steps-1):
            a, b = k*count, (k+1) % steps*count
            for i in range(count):
                j = (i+1) % count
                facets.append((a+i, a+j, b+j, b+i))
        if not closed:
            facets.extend([tuple(reversed(range(count))), tuple(range((steps-1)*count, steps*count))])
        self.add([p for ring in rings for p in ring], facets, colour)

    def box(self, at, size, colour, corner=0):
        x, y, z = at
        w, h, d = (s*.5 for s in size)
        c = min(corner, w*.95, d*.95)
        profile = [(-w,-d),(w,-d),(w,d),(-w,d)]
        if c:
            profile = [(a*(w-c+c*cos(t)), b*(d-c+c*sin(t)))
                       for a,b in [(1,1),(-1,1),(-1,-1),(1,-1)]
                       for t in ((0,tau/16,tau/8,tau*3/16,tau/4) if a*b>0
                                 else (tau/4,tau*3/16,tau/8,tau/16,0))]
        self.loft([[(x+i, y+j, z+k) for i,k in profile] for j in [-h,h]], colour)

    def rod(self, a, b, radius, colour, sides=8):
        direction = (Vector(b)-Vector(a)).normalized()
        u = direction.orthogonal().normalized()*radius
        v = direction.cross(u)
        ring = [u*cos(i*tau/sides)+v*sin(i*tau/sides) for i in range(sides)]
        self.loft([[Vector(p)+d for d in ring] for p in [a,b]], colour)

    def ring(self, at, normal, radius, tube, colour, steps=32, sides=8):
        axis = Vector(normal).normalized()
        u = axis.orthogonal().normalized()
        v = axis.cross(u)
        sections = []
        for i in range(steps):
            radial = u*cos(tau*i/steps)+v*sin(tau*i/steps)
            sections.append([Vector(at)+radial*(radius+tube*cos(tau*j/sides))+axis*tube*sin(tau*j/sides)
                             for j in range(sides)])
        self.loft(sections, colour, True)

    def build(self, name, parent, material, origin=(0,0,0), smooth=False):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata([xyz(v)-xyz(origin) for v in self.vertices], [], self.faces)
        mesh.update()
        colours = mesh.color_attributes.new(name="Finish", type="BYTE_COLOR", domain="CORNER")
        for poly, colour in zip(mesh.polygons, self.colours):
            for loop in poly.loop_indices:
                colours.data[loop].color_srgb = tuple(int(colour[i:i+2],16)/255 for i in (0,2,4))+(1,)
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts)>4])
        if smooth:
            for face in bm.faces:
                face.smooth = True
            for edge in bm.edges:
                edge.smooth = edge.calc_face_angle(3.14)<.85
        bm.to_mesh(mesh)
        bm.free()
        mesh.materials.append(material)
        obj = attach(bpy.data.objects.new(name, mesh), parent, (0,0,0))
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=.002)
        bpy.ops.object.mode_set(mode="OBJECT")
        if "tiles" in material:
            # Keep smart-projected islands within the central half of each tile.
            uv = mesh.uv_layers.active.data
            for index, loop in enumerate(mesh.color_attributes["Finish"].data):
                code = "".join(f"{round(c*255):02x}" for c in loop.color_srgb[:3])
                tile = material["tiles"].get(code,0)
                u,v = uv[index].uv
                uv[index].uv = ((tile%4+.25+.5*u)/4,(tile//4+.25+.5*v)/2)
        return obj


def save(name, folder, root):
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = root
    (ROOT/"source_blender").mkdir(exist_ok=True)
    (ROOT/folder).mkdir(exist_ok=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender"/(name+".blend")), compress=True)
    bpy.ops.export_scene.gltf(filepath=str(ROOT/folder/(name+".glb")), export_format="GLB",
                              export_yup=True, export_materials="EXPORT", export_apply=False,
                              export_vertex_color="MATERIAL", export_cameras=False, export_lights=False)
