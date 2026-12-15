"""Pressed cab volumes with rounded corners and controlled broad-panel normals."""
import math
import bpy
from build_vehicles import profile_loft


def plan(width, depth, radius, y_center):
    points=[]
    for x,y,start in ((width/2-radius,depth/2-radius,0),(-width/2+radius,depth/2-radius,90),
                       (-width/2+radius,-depth/2+radius,180),(width/2-radius,-depth/2+radius,270)):
        for i in range(9):
            a=math.radians(start+90*i/8)
            points.append((x+radius*math.cos(a),y_center+y+radius*math.sin(a)))
    return points


def controlled_normals(obj):
    # Preserve the longitudinal curvature but stop cap normals bleeding into panels.
    obj.data.set_sharp_from_angle(angle=math.radians(50))
    mod=obj.modifiers.new('Pressed panel highlight normals','WEIGHTED_NORMAL')
    mod.mode='FACE_AREA';mod.keep_sharp=True;mod.weight=50
    bpy.context.view_layer.objects.active=obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return obj


def lower_cab(paint, root):
    rings=[]
    for z,width,depth,radius in ((1.035,2.19,2.08,.22),(1.075,2.30,2.18,.23),
                                 (1.15,2.35,2.23,.245),(1.38,2.36,2.24,.25),
                                 (1.78,2.36,2.24,.25),(1.98,2.36,2.24,.24),
                                 (2.035,2.35,2.23,.22),(2.065,2.31,2.19,.20)):
        rings.append([(x,y,z) for x,y in plan(width,depth,radius,-2.84)])
    return controlled_normals(profile_loft('Cab pressed lower shell',rings,paint,root,unwrap=True))


def roof(paint, root):
    rings=[]
    for z,width,depth,radius in ((3.00,2.28,2.05,.12),(3.035,2.31,2.09,.15),
                                 (3.13,2.31,2.09,.18),(3.245,2.23,1.99,.20),
                                 (3.29,2.12,1.88,.22),(3.31,1.60,1.50,.25),
                                 (3.315,.60,.50,.15)):
        rings.append([(x,y,z) for x,y in plan(width,depth,radius,-2.74)])
    return controlled_normals(profile_loft('Cab roof fairing',rings,paint,root,unwrap=True))
