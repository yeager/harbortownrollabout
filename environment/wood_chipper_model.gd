extends RefCounted
## Generic truck-mounted wood chipper. The truck faces local -Z.
## The feed rollers, hopper and discharge chute are independently movable.

const PAINT := Color("#b5c2bd")
const FRAME := Color("#3d4948")
const YELLOW := Color("#d4a333")
const STEEL := Color("#83918e")
const RUBBER := Color("#272c2a")
const GLASS := Color(.32,.49,.53,.36)

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Mobile wood chipper"
	var truck: Node3D = yard._pivot(root, "Chipper truck chassis", Vector3.ZERO)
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
	yard._box(truck, "Front apron", Vector3(2.17,.72,.24), Vector3(0,1.58,-3.34), PAINT)
	yard._box(truck, "Front bumper", Vector3(2.27,.23,.22), Vector3(0,.96,-3.48), FRAME)
	yard._box(truck, "Radiator grille", Vector3(1.23,.43,.045), Vector3(0,1.58,-3.48), FRAME)
	for i in 4:
		yard._box(truck, "Grille slat", Vector3(1.14,.026,.055), Vector3(0,1.42+i*.10,-3.51), STEEL)
	for side in [-1,1]:
		yard._box(truck, "Headlight", Vector3(.36,.25,.07), Vector3(side*.88,1.48,-3.49), Color("#e7e4c7"))
		yard._box(truck, "Lower door", Vector3(.11,.52,1.54), Vector3(side*1.05,1.58,-2.55), PAINT)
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
	housing.material_override = yard.city._material(Color("#c86227"),.42)
	truck.add_child(housing)
	source.free()
	for side in [-1,1]:
		yard._cylinder(truck, "Rotor bearing", .30,.18,Vector3(side*.96,1.85,1.85),FRAME,Vector3.RIGHT)
		yard._cylinder(truck, "Bearing cap", .13,.20,Vector3(side*1.02,1.85,1.85),STEEL,Vector3.RIGHT)
		for i in 5:
			yard._box(truck, "Cooling louvre", Vector3(.045,.065,.63),Vector3(side*.92,1.62+i*.15,1.07),FRAME)
		yard._box(truck, "Service step", Vector3(.40,.07,.87),Vector3(side*1.04,.93,.12),STEEL)
		yard._shaft(truck, "Hydraulic line", Vector3(side*.89,1.30,1.0),Vector3(side*.89,1.32,3.12),.036,RUBBER)
	# Rear feed rollers have independent rotation about their X axes.
	var rollers: Array[Node3D] = []
	for y in [1.32,1.65]:
		var roller: Node3D = yard._pivot(truck, "Feed roller",Vector3(0,y,3.12))
		yard._cylinder(roller, "Roller drum", .15,1.06,Vector3.ZERO,STEEL,Vector3.RIGHT)
		for i in 8:
			var a := TAU*i/8
			var tooth: MeshInstance3D = yard._box(roller, "Feed tooth",Vector3(1.01,.055,.07),
				Vector3(0,cos(a)*.155,sin(a)*.155),FRAME)
			tooth.rotation.x = a
		_batch_fixed(roller)
		rollers.append(roller)
	var hopper: Node3D = yard._pivot(truck, "Folding feed hopper",Vector3(0,1.32,3.15))
	_hopper_panels(hopper, yard)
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
	var duct := MeshInstance3D.new()
	duct.name = "Bent discharge duct"
	duct.mesh = _duct_mesh()
	var duct_finish: StandardMaterial3D = yard.city._material(Color("#c86227"),.42).duplicate()
	duct_finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	duct.material_override = duct_finish
	chute.add_child(duct)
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
	return {"truck":truck,"boarding":boarding,"seat":seat,"wheel":wheel,"knuckles":knuckles,
		"wheels":wheels,"hopper":hopper,"rollers":rollers,"chute":chute,"deflector":deflector,
		"feed":feed,"discharge":discharge}

func _panel(parent: Node3D, points: Array[Vector3], finish: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [points[0],points[1],points[2],points[0],points[2],points[3]]:
		surface.add_vertex(p)
	surface.generate_normals()
	var panel := MeshInstance3D.new()
	panel.mesh = surface.commit()
	panel.material_override = finish
	parent.add_child(panel)

func _hopper_panels(hopper: Node3D, yard: Node3D) -> void:
	var finish: StandardMaterial3D = yard.city._material(Color("#c86227"),.42).duplicate()
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	var a := Vector3(-.53,0,0)
	var b := Vector3(.53,0,0)
	var c := Vector3(-1.03,-.25,1.60)
	var d := Vector3(1.03,-.25,1.60)
	_panel(hopper,[a,b,d,c],finish)
	_panel(hopper,[a,c,Vector3(-1.03,.53,1.60),Vector3(-.53,.55,0)],finish)
	_panel(hopper,[b,Vector3(.53,.55,0),Vector3(1.03,.53,1.60),d],finish)

func _duct_mesh() -> ArrayMesh:
	var path := [Vector3(0,0,0),Vector3(0,.46,0),Vector3(0,.89,.16),
		Vector3(0,1.23,.50),Vector3(0,1.46,.92)]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	for i in path.size():
		var tangent: Vector3 = (path[mini(i+1,path.size()-1)] - path[maxi(i-1,0)]).normalized()
		var up := tangent.cross(Vector3.RIGHT).normalized()
		var c: Vector3 = path[i]
		rings.append(PackedVector3Array([c-Vector3.RIGHT*.25-up*.19,c+Vector3.RIGHT*.25-up*.19,
			c+Vector3.RIGHT*.25+up*.19,c-Vector3.RIGHT*.25+up*.19]))
	for row in rings.size()-1:
		for col in 4:
			var next := (col+1)%4
			var p := rings[row][col]
			var q := rings[row][next]
			var r := rings[row+1][col]
			var s := rings[row+1][next]
			for v in [p,q,r,q,s,r]:
				surface.add_vertex(v)
	surface.generate_normals()
	return surface.commit()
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
