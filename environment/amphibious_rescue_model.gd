extends RefCounted
## Generic 8x8 amphibious rescue vehicle. Forward is local -Z.
## The paddle tires propel the hull in water; there is no separate propeller.

const ORANGE := Color("#d65e24")
const DARK := Color("#303737")
const RUBBER := Color("#242a2b")
const STEEL := Color("#899493")
const YELLOW := Color("#e6bc42")
const GLASS := Color(.30,.48,.52,.34)

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Amphibious rescue vehicle"
	var machine: Node3D = yard._pivot(root,"Rescue hull chassis",Vector3.ZERO)
	var source := preload("res://vehicles/amphibious_rescue_hull.glb").instantiate()
	var original := source.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var hull := MeshInstance3D.new()
	hull.name = "Dished watertight hull"
	hull.mesh = original.mesh
	hull.position = Vector3(0,.85,0)
	hull.material_override = yard._cover_enamel(ORANGE,.44)
	machine.add_child(hull)
	source.free()
	# Upper rim, conspicuity tape and the reinforced bow.
	for side in [-1,1]:
		yard._box(machine,"Gunwale rail",Vector3(.095,.12,3.54),Vector3(side*1.04,1.26,.14),DARK)
		yard._box(machine,"Reflective side stripe",Vector3(.025,.105,3.26),Vector3(side*1.061,1.10,.10),YELLOW)
		yard._shaft(machine,"Bow rail",Vector3(side*.58,1.27,-2.16),Vector3(side*1.03,1.27,-1.62),.045,DARK)
		yard._box(machine,"Rear reflector",Vector3(.20,.12,.06),Vector3(side*.78,1.10,2.10),Color("#b43423"))
		yard._box(machine,"Headlamp mount",Vector3(.30,.20,.12),Vector3(side*.57,1.20,-2.13),DARK)
		yard._box(machine,"Headlamp lens",Vector3(.24,.14,.035),Vector3(side*.57,1.20,-2.20),Color("#ede4c2"))
		yard._cylinder(machine,"Tie-down eye base",.065,.08,Vector3(side*.87,1.33,1.88),STEEL,Vector3.UP)
	# Deck surfaces sit on the hull, leaving the passenger bay unobstructed.
	yard._box(machine,"Non-slip footwell",Vector3(1.86,.035,3.25),Vector3(0,1.294,.10),DARK)
	for i in 12:
		yard._box(machine,"Deck grip rib",Vector3(1.78,.018,.025),Vector3(0,1.318,-1.42+i*.27),RUBBER)
	yard._box(machine,"Bow winch base",Vector3(.74,.12,.36),Vector3(0,1.31,-1.89),DARK)
	yard._cylinder(machine,"Winch drum",.11,.58,Vector3(0,1.43,-1.89),STEEL,Vector3.RIGHT)
	for side in [-1,1]:
		yard._cylinder(machine,"Winch end",.15,.09,Vector3(side*.31,1.43,-1.89),DARK,Vector3.RIGHT)
	# Four-post roll protection, with a small weather canopy over the cab.
	for side in [-1,1]:
		for z in [-1.62,1.74]:
			yard._shaft(machine,"Roll protection post",Vector3(side*.94,1.28,z),Vector3(side*.88,2.48,z+.08),.055,DARK)
		yard._shaft(machine,"Upper side rail",Vector3(side*.88,2.48,-1.54),Vector3(side*.88,2.48,1.82),.052,DARK)
		yard._shaft(machine,"Rear diagonal brace",Vector3(side*.94,1.37,1.72),Vector3(side*.88,2.44,1.12),.040,DARK)
	for z in [-1.54,1.82]:
		yard._shaft(machine,"Roll crossbar",Vector3(-.88,2.48,z),Vector3(.88,2.48,z),.052,DARK)
	var canopy: MeshInstance3D = yard._box(machine,"Cab sun canopy",Vector3(1.94,.09,1.37),Vector3(0,2.51,-.99),ORANGE)
	yard._round_lift_panel(canopy,.04)
	for side in [-1,1]:
		yard._box(machine,"Work lamp housing",Vector3(.22,.15,.15),Vector3(side*.64,2.45,-1.72),DARK)
		yard._box(machine,"Work lamp glass",Vector3(.17,.11,.025),Vector3(side*.64,2.45,-1.80),Color("#e9dfbc"))
	yard._cylinder(machine,"Beacon base",.095,.055,Vector3(.77,2.58,-.48),DARK,Vector3.UP)
	yard._cylinder(machine,"Amber beacon",.075,.14,Vector3(.77,2.67,-.48),YELLOW,Vector3.UP)
	var glass: StandardMaterial3D = yard.city._material(GLASS,.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_BACK
	var screen: MeshInstance3D = yard._box(machine,"Windshield",Vector3(1.72,.91,.018),Vector3(0,1.99,-1.62),GLASS)
	screen.rotation.x = .18
	screen.material_override = glass
	yard._shaft(machine,"Wiper arm",Vector3(-.30,1.57,-1.72),Vector3(.03,2.02,-1.64),.018,DARK)
	yard._shaft(machine,"Wiper blade",Vector3(-.20,2.02,-1.66),Vector3(.26,2.02,-1.66),.022,RUBBER)
	for x in [-.48,.48]:
		var pad: MeshInstance3D = yard._box(machine,"Seat cushion",Vector3(.52,.14,.54),Vector3(x,1.36,-.92),RUBBER)
		yard._round_lift_panel(pad,.06)
		var back: MeshInstance3D = yard._box(machine,"Seat back",Vector3(.52,.46,.13),Vector3(x,1.59,-.65),RUBBER)
		yard._round_lift_panel(back,.06)
		back.rotation.x = .12
		for side in [-1,1]:
			var bolster: MeshInstance3D = yard._box(machine,"Side bolster",Vector3(.08,.35,.12),Vector3(x+side*.21,1.60,-.71),RUBBER)
			yard._round_lift_panel(bolster,.038)
			bolster.rotation.x = back.rotation.x
	var seat := Marker3D.new()
	seat.position = Vector3(-.48,1.43,-.92)
	machine.add_child(seat)
	var boarding := Marker3D.new()
	boarding.position = Vector3(-1.68,0,-.92)
	machine.add_child(boarding)
	var console: MeshInstance3D = yard._box(machine,"Control console",Vector3(.71,.22,.28),Vector3(-.48,1.55,-1.45),DARK)
	yard._round_lift_panel(console,.04)
	yard._box(machine,"Console mount",Vector3(.42,.16,.22),Vector3(-.48,1.38,-1.45),DARK)
	var steering: Node3D = yard._pivot(machine,"Steering handlebar",Vector3(-.48,1.73,-1.40))
	yard._shaft(steering,"Handlebar stem",Vector3(0,-.24,0),Vector3.ZERO,.045,STEEL)
	yard._shaft(steering,"Handlebar",Vector3(-.33,0,0),Vector3(.33,0,0),.026,STEEL)
	var grip_left := Marker3D.new()
	var grip_right := Marker3D.new()
	grip_left.position = Vector3(-.28,0,0)
	grip_right.position = Vector3(.28,0,0)
	steering.add_child(grip_left)
	steering.add_child(grip_right)
	for side in [-1,1]:
		yard._cylinder(steering,"Rubber grip",.042,.16,Vector3(side*.28,0,0),RUBBER,Vector3.RIGHT)
	# Rear stretcher on raised supports with straps and carry handles.
	var stretcher: Node3D = yard._pivot(machine,"Rescue stretcher",Vector3(0,1.48,.91))
	for side in [-1,1]:
		yard._shaft(stretcher,"Stretcher pole",Vector3(side*.33,0,-.92),Vector3(side*.33,0,.92),.031,STEEL)
		for z in [-.58,.58]:
			yard._box(machine,"Stretcher mount",Vector3(.13,.19,.16),Vector3(side*.33,1.39,.91+z),DARK)
	yard._box(stretcher,"Stretcher sling",Vector3(.62,.055,1.48),Vector3(0,.005,0),YELLOW)
	for z in [-.46,.46]:
		yard._box(stretcher,"Patient strap",Vector3(.66,.035,.075),Vector3(0,.05,z),DARK)
	var banks: Array[WheelBank] = []
	for side in [-1,1]:
		var template := _wheel(yard,side)
		banks.append(WheelBank.new(machine,template,side))
		template.free()
	for part in [machine,steering,stretcher]:
		_batch_fixed(part)
	return {"machine":machine,"boarding":boarding,"seat":seat,"steering":steering,
		"banks":banks,"grip_left":grip_left,"grip_right":grip_right,"stretcher":stretcher}

# The four fixed axles on each side share a drive speed and tread direction.
class WheelBank:
	const AXLES := [-1.60,-.54,.54,1.60]
	const RADIUS := .48
	var x: float
	var angle := 0.0
	var meshes: Array[MultiMesh] = []
	var offsets: Array[Transform3D] = []

	func _init(machine: Node3D, template: Node3D, side: int) -> void:
		x = side * 1.19
		for part: MeshInstance3D in template.get_children():
			var batch := MultiMeshInstance3D.new()
			batch.name = "Paddle wheels"
			var instances := MultiMesh.new()
			instances.transform_format = MultiMesh.TRANSFORM_3D
			instances.mesh = part.mesh
			instances.instance_count = AXLES.size()
			batch.multimesh = instances
			batch.material_override = part.material_override
			meshes.append(instances)
			offsets.append(part.transform)
			machine.add_child(batch)
		roll(0.0)

	func roll(travel: float) -> void:
		angle = wrapf(angle - travel/RADIUS, -PI, PI)
		var rotation := Basis(Vector3.RIGHT,angle)
		for i in meshes.size():
			var pose := Transform3D(rotation,Vector3.ZERO) * offsets[i]
			for axle in AXLES.size():
				pose.origin = Vector3(x,RADIUS,AXLES[axle])
				meshes[i].set_instance_transform(axle,pose)

func _wheel(yard: Node3D, side: int) -> Node3D:
	var wheel := Node3D.new()
	wheel.name = "Paddle wheel"
	var rubber: StandardMaterial3D = yard.city._material(RUBBER,.8)
	var alloy: StandardMaterial3D = yard.city._material(STEEL,.39).duplicate()
	alloy.metallic = .65
	for scene in [preload("res://vehicles/rescue_tire.glb"), preload("res://vehicles/rescue_rim.glb")]:
		var root: Node3D = scene.instantiate()
		var part := MeshInstance3D.new()
		part.mesh = root.find_children("*","MeshInstance3D",true,false)[0].mesh
		root.free()
		part.material_override = rubber if wheel.get_child_count() == 0 else alloy
		if side < 0: part.rotation.y = PI
		wheel.add_child(part)
	# Keep the chevrons facing the same way on both banks.
	for i in 20:
		var a := TAU*i/20
		for half in [-1,1]:
			var tread: MeshInstance3D = yard._box(wheel,"Paddle tread",Vector3(.213,.065,.09),
				Vector3(half*.092,cos(a)*.438,sin(a)*.438),RUBBER)
			tread.basis = Basis(Vector3.RIGHT,a)*Basis(Vector3.UP,half*.38)
			tread.material_override = rubber
	_batch_fixed(wheel)
	return wheel

func _batch_fixed(parent: Node3D) -> void:
	# Batch fixed opaque surfaces while preserving moving children and glazing.
	var groups := {}
	for child in parent.get_children():
		if not child is MeshInstance3D or child.get_child_count() != 0: continue
		var part := child as MeshInstance3D
		var finish := part.material_override as StandardMaterial3D
		if finish == null or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED: continue
		if not groups.has(finish): groups[finish] = []
		groups[finish].append(part)
	for finish in groups:
		var parts: Array = groups[finish]
		if parts.size() < 2: continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in parts:
			for i in part.mesh.get_surface_count():
				surface.append_from(part.mesh, i, part.transform)
		var batch := MeshInstance3D.new()
		batch.name = "Fixed finish batch"
		batch.mesh = surface.commit()
		batch.material_override = finish
		parent.add_child(batch)
		for part: MeshInstance3D in parts: part.free()
