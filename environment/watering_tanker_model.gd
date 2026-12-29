extends RefCounted
## Generic municipal watering tanker. The truck faces local -Z.
## The cannon and wheel hubs are independently movable.

const PAINT := Color("#b5c2bd")
const FRAME := Color("#3d4948")
const YELLOW := Color("#d4a333")
const STEEL := Color("#83918e")
const RUBBER := Color("#272c2a")

func build(root: Node3D, yard: Node3D) -> Dictionary:
	root.name = "Watering tanker truck"
	var truck: Node3D = yard._pivot(root, "Tanker chassis", Vector3.ZERO)
	yard._box(truck, "Ladder frame", Vector3(1.05,.30,6.65), Vector3(0,.82,-.18), FRAME)
	var guard_scene := preload("res://vehicles/watering_tanker_tandem_guard.glb").instantiate()
	var guard_mesh := (guard_scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	guard_scene.free()
	for side in [-1,1]:
		yard._box(truck, "Frame rail", Vector3(.16,.28,6.8), Vector3(side*.48,.86,-.18), FRAME)
		yard._box(truck, "Side tank", Vector3(.46,.51,1.30), Vector3(side*.86,.78,-.56), STEEL)
		for z in [-1.0,-.12]:
			yard._box(truck, "Tank strap", Vector3(.48,.53,.055), Vector3(side*.86,.78,z), FRAME)
		# Keep the entire step behind the tyre even at full steering lock.
		yard._box(truck, "Cab step", Vector3(.42,.075,.30), Vector3(side*1.04,.72,-1.77), STEEL)
		yard._box(truck, "Step bracket", Vector3(.08,.38,.26), Vector3(side*.90,.93,-1.77), FRAME)
		for rib in 4:
			yard._box(truck, "Step grip", Vector3(.23,.015,.025),
				Vector3(side*1.09,.76,-1.875+rib*.07), RUBBER)
		var guard: MeshInstance3D = yard._box(truck, "Rear mudguard", Vector3(.55,.14,3.35), Vector3(side*.94,1.52,1.58), FRAME)
		guard.mesh = guard_mesh
		yard._box(truck, "Rear mudflap", Vector3(.49,.53,.055), Vector3(side*.94,.60,3.24), RUBBER)
		yard._box(truck, "Tail light", Vector3(.35,.18,.07), Vector3(side*.94,.96,3.31), Color("#b93b2e"))
	var cab := preload("res://environment/service_truck_cab.gd").build(truck, yard, PAINT)
	var knuckles: Array[Node3D] = []
	var wheels: Array[Node3D] = []
	for side in [-1,1]:
		var knuckle: Node3D = yard._pivot(truck, "Front steering knuckle", Vector3(side*.98,.54,-2.56))
		knuckles.append(knuckle)
		var front := _wheel(knuckle, yard, Vector3.ZERO, side)
		wheels.append(front)
		for z in [.72,2.15]:
			var rear := front.duplicate() as Node3D
			rear.position = Vector3(side*.98,.54,z)
			truck.add_child(rear)
			wheels.append(rear)
	# Tank cradle, saddle bands and the water vessel.
	for z in [-.75,2.52]:
		yard._box(truck, "Tank saddle", Vector3(1.86,.24,.28), Vector3(0,1.15,z), FRAME)
		yard._beam(truck, "Saddle support", Vector3(-.72,.91,z), Vector3(-.92,1.70,z), .14,.16, FRAME)
		yard._beam(truck, "Saddle support", Vector3(.72,.91,z), Vector3(.92,1.70,z), .14,.16, FRAME)
	var tank := MeshInstance3D.new()
	tank.name = "Dished water tank"
	tank.mesh = _tank_mesh()
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/watering_tank.gdshader")
	tank.material_override = finish
	truck.add_child(tank)
	yard._cylinder(truck, "Filler neck", .23,.15,Vector3(0,3.00,.38),FRAME,Vector3.UP)
	yard._cylinder(truck, "Filler cap", .27,.055,Vector3(0,3.10,.38),STEEL,Vector3.UP)
	for side in [-1,1]:
		# Side service locker and delivery hose.
		yard._box(truck, "Pump locker", Vector3(.37,.47,.86), Vector3(side*.99,.88,-1.15), PAINT)
		yard._box(truck, "Locker latch", Vector3(.045,.065,.16), Vector3(side*1.19,.92,-1.15), FRAME)
		yard._shaft(truck, "Water pipe", Vector3(side*.78,.89,-.60), Vector3(side*.78,.89,3.36), .075, STEEL)
		for z in [-.25,1.1,2.45]:
			yard._box(truck, "Pipe bracket", Vector3(.25,.13,.09), Vector3(side*.80,.91,z), FRAME)
	# Rear access ladder and low fan-spray manifold.
	for x in [-.33,.33]:
		yard._shaft(truck, "Ladder rail", Vector3(x,1.07,3.49), Vector3(x,2.89,3.49), .034, STEEL)
	for i in 7:
		yard._shaft(truck, "Ladder rung", Vector3(-.33,1.15+i*.26,3.49), Vector3(.33,1.15+i*.26,3.49), .028, STEEL)
	yard._shaft(truck, "Rear spray manifold", Vector3(-1.15,.62,3.55), Vector3(1.15,.62,3.55), .095, STEEL)
	var spray_left := Marker3D.new()
	var spray_right := Marker3D.new()
	for side in [-1,1]:
		yard._shaft(truck, "Nozzle elbow", Vector3(side*.90,.62,3.55), Vector3(side*.90,.58,3.70), .065, FRAME)
		yard._cylinder(truck, "Fan nozzle", .085,.10,Vector3(side*.90,.58,3.70),YELLOW,Vector3.BACK)
	spray_left.name = "Left spray origin"
	spray_right.name = "Right spray origin"
	spray_left.position = Vector3(-.90,.58,3.76)
	spray_right.position = Vector3(.90,.58,3.76)
	truck.add_child(spray_left)
	truck.add_child(spray_right)
	# The elevated irrigation gun has independent azimuth and elevation.
	yard._cylinder(truck, "Gun pedestal", .20,.23,Vector3(0,2.92,1.8),FRAME,Vector3.UP)
	var turret: Node3D = yard._pivot(truck, "Water gun yaw", Vector3(0,2.95,1.8))
	yard._cylinder(turret, "Swivel", .14,.28,Vector3(0,.14,0),STEEL,Vector3.UP)
	var nozzle: Node3D = yard._pivot(turret, "Water gun elevation", Vector3(0,.28,0))
	yard._shaft(nozzle, "Gun barrel", Vector3.ZERO, Vector3(0,0,.98), .092, YELLOW)
	yard._cylinder(nozzle, "Gun nozzle", .13,.24,Vector3(0,0,1.04),FRAME,Vector3.BACK)
	yard._cylinder(nozzle, "Gun outlet", .075,.035,Vector3(0,0,1.16),STEEL,Vector3.BACK)
	var gun_tip := Marker3D.new()
	gun_tip.name = "Water gun outlet"
	gun_tip.position = Vector3(0,0,1.18)
	nozzle.add_child(gun_tip)
	var steel: StandardMaterial3D = yard.city._material(STEEL,.41)
	steel.metallic = .46
	var rails := {}
	for part in truck.get_children():
		if not part is MeshInstance3D: continue
		var tube := part.mesh as CylinderMesh
		if tube and tube.top_radius <= .035:
			# The original cylinders belong to the shared yard cache.
			if not rails.has(tube):
				var slim := tube.duplicate() as CylinderMesh
				slim.radial_segments = 10
				rails[tube] = slim
			part.mesh = rails[tube]
		if part.material_override == yard.box_finishes[PAINT]:
			part.material_override = cab.enamel
		elif part.material_override in [yard.box_finishes[STEEL], yard.cylinder_finishes[STEEL]]:
			part.material_override = steel
	for part in [truck, turret, nozzle]:
		_batch_fixed(part)
	return {"truck":truck,"boarding":cab.boarding,"seat":cab.seat,"wheel":cab.wheel,"knuckles":knuckles,
		"wheels":wheels,"turret":turret,"nozzle":nozzle,"spray_left":spray_left,
		"spray_right":spray_right,"gun_tip":gun_tip}

func _section(angle: float, scale_value: float, z: float) -> Vector3:
	# A softly rectangular elliptical section provides usable tank volume.
	var x := cos(angle)
	var y := sin(angle)
	var xx := signf(x) * pow(absf(x), .78)
	var yy := signf(y) * pow(absf(y), .78)
	return Vector3(xx*1.07*scale_value, 2.12 + yy*.83*scale_value, z)

func _tank_mesh() -> ArrayMesh:
	var rings := [Vector2(-1.48,.01),Vector2(-1.45,.42),Vector2(-1.34,.73),
		Vector2(-1.14,.94),Vector2(-.94,.997),
		# Raised weld beads at the two head-to-shell joints.
		Vector2(-.92,1.011),Vector2(-.90,1),Vector2(-.87,1),
		Vector2(2.88,1),Vector2(2.91,1),Vector2(2.93,1.011),Vector2(2.95,.997),Vector2(3.16,.94),
		Vector2(3.34,.74),Vector2(3.44,.42),Vector2(3.47,.01)]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	surface.set_color(Color.BLACK)
	_append_section(surface, rings)
	# Roll a continuous steel band over each saddle in the same draw.
	surface.set_color(Color.WHITE)
	for z in [-.75,2.52]:
		_append_section(surface, [Vector2(z-.063,.999), Vector2(z-.057,1.016),
			Vector2(z-.046,1.022), Vector2(z+.046,1.022), Vector2(z+.057,1.016), Vector2(z+.063,.999)])
	surface.generate_normals()
	surface.index()
	return surface.commit()

func _append_section(surface: SurfaceTool, rings: Array) -> void:
	for row in rings.size()-1:
		for col in 32:
			var a := TAU*col/32
			var b := TAU*(col+1)/32
			var p := _section(a,rings[row].y,rings[row].x)
			var q := _section(b,rings[row].y,rings[row].x)
			var r := _section(a,rings[row+1].y,rings[row+1].x)
			var t := _section(b,rings[row+1].y,rings[row+1].x)
			for vertex in [p,r,q,q,r,t]:
				surface.add_vertex(vertex)

func _wheel(parent: Node3D, yard: Node3D, at: Vector3, side: int) -> Node3D:
	var wheel: Node3D = yard._pivot(parent, "Rolling wheel", at)
	wheel.set_meta("radius", .54)
	yard._cylinder(wheel, "Tyre", .52, .35, Vector3.ZERO, RUBBER, Vector3.RIGHT)
	yard._cylinder(wheel, "Wheel rim", .31, .035, Vector3(side*.18,0,0), STEEL, Vector3.RIGHT)
	yard._cylinder(wheel, "Hub", .15, .10, Vector3(side*.20,0,0), FRAME, Vector3.RIGHT)
	var nut := CylinderMesh.new()
	nut.top_radius = .026
	nut.bottom_radius = .026
	nut.height = .035
	nut.radial_segments = 6
	nut.rings = 0
	for i in 8:
		var a := TAU*i/8
		yard._cylinder(wheel, "Wheel nut", .026,.035,Vector3(side*.21,cos(a)*.23,sin(a)*.23),FRAME,Vector3.RIGHT).mesh = nut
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
