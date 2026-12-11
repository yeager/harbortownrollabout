"""Check heavy wrecker wheel centres and underlift axes after GLB roundtrip."""
from pathlib import Path
import math
import bpy
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(Path.cwd()/'vehicles/heavy_recovery.glb'))
bpy.context.view_layer.update()
wheels=[o for o in bpy.data.objects if o.name.startswith('Rolling wheel')]
assert len(wheels)==8, len(wheels)
# glTF Y-up -> Blender conversion must restore the source ground and axles.
for wheel in wheels:
    centre=wheel.matrix_world.translation
    assert abs(centre.z-.51)<.025, (wheel.name,tuple(centre))
    assert min(abs(centre.y-y) for y in (-3.37,-1.87,2.1,3.5))<.01
    tires=[o for o in wheel.children_recursive if o.name.startswith('Road tire')]
    assert len(tires)==1, (wheel.name,[o.name for o in tires])
    points=[tires[0].matrix_world@Vector(v) for v in tires[0].bound_box]
    bounds_centre=sum(points,Vector())/8
    assert (bounds_centre-centre).length<.01, (wheel.name,tuple(bounds_centre),tuple(centre))
    assert abs(min(p.z for p in points))<.025, (wheel.name,min(p.z for p in points))
lift=next(o for o in bpy.data.objects if o.name.startswith('Heavy underlift pivot'))
head=next(o for o in lift.children_recursive if o.name.startswith('Underlift crosshead'))
lift.rotation_mode='XYZ'
for degrees in (78,0,10):
    lift.rotation_euler.x=math.radians(degrees)
    bpy.context.view_layer.update()
    position=head.matrix_world.translation
    assert abs(position.x)<.001
    expected=Vector((0,4.5+2.12*math.cos(math.radians(degrees)),.62+2.12*math.sin(math.radians(degrees))))
    assert (position-expected).length<.01, (degrees,tuple(position),tuple(expected))
print('PASS: eight grounded axle-centred wheel pivots; underlift stowed/lowered/raised transforms')
