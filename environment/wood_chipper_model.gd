extends RefCounted
## Generic truck-mounted wood chipper. The truck faces local -Z.
## The feed rollers, hopper and discharge chute are independently movable.

const PAINT := Color("#b5c2bd")
const FRAME := Color("#3d4948")
const YELLOW := Color("#d4a333")
const STEEL := Color("#83918e")
const RUBBER := Color("#272c2a")

const ROLLER_HEIGHTS := [1.32, 2.05]

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Mobile wood chipper"
	var truck: Node3D = yard._pivot(root, "Chipper truck chassis", Vector3.ZERO)
	yard._box(truck, "Ladder frame", Vector3(1.05,.30,6.65), Vector3(0,.82,-.18), FRAME)
	for side in [-1,1]:
		yard._box(truck, "Frame rail", Vector3(.16,.28,6.8), Vector3(side*.48,.86,-.18), FRAME)
		yard._box(truck, "Side tank", Vector3(.46,.51,1.30), Vector3(side*.86,.78,-.56), STEEL)
		for z in [-1.0,-.12]:
			yard._box(truck, "Tank strap", Vector3(.48,.53,.055), Vector3(side*.86,.78,z), FRAME)
		yard._box(truck, "Cab step", Vector3(.43,.11,.54), Vector3(side*1.03,.72,-1.62), STEEL)
		for z in [-1.83,-1.43]:
			yard._box(truck, "Step support", Vector3(.06,.43,.055), Vector3(side*.92,.94,z), STEEL)
		yard._box(truck, "Rear mudguard", Vector3(.55,.14,3.35), Vector3(side*.94,1.52,1.58), FRAME)
		yard._box(truck, "Rear mudflap", Vector3(.49,.53,.055), Vector3(side*.94,.60,3.24), RUBBER)
		yard._box(truck, "Tail light", Vector3(.35,.18,.07), Vector3(side*.94,.96,3.31), Color("#b93b2e"))
	var cab := preload("res://environment/service_truck_cab.gd").build(truck, yard, PAINT)
	for panel in truck.get_children():
		if panel is MeshInstance3D and panel.material_override == yard.box_finishes[PAINT]:
			panel.material_override = cab.enamel
	var knuckles: Array[Node3D] = []
	var wheels: Array[Node3D] = []
	for side in [-1,1]:
		var knuckle: Node3D = yard._pivot(truck, "Front steering knuckle", Vector3(side*.98,.54,-2.56))
		knuckles.append(knuckle)
		wheels.append(_wheel(knuckle, yard, Vector3.ZERO, side))
		for z in [.72,2.15]:
			wheels.append(_wheel(truck, yard, Vector3(side*.98,.54,z), side))
	# The rotor housing is mounted behind the cab on a welded subframe.
	yard._box(truck, "Chipper subframe", Vector3(1.95,.22,4.35), Vector3(0,1.15,.88), FRAME)
	var source := preload("res://vehicles/wood_chipper_housing.glb").instantiate()
	var original := source.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var housing := MeshInstance3D.new()
	housing.name = "Rotor housing"
	housing.mesh = original.mesh
	housing.position = Vector3(0,1.92,1.78)
	var coating := ShaderMaterial.new()
	coating.shader = preload("res://environment/chipper_finish.gdshader")
	housing.material_override = coating
	truck.add_child(housing)
	source.free()
	for side in [-1,1]:
		yard._cylinder(truck, "Rotor bearing", .30,.18,Vector3(side*.96,1.85,1.85),FRAME,Vector3.RIGHT)
		yard._cylinder(truck, "Bearing cap", .13,.20,Vector3(side*1.02,1.85,1.85),STEEL,Vector3.RIGHT)
		# Bridge the gap from the rotor enclosure to the feed roller shafts.
		yard._box(truck, "Feed cheek", Vector3(.10,.98,.76), Vector3(side*.585,1.71,2.88), FRAME)
		for y in ROLLER_HEIGHTS:
			yard._cylinder(truck, "Feed hub", .093,.14,Vector3(side*.595,y,3.12),STEEL,Vector3.RIGHT)
		yard._box(truck, "Service step", Vector3(.40,.07,.87),Vector3(side*1.04,.93,.12),STEEL)
		yard._shaft(truck, "Hydraulic line", Vector3(side*.89,1.30,1.0),Vector3(side*.89,1.32,3.12),.036,RUBBER)
	# Rear feed rollers have independent rotation about their X axes.
	var rollers: Array[Node3D] = []
	var teeth: StandardMaterial3D = yard.city._material(Color("#69625a"), .46)
	teeth.metallic = .62
	teeth.normal_enabled = true
	teeth.normal_texture = preload("res://art/surfaces/machined_normal.png")
	teeth.normal_scale = .25
	preload("res://art/surfaces/model_finish.gd").apply_microfinish(teeth,"brushed")
	for y in ROLLER_HEIGHTS:
		var roller: Node3D = yard._pivot(truck, "Feed roller",Vector3(0,y,3.12))
		yard._cylinder(roller, "Roller drum", .15,1.06,Vector3.ZERO,STEEL,Vector3.RIGHT)
		for i in 8:
			var a := TAU*i/8
			var tooth: MeshInstance3D = yard._box(roller, "Feed tooth",Vector3(1.01,.055,.07),
				Vector3(0,cos(a)*.155,sin(a)*.155),FRAME)
			tooth.rotation.x = a
			tooth.material_override = teeth
		_batch_fixed(roller)
		rollers.append(roller)
	var hopper: Node3D = yard._pivot(truck, "Folding feed hopper",Vector3(0,1.32,3.15))
	var hopper_scene := preload("res://vehicles/wood_chipper_hopper.glb").instantiate()
	var hopper_source := hopper_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var tray := MeshInstance3D.new()
	tray.name = "Formed feed hopper"
	tray.mesh = hopper_source.mesh
	var tray_finish := coating.duplicate() as ShaderMaterial
	tray_finish.set_shader_parameter("hopper", true)
	tray.material_override = tray_finish
	hopper.add_child(tray)
	hopper_scene.free()
	for side in [-1,1]:
		yard._shaft(hopper, "Hopper rim",Vector3(side*.53,.55,0),Vector3(side*1.03,.53,1.60),.04,YELLOW)
		yard._shaft(hopper, "Hopper rear rim",Vector3(side*1.03,-.25,1.60),Vector3(side*1.03,.53,1.60),.04,YELLOW)
		yard._shaft(hopper, "Safety bar arm",Vector3(side*1.03,.42,1.60),Vector3(side*1.03,.65,1.72),.035,FRAME)
	yard._shaft(hopper, "Safety stop bar",Vector3(-1.03,.65,1.72),Vector3(1.03,.65,1.72),.045,Color("#d14b29"))
	var feed := Marker3D.new()
	feed.name = "Feed opening"
	feed.position = Vector3(0,.1,1.46)
	hopper.add_child(feed)
	# Swivelling chip outlet rises from the rotor and bends toward the receiving bin.
	yard._cylinder(truck, "Chute base", .30,.20,Vector3(0,2.51,1.65),FRAME,Vector3.UP)
	var chute: Node3D = yard._pivot(truck, "Discharge swivel",Vector3(0,2.38,1.65))
	var duct_scene := preload("res://vehicles/wood_chipper_duct.glb").instantiate()
	var duct_source := duct_scene.find_child("Duct",true,false) as MeshInstance3D
	var duct := MeshInstance3D.new()
	duct.name = "Bent discharge duct"
	duct.mesh = duct_source.mesh
	var duct_finish: StandardMaterial3D = yard.city._material(Color("#c86227"),.42).duplicate()
	duct_finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	duct.material_override = duct_finish
	chute.add_child(duct)
	duct_scene.free()
	var deflector: Node3D = yard._pivot(chute, "Outlet deflector",Vector3(0,1.46,.92))
	yard._box(deflector, "Deflector plate",Vector3(.58,.065,.47),Vector3(0,.04,.22),YELLOW)
	for side in [-1,1]:
		yard._box(deflector, "Deflector cheek",Vector3(.045,.19,.42),Vector3(side*.27,-.035,.20),YELLOW)
	var discharge := Marker3D.new()
	discharge.name = "Chip outlet"
	discharge.position = Vector3(0,-.04,.47)
	deflector.add_child(discharge)
	for part in [truck,hopper,chute,deflector]:
		_batch_fixed(part)
	return {"truck":truck,"boarding":cab.boarding,"seat":cab.seat,"wheel":cab.wheel,"knuckles":knuckles,
		"wheels":wheels,"hopper":hopper,"rollers":rollers,"chute":chute,"deflector":deflector,
		"feed":feed,"discharge":discharge}

func _wheel(parent: Node3D, yard: Node3D, at: Vector3, side: int) -> Node3D:
	var wheel: Node3D = yard._pivot(parent, "Rolling wheel", at)
	wheel.set_meta("radius", .54)
	yard._cylinder(wheel, "Tyre", .52, .35, Vector3.ZERO, RUBBER, Vector3.RIGHT)
	yard._cylinder(wheel, "Wheel rim", .31, .035, Vector3(side*.18,0,0), STEEL, Vector3.RIGHT)
	yard._cylinder(wheel, "Hub", .15, .10, Vector3(side*.20,0,0), FRAME, Vector3.RIGHT)
	for i in 8:
		var a := TAU*i/8
		yard._cylinder(wheel, "Wheel nut", .026,.035,Vector3(side*.21,cos(a)*.23,sin(a)*.23),FRAME,Vector3.RIGHT)
	# Merge the tyre lugs into the wheel's fixed finish batch.
	for i in 22:
		var a := TAU*i/22
		var lug: MeshInstance3D = yard._box(wheel, "Tyre tread", Vector3(.32,.055,.11), Vector3(0,cos(a)*.515,sin(a)*.515), RUBBER)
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
