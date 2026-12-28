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

# Stowed suction extensions clamp to the two reinforcement hoops. The guard
# brackets terminate on the frame rails between the front and rear wings.
static func fit_exterior(builder, model: Node3D, door: Node3D, front: MeshInstance3D) -> void:
	const Fixed = preload("res://scripts/fixed_vehicle_assembly.gd")
	const Frame = preload("res://vehicles/formed_work_frame.gd")
	const LABEL := "Stowed suction pipes and side guards"
	const KEY := "vacuum-side-equipment/v1"
	var enamel := front.get_surface_override_material(1) as StandardMaterial3D
	enamel.albedo_color = Color("#c1d1d6")
	enamel.roughness = .36
	enamel.clearcoat_enabled = true
	enamel.clearcoat = .29
	enamel.clearcoat_roughness = .24
	model.get_node("Vacuum tank").material_override = enamel
	door.get_node("Rear tank door").set_surface_override_material(1, enamel)
	if Fixed.restore_lod_cached(model, LABEL, KEY):
		return
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("#9eabb2")
	steel.metallic = .68
	steel.roughness = .39
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#28343a")
	rubber.roughness = .78
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("#326382")
	paint.roughness = .41
	var parts: Array[MeshInstance3D] = []
	for side in [-1, 1]:
		var x: float = side * 1.126
		var pipe: MeshInstance3D = builder._cylinder(model, "Suction extension", .083, 4.12,
			Vector3(x, 2.16, .76), Color.WHITE, Vector3.BACK)
		pipe.material_override = rubber
		parts.append(pipe)
		for z in [-.98, 2.50]:
			parts.append(Frame._box(builder, model, "Hoop shoe", Vector3(.026, .085, .098),
				Vector3(side * 1.033, 2.16, z), steel))
			var clamp_ring: MeshInstance3D = builder._cylinder(model, "Pipe strap", .094, .078,
				Vector3(x, 2.16, z), Color.WHITE, Vector3.BACK)
			clamp_ring.material_override = paint
			parts.append(clamp_ring)
		for end in [-1, 1]:
			var at := Vector3(x, 2.16, .76 + end * 2.024)
			var socket: MeshInstance3D = builder._cylinder(model, "Cam coupling", .104, .11, at, Color.WHITE, Vector3.BACK)
			socket.material_override = steel
			parts.append(socket)
			for offset in [-1, 1]:
				parts.append(Frame._box(builder, model, "Cam lever", Vector3(.046, .025, .146),
					at + Vector3(0, .107 * offset, -.044 * end), paint))
		for z in [-1.72, .16]:
			parts.append(Frame._box(builder, model, "Guard bearer", Vector3(.567, .061, .07),
				Vector3(side * .71, .81, z), rubber))
			parts.append(Frame._box(builder, model, "Guard post", Vector3(.047, .415, .07),
				Vector3(side * 1.016, .635, z), rubber))
		for y in [.49, .78]:
			parts.append(Frame._box(builder, model, "Side guard rail", Vector3(.052, .114, 2.35),
				Vector3(side * 1.065, y, -.77), steel))
			parts.append(Frame._box(builder, model, "Recessed guard trim", Vector3(.006, .032, 2.30),
				Vector3(side * 1.093, y, -.77), paint))
	Fixed.build_lod_cached(model, parts, LABEL, KEY)
