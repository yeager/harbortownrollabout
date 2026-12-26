extends RefCounted
## Generic truck-mounted tree spade. The truck faces -Z and the spade is at +Z.
## The carrier, blades, wheel hubs and stabilizers are independently movable.

const PAINT := Color("#b5c2bd")
const FRAME := Color("#3d4948")
const YELLOW := Color("#d4a333")
const STEEL := Color("#83918e")
const RUBBER := Color("#272c2a")
const GLASS := Color(.32,.49,.53,.36)
const CARRIER_REST := Vector3(0,1.05,4.2)

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Tree spade truck"
	var truck: Node3D = yard._pivot(root, "Truck chassis", Vector3.ZERO)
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
	# Bed and hydraulic pump sit ahead of the rear-mounted spade.
	yard._box(truck, "Equipment deck", Vector3(2.28,.19,4.70), Vector3(0,1.16,.65), YELLOW)
	var reservoir_scene := preload("res://vehicles/tree_spade_reservoir.glb").instantiate()
	var reservoir_mesh := (reservoir_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	reservoir_scene.free()
	var reservoir: MeshInstance3D = yard._box(truck, "Hydraulic reservoir", Vector3(1.72,.65,.78), Vector3(0,1.57,-1.18), YELLOW)
	reservoir.mesh = reservoir_mesh
	for side in [-1,1]:
		yard._beam(truck, "Carrier support", Vector3(side*.78,1.25,2.15), Vector3(side*.87,1.45,3.45), .18,.20, FRAME)
		yard._shaft(truck, "Lift ram barrel", Vector3(side*.74,1.40,2.45), Vector3(side*.88,1.75,3.42), .11, YELLOW)
		yard._shaft(truck, "Lift ram rod", Vector3(side*.88,1.75,3.42), Vector3(side*.91,1.55,3.83), .058, STEEL)
	var carrier: Node3D = yard._pivot(truck, "Spade carrier", CARRIER_REST)
	# Open hoop leaves an entrance at the rear for the standing tree.
	for i in 24:
		var a := deg_to_rad(48 + 264.0*i/24)
		var b := deg_to_rad(48 + 264.0*(i+1)/24)
		var p := Vector3(sin(a)*1.12,.62,cos(a)*1.12)
		var q := Vector3(sin(b)*1.12,.62,cos(b)*1.12)
		yard._shaft(carrier, "Spade frame hoop", p, q, .085, YELLOW)
	var blades: Array[Node3D] = []
	for degrees in [55,130,230,305]:
		var angle := deg_to_rad(degrees)
		var radial := Vector3(sin(angle),0,cos(angle))
		var at := radial*1.12 + Vector3.UP*.38
		var rail := radial*1.17
		yard._beam(carrier, "Blade guide rail", rail + Vector3.UP*.10, rail + Vector3.UP*1.53, .14,.14, YELLOW)
		yard._shaft(carrier, "Blade hydraulic barrel", rail + Vector3.UP*.73, rail + Vector3.UP*1.48, .09, FRAME)
		var blade: Node3D = yard._pivot(carrier, "Sliding spade blade", at)
		blade.rotation.y = angle
		blade.set_meta("rest_position", at)
		blade.set_meta("down_offset", -radial*.52 + Vector3.DOWN*.65)
		_blade_mesh(blade, yard)
		yard._shaft(blade, "Chrome piston", Vector3(0,0,.03), Vector3(0,.72,.03), .045, STEEL)
		blades.append(blade)
	var stabilizers: Array[Node3D] = []
	for side in [-1,1]:
		yard._box(truck, "Outrigger beam", Vector3(.74,.19,.25), Vector3(side*1.15,.84,2.72), YELLOW)
		var jack: Node3D = yard._pivot(truck, "Stabilizer jack", Vector3(side*1.59,.78,2.72))
		jack.set_meta("rest_position", jack.position)
		jack.set_meta("down_offset", Vector3(0,-.58,0))
		yard._cylinder(jack, "Jack piston", .068, .56, Vector3(0,.20,0), STEEL, Vector3.UP)
		yard._box(jack, "Ground pad", Vector3(.48,.095,.48), Vector3(0,-.02,0), FRAME)
		stabilizers.append(jack)
	for part in [truck,carrier]:
		_batch_fixed(part)
	return {"truck":truck,"boarding":boarding,"seat":seat,"wheel":wheel,"knuckles":knuckles,
		"wheels":wheels,"carrier":carrier,"blades":blades,"stabilizers":stabilizers}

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

func _blade_mesh(blade: Node3D, yard: Node3D) -> void:
	# A curved steel sheet tapers to a point below the root ball.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 5:
		for col in 6:
			var a := _blade_point(float(col)/6, float(row)/5)
			var b := _blade_point(float(col+1)/6, float(row)/5)
			var c := _blade_point(float(col)/6, float(row+1)/5)
			var d := _blade_point(float(col+1)/6, float(row+1)/5)
			for p in [a,c,b,b,c,d]:
				surface.add_vertex(p)
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.name = "Curved cutting blade"
	mesh.mesh = surface.commit()
	var finish: StandardMaterial3D = yard.city._material(STEEL,.48).duplicate()
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = finish
	blade.add_child(mesh)

func _blade_point(u: float, v: float) -> Vector3:
	var x := (u-.5)*.82*(1-v*.97)
	return Vector3(x,-v*1.04,-v*.42 + x*x*.42)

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
