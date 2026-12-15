"""Open, split-windscreen conventional cab; fictional Peterbild, Blender metres."""
import math
import bmesh
import bpy
from mathutils import Vector
import build_vehicles as v
from build_camping_models import unwrap_body
from truck_cab_glazing import contour, frame, glazing
from truck_pressed_panels import controlled_normals


def join(parts, name):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in parts:obj.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join();bpy.context.object.name=name
    return bpy.context.object


def pipe_mesh(name, points, radius, finish, root, closed=False):
    v.pipe(name,points,radius,finish,root,closed=closed)
    obj=bpy.data.objects[name]
    bpy.ops.object.select_all(action='DESELECT');obj.select_set(True)
    bpy.context.view_layer.objects.active=obj;bpy.ops.object.convert(target='MESH')
    obj=bpy.context.object
    bm=bmesh.new();bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.000001)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(obj.data);bm.free();obj.data.update()
    unwrap_body(obj)
    return obj


def build(model):
    cab=model.box('Driver cab',(0,-.52,2.235),(2.12,1.26,1.86),bevel=.095)
    # The upper cowl and windshield lean back; keep the original foot/sill envelope.
    for vertex in cab.data.vertices:
        world=cab.matrix_world@vertex.co
        world.y += .12*max(0,world.z-2.42)*max(0,min(1,(-world.y-.75)/.25))
        vertex.co=cab.matrix_world.inverted()@world
    def cut(obj):
        modifier=cab.modifiers.new('Actual cab aperture','BOOLEAN')
        modifier.operation='DIFFERENCE';modifier.solver='EXACT';modifier.object=obj
        bpy.context.view_layer.objects.active=cab;bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(obj,do_unlink=True)
    cut(v.cube('Temporary cabin void',(0,-.52,2.25),(1.94,1.08,1.77),v.DARK,.03))
    from peterbild_doors import side_point, clean_panel, build as build_doors
    glass=v.material('Peterbild laminated cab glass',(.12,.21,.25),.02,.18)
    shader=next(n for n in glass.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    shader.inputs['Alpha'].default_value=.28
    glass.use_backface_culling=True
    for side in (-1,1):
        cx=side*.461
        def wind(u,z,d):return (cx+u,-1.172+.12*(z-2.42)+d,z)
        hole=contour(-.43,.43,2.425,3.075,.035)
        cut(v.profile_loft('Temporary windshield cutter',[[wind(u,z,d) for u,z in hole] for d in (-.20,.20)],v.DARK,None))
        outer=contour(-.46,.46,2.395,3.105,.050)
        inner=contour(-.415,.415,2.44,3.06,.028)
        frame('Peterbild windshield rubber seal',outer,inner,wind,0,.026,v.RUBBER,model.root)
        glazing('Two-piece windscreen',inner,wind,.008,glass,model.root)
        def lateral(u,z,d):
            return side_point(side,u,z,d)
        side_hole=contour(-.96,-.13,2.40,2.96,.045)
        cut(v.profile_loft('Temporary door aperture cutter',[[lateral(u,z,d) for u,z in side_hole] for d in (-.20,.20)],v.DARK,None))
        outer=contour(-.985,-.105,2.375,2.985,.055)
        inner=contour(-.945,-.145,2.415,2.945,.035)
        frame('Peterbild door glass weatherstrip',outer,inner,lateral,0,.025,v.RUBBER,model.root)
        glazing('Cab window',inner,lateral,.008,glass,model.root)
    build_doors(model,cab,join)
    clean_panel(cab)
    unwrap_body(cab);controlled_normals(cab)
    vinyl=v.material('Peterbild woven seat fabric',(.055,.067,.078),0,.76)
    supports=[];upholstery=[]
    # Godot's road-model half-turn makes Blender +X the left-hand driving side.
    for side in (1,-1):
        x=side*.52
        anchor=bpy.data.objects.new('Peterbild footwell anchor',None)
        bpy.context.collection.objects.link(anchor);anchor.parent=model.root;anchor.location=(x,-.88,1.62)
        model.box('Peterbild seat cushion',(x,-.63,1.97),(.47,.47,.12),vinyl,.05)
        upholstery.append(model.box('Peterbild seat back',(x,-.34,2.29),(.46,.13,.61),vinyl,.05))
        upholstery.append(model.box('Peterbild head restraint',(x,-.34,2.68),(.29,.13,.18),vinyl,.04))
        supports.append(model.box('Peterbild seat pedestal',(x,-.63,1.6375),(.30,.34,.545),v.DARK,.025))
        supports.append(model.box('Peterbild footwell platform',(x,-.88,1.60),(.65,.42,.04),v.DARK,.012))
    join(upholstery,'Peterbild seat backs and head restraints')
    supports.append(model.box('Peterbild dashboard pad',(0,-1.025,2.26),(1.78,.20,.16),v.DARK,.035))
    join(supports,'Peterbild interior bases and dashboard')
    centre=Vector((.52,-.935,2.31))
    points=[centre+Vector((.18*math.cos(a),-.6*.18*math.sin(a),.8*.18*math.sin(a))) for a in [math.tau*i/48 for i in range(48)]]
    pipe_mesh('Steering wheel rim',points,.018,v.RUBBER,model.root,closed=True)
    spokes=[]
    for index,a in enumerate((0,math.pi,math.pi*1.5)):
        end=centre+Vector((.15*math.cos(a),-.6*.15*math.sin(a),.8*.15*math.sin(a)))
        spokes.append(pipe_mesh('Peterbild steering spoke '+str(index),[centre,end],.014,v.DARK,model.root))
    hub=model.box('Steering wheel spokes and hub',centre,(.10,.07,.07),v.DARK,.02)
    for spoke in spokes:
        modifier=hub.modifiers.new('Fused steering spoke','BOOLEAN')
        modifier.operation='UNION';modifier.solver='EXACT';modifier.object=spoke
        bpy.context.view_layer.objects.active=hub;bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(spoke,do_unlink=True)
    unwrap_body(hub)
    pipe_mesh('Peterbild steering column',[(centre.x,-1.04,2.10),centre],.027,v.DARK,model.root)
    return cab
