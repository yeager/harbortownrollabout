extends RefCounted
## Generic road–rail maintenance truck. The truck faces local -Z.
## Rail gear and road wheel hubs move independently.

const PAINT := Color("#b5c2bd")
const FRAME := Color("#3d4948")
const YELLOW := Color("#d4a333")
const STEEL := Color("#83918e")
const RUBBER := Color("#272c2a")
const GLASS := Color(.32,.49,.53,.36)

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Road–rail maintenance truck"
	var truck: Node3D = yard._pivot(root, "Road-rail chassis", Vector3.ZERO)
	yard._box(truck, "Ladder frame", Vector3(1.05,.30,6.65), Vector3(0,.82,-.18), FRAME)
	for side in [-1,1]:
		yard._box(truck, "Frame rail", Vector3(.16,.28,6.8), Vector3(side*.48,.86,-.18), FRAME)
		yard._box(truck, "Side tank", Vector3(.46,.51,1.30), Vector3(side*.86,.78,-.56), STEEL)
		for z in [-1.0,-.12]:
			yard._box(truck, "Tank strap", Vector3(.48,.53,.055), Vector3(side*.86,.78,z), FRAME)
		yard._box(truck, "Cab step", Vector3(.43,.11,.80), Vector3(side*1.03,.72,-2.16), STEEL)
		yard._box(truck, "Rear mudguard", Vector3(.55,.14,3.35), Vector3(side*.94,1.52,1.58), FRAME)
		yard._box(truck, "Rear mudflap", Vector3(.49,.53,.055), Vector3(side*.94,.60,3.24), RUBBER)
		yard._box(truck, "Tail light", Vector3(.35,.18,.07), Vector3(side*.94,.96,3.31), Color("#b93b2e"))
	# Cab-over cab with a glazed passenger compartment.
	yard._box(truck, "Cab floor", Vector3(2.14,.20,1.66), Vector3(0,1.18,-2.56), PAINT)
	var cab_scene := preload("res://vehicles/road_rail_cab.glb").instantiate()
	var cab_src := cab_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var cab := MeshInstance3D.new()
	cab.name = "Rounded lower cab"
	cab.mesh = cab_src.mesh
	cab.position = Vector3(0,1.58,-2.55)
	cab.material_override = yard.city._material(PAINT,.42)
	truck.add_child(cab)
	cab_scene.free()
	var bumper_scene := preload("res://vehicles/road_rail_bumper.glb").instantiate()
	var bumper_mesh := (bumper_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).mesh
	bumper_scene.free()
	var front_bumper: MeshInstance3D = yard._box(truck, "Front bumper", Vector3(2.27,.23,.22), Vector3(0,.96,-3.48), FRAME)
	front_bumper.mesh = bumper_mesh
	yard._box(truck, "Radiator grille", Vector3(1.23,.43,.045), Vector3(0,1.58,-3.48), FRAME)
	for i in 4:
		yard._box(truck, "Grille slat", Vector3(1.14,.026,.055), Vector3(0,1.42+i*.10,-3.51), STEEL)
	for side in [-1,1]:
		yard._box(truck, "Headlight", Vector3(.36,.25,.07), Vector3(side*.88,1.48,-3.49), Color("#e7e4c7"))
		yard._box(truck, "Door handle", Vector3(.09,.06,.22), Vector3(side*1.12,1.85,-2.05), FRAME)
		for z in [-3.34,-1.75]:
			yard._box(truck, "Cab pillar", Vector3(.095,1.24,.095), Vector3(side*1.04,2.38,z), PAINT)
		yard._shaft(truck, "Mirror arm", Vector3(side*1.05,2.68,-3.30), Vector3(side*1.37,2.65,-3.38), .034, FRAME)
		yard._box(truck, "Mirror", Vector3(.12,.43,.25), Vector3(side*1.37,2.44,-3.38), FRAME)
	var roof_scene := preload("res://vehicles/tree_spade_cab.glb").instantiate()
	var roof_source := roof_scene.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var roof := MeshInstance3D.new()
	roof.name = "Rounded cab roof"
	roof.mesh = roof_source.mesh
	roof.position = Vector3(0,3.04,-2.55)
	roof.material_override = yard.city._material(PAINT,.42)
	truck.add_child(roof)
	roof_scene.free()
	var glass: StandardMaterial3D = yard.city._material(GLASS,.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	for side in [-1,1]:
		var pane: MeshInstance3D = yard._box(truck, "Door glazing", Vector3(.018,.97,1.48), Vector3(side*1.055,2.37,-2.55), GLASS)
		pane.material_override = glass
	for z in [-3.34,-1.75]:
		var pane: MeshInstance3D = yard._box(truck, "Cab glazing", Vector3(2.00,1.00,.018), Vector3(0,2.38,z), GLASS)
		pane.material_override = glass
	yard._box(truck, "Dashboard", Vector3(1.72,.23,.25), Vector3(0,1.91,-3.17), FRAME)
	yard._box(truck, "Seat cushion", Vector3(.52,.14,.53), Vector3(-.46,1.72,-2.27), RUBBER)
	yard._box(truck, "Seat back", Vector3(.52,.56,.14), Vector3(-.46,1.99,-2.02), RUBBER)
	# Windshield wipers, roof beacon and hand rails remain fixed to the cab.
	for side in [-1,1]:
		yard._shaft(truck, "Wiper arm", Vector3(side*.53,1.94,-3.365), Vector3(side*.31,2.38,-3.365), .016, FRAME)
		yard._shaft(truck, "Wiper blade", Vector3(side*.31-.24,2.38,-3.38), Vector3(side*.31+.24,2.38,-3.38), .019, RUBBER)
		yard._shaft(truck, "Cab grab rail", Vector3(side*1.14,1.63,-1.85), Vector3(side*1.14,2.42,-1.85), .028, STEEL)
	yard._cylinder(truck, "Beacon base", .12,.075,Vector3(.74,3.20,-2.01),FRAME,Vector3.UP)
	yard._cylinder(truck, "Amber beacon", .095,.18,Vector3(.74,3.31,-2.01),Color("#e99522"),Vector3.UP)
	var seat := Marker3D.new()
	seat.position = Vector3(-.46,1.76,-2.27)
	truck.add_child(seat)
	var boarding := Marker3D.new()
	boarding.position = Vector3(-1.48,0,-2.45)
	truck.add_child(boarding)
	var wheel: Node3D = yard._pivot(truck, "Steering wheel", Vector3(-.46,2.08,-2.94))
	wheel.rotation.x = .85
	var rim := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .14
	torus.outer_radius = .18
	rim.mesh = torus
	rim.rotation.x = PI/2
	rim.material_override = yard.city._material(RUBBER)
	wheel.add_child(rim)
	for i in 3:
		var angle := TAU*i/3
		yard._shaft(wheel, "Steering spoke", Vector3.ZERO, Vector3(cos(angle)*.15,sin(angle)*.15,0), .015, FRAME)
	var knuckles: Array[Node3D] = []
	var wheels: Array[Node3D] = []
	for side in [-1,1]:
		var knuckle: Node3D = yard._pivot(truck, "Front steering knuckle", Vector3(side*.98,.48,-1.95))
		knuckles.append(knuckle)
		wheels.append(_wheel(knuckle, yard, Vector3.ZERO, side))
		for z in [1.32]:
			wheels.append(_wheel(truck, yard, Vector3(side*.98,.48,z), side))
	# The road chassis remains complete in both modes. Guide gear swings out
	# beyond each bumper and lowers its flanged wheels onto the rails.
	yard._box(truck,"Maintenance bed",Vector3(2.24,.17,3.54),Vector3(0,1.19,.43),FRAME)
	for side in [-1,1]:
		yard._box(truck,"Tool locker",Vector3(.48,.62,2.63),Vector3(side*.92,1.55,.61),YELLOW)
		for z in [-.22,.63,1.48]:
			yard._box(truck,"Locker door",Vector3(.035,.48,.77),Vector3(side*1.175,1.55,z),PAINT)
			yard._box(truck,"Locker latch",Vector3(.055,.055,.18),Vector3(side*1.20,1.65,z),FRAME)
		yard._shaft(truck,"Bed handrail",Vector3(side*.98,2.02,-.64),Vector3(side*.98,2.02,1.89),.035,STEEL)
		for z in [-.64,.63,1.89]:
			yard._shaft(truck,"Rail stanchion",Vector3(side*.98,1.83,z),Vector3(side*.98,2.02,z),.029,STEEL)
		yard._box(truck,"Rear lamp",Vector3(.28,.15,.06),Vector3(side*.84,1.11,2.22),Color("#b43423"))
	yard._box(truck,"Bed floor",Vector3(1.33,.07,2.84),Vector3(0,1.32,.42),STEEL)
	yard._box(truck,"Equipment chest",Vector3(1.06,.52,.80),Vector3(0,1.61,.12),FRAME)
	for i in 5:
		yard._box(truck,"Bed grip",Vector3(1.25,.025,.04),Vector3(0,1.37,.72+i*.24),FRAME)
	yard._cylinder(truck,"Beacon base",.13,.07,Vector3(.72,3.20,-2.02),FRAME,Vector3.UP)
	yard._cylinder(truck,"Beacon",.10,.18,Vector3(.72,3.32,-2.02),Color("#e99522"),Vector3.UP)
	var rail_wheels: Array[Node3D] = []
	var front_gear := _rail_gear(truck,yard,-2.35,-1,rail_wheels)
	var rear_gear := _rail_gear(truck,yard,2.15,1,rail_wheels)
	for part in [truck,front_gear,rear_gear]:
		_batch_fixed(part)
	var grip_left := Marker3D.new()
	var grip_right := Marker3D.new()
	grip_left.position = Vector3(-.16,0,0)
	grip_right.position = Vector3(.16,0,0)
	wheel.add_child(grip_left)
	wheel.add_child(grip_right)
	return {"machine":truck,"boarding":boarding,"seat":seat,"steering":wheel,
		"wheels":wheels,"knuckles":knuckles,"front_gear":front_gear,"rear_gear":rear_gear,
		"rail_wheels":rail_wheels,"grip_left":grip_left,"grip_right":grip_right}

func _rail_gear(truck: Node3D, yard: Node3D, z: float, side: int, wheels: Array[Node3D]) -> Node3D:
	var gear: Node3D = yard._pivot(truck,"Deployable rail gear",Vector3(0,1.0,z))
	gear.set_meta("deploy_angle",side*.85)
	for x in [-.59,.59]:
		yard._beam(gear,"Guide gear arm",Vector3(x,0,0),Vector3(x,0,side),.15,.17,YELLOW)
		yard._shaft(gear,"Hydraulic ram",Vector3(x,.08,side*.1),Vector3(x,.02,side*.76),.07,STEEL)
	yard._cylinder(gear,"Rail axle",.095,1.64,Vector3(0,0,side),FRAME,Vector3.RIGHT)
	for x in [-.7175,.7175]:
		var wheel: Node3D = yard._pivot(gear,"Flanged rail wheel",Vector3(x,0,side))
		wheel.set_meta("radius",.25)
		yard._cylinder(wheel,"Rail wheel tread",.25,.15,Vector3.ZERO,STEEL,Vector3.RIGHT)
		yard._cylinder(wheel,"Rail flange",.30,.035,Vector3(-signf(x)*.071,0,0),FRAME,Vector3.RIGHT)
		yard._cylinder(wheel,"Axle cap",.10,.19,Vector3.ZERO,YELLOW,Vector3.RIGHT)
		_batch_fixed(wheel)
		wheels.append(wheel)
	return gear

func _wheel(parent: Node3D, yard: Node3D, at: Vector3, side: int) -> Node3D:
	var wheel: Node3D = yard._pivot(parent, "Rolling wheel", at)
	wheel.set_meta("radius", .48)
	yard._cylinder(wheel, "Tyre", .46, .35, Vector3.ZERO, RUBBER, Vector3.RIGHT)
	yard._cylinder(wheel, "Wheel rim", .31, .035, Vector3(side*.18,0,0), STEEL, Vector3.RIGHT)
	yard._cylinder(wheel, "Hub", .15, .10, Vector3(side*.20,0,0), FRAME, Vector3.RIGHT)
	for i in 8:
		var a := TAU*i/8
		yard._cylinder(wheel, "Wheel nut", .026,.035,Vector3(side*.21,cos(a)*.23,sin(a)*.23),FRAME,Vector3.RIGHT)
	# Merge the tyre lugs into the wheel's fixed finish batch.
	for i in 22:
		var a := TAU*i/22
		var lug: MeshInstance3D = yard._box(wheel, "Tyre tread", Vector3(.32,.055,.11), Vector3(0,cos(a)*.455,sin(a)*.455), RUBBER)
		lug.rotation.x = a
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
