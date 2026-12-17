extends RefCounted
## Open rolled wall, inward-facing lining and annular machined seats.
const Head=preload("res://vehicles/dished_tank_head.gd")
static var rings:Dictionary={}
static var inside:CylinderMesh
static func build(builder,parent:Node3D) -> void:
	var outer:=builder._cylinder(parent,"Vacuum tank",1.01,5.55,Vector3(0,2.16,1.10),Color.WHITE,Vector3.BACK) as MeshInstance3D
	# The builder's shared cylinder must not be modified for other equipment.
	outer.mesh=outer.mesh.duplicate();outer.mesh.cap_top=false;outer.mesh.cap_bottom=false
	if inside==null:
		inside=CylinderMesh.new();inside.top_radius=.990;inside.bottom_radius=.990;inside.height=5.55
		inside.radial_segments=24;inside.rings=0;inside.cap_top=false;inside.cap_bottom=false;inside.flip_faces=true
	var lining:=MeshInstance3D.new();lining.name="Vacuum tank inner wall";lining.mesh=inside
	lining.position=outer.position;lining.quaternion=outer.quaternion;parent.add_child(lining)
	var steel:StandardMaterial3D=builder.city._material(Color("#78878a"),.66);steel.metallic=.63;lining.material_override=steel
	annulus(builder,parent,"Tank flange",1.020,.922,.10,Vector3(0,2.16,3.88),Color("#aebac1"))
	annulus(builder,parent,"Door gasket",.965,.922,.018,Vector3(0,2.16,3.9265),Color("#252d30"))

static func annulus(builder,parent:Node3D,label:String,outer:float,inner:float,depth:float,at:Vector3,color:Color) -> MeshInstance3D:
	var key:=Vector3(outer,inner,depth)
	if not rings.has(key):
		rings[key]=Head.lathe(PackedVector2Array([Vector2(inner,-depth*.5),Vector2(outer,-depth*.5),Vector2(outer,depth*.5),Vector2(inner,depth*.5),Vector2(inner,-depth*.5)]))
	var ring:=MeshInstance3D.new();ring.name=label;ring.mesh=rings[key];ring.position=at
	ring.material_override=builder.city._material(color,.62);parent.add_child(ring)
	ring.set_meta("bore_radius",inner);return ring
