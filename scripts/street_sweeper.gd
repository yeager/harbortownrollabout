extends Node3D
## Municipal sweeper circuit along the curb and pavement of one block.

const SPEED := 1.65
const BRUSH_RADIUS := .40
const BRUSH_GROUND_OFFSET := .172
const ROAD_Z := -3.2
const WALK_Z := -6.73
const JOB_BAY := Vector2(-144,60)
const JOB_LEAF_COUNT := 12
const JOB_LEAF_MASK := (1 << JOB_LEAF_COUNT) - 1
var world: Node3D
var vehicle := Node3D.new()
var route := Curve3D.new()
var wheels: Array[Node3D] = []
var brushes: Array[Node3D] = []
var debris: Array[MeshInstance3D] = []
var job_leaves: Array[MeshInstance3D] = []
var job_cleared := 0
var distance := 0.0

func _ready() -> void:
	world = get_parent()
	vehicle.name = "Compact street sweeper"
	add_child(vehicle)
	_build_vehicle()
	world._add_seated_occupant(vehicle, "Street sweeper", Vector3(0, 1.65, -.33), true)
	# Two semicircles keep the machine on the curb side of this block.
	var middle := (ROAD_Z + WALK_Z) * .5
	var radius := (ROAD_Z - WALK_Z) * .5
	for end in [-402.0, -350.0]:
		var start_angle := PI * .5 if end < -380.0 else -PI * .5
		for i in range(13):
			var angle := start_angle + PI * i / 12.0
			route.add_point(Vector3(end + cos(angle) * radius, 0, middle + sin(angle) * radius))
	route.add_point(route.get_point_position(0))
	var random := RandomNumberGenerator.new()
	random.seed = 318
	for z in [ROAD_Z, WALK_Z]:
		for i in range(22):
			var point := Vector3(-398.0 + i * 2.1, 0, z + random.randf_range(-.67, .67))
			point.y = world._surface_height(point.x, point.z) + .014
			var leaf := world._make_box("Sweepable leaf", Vector3(.085, .012, .065), point,
				Color("#bc8539").lerp(Color("#eac477"), random.randf()), false, self) as MeshInstance3D
			leaf.rotation.y = random.randf_range(0, TAU)
			debris.append(leaf)
	for index in JOB_LEAF_COUNT:
		var point := Vector3(JOB_BAY.x+2.35+index*1.12,0,JOB_BAY.y+(.39 if index%2 == 0 else -.40))
		point.y = world._surface_height(point.x,point.z) + .014
		var leaf: MeshInstance3D = _box("Leaf on service path",Vector3(.11,.014,.08),point,
			Color("#bd7130").lerp(Color("#eac477"),random.randf()),self)
		leaf.rotation.y = random.randf_range(0, TAU)
		for spread in range(5):
			var offset := Vector3(random.randf_range(-.17,.17),random.randf_range(-.004,.003),random.randf_range(-.12,.12))
			var fleck := _box("Leaf",Vector3(.09,.008,.072),offset,
				Color("#bc8539").lerp(Color("#eac477"),random.randf()),leaf)
			fleck.rotation.y = random.randf_range(0, TAU)
		job_leaves.append(leaf)
	_place()

func _box(label: String, size: Vector3, at: Vector3, tint: Color, parent: Node3D = null) -> MeshInstance3D:
	var part: MeshInstance3D = world._make_box(label, size, at, tint, false, parent if parent else vehicle)
	if tint.a < 1.0:
		part.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return part

func _cylinder(label: String, top: float, bottom: float, height: float, at: Vector3,
		tint: Color, parent: Node3D) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 24
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.position = at
	part.material_override = world._material(tint)
	parent.add_child(part)
	return part

func build_player_model(target: Node3D) -> void:
	var patrol_model := vehicle
	var patrol_wheels := wheels
	var patrol_brushes := brushes
	vehicle = target
	wheels = []
	brushes = []
	_build_vehicle()
	vehicle = patrol_model
	wheels = patrol_wheels
	brushes = patrol_brushes

func _build_vehicle() -> void:
	var white := Color("#e6ebe7")
	var dark := Color("#242d32")
	var metal := Color("#a3aeb1")
	var rubber := Color("#222629")
	var teal := Color("#247c77")
	_box("Chassis", Vector3(1.12,.28,2.38), Vector3(0,.39,.1), dark)
	_box("Cab floor", Vector3(1.26,.14,1.25), Vector3(0,.54,-.58), dark)
	_box("Cab roof", Vector3(1.31,.13,1.29), Vector3(0,2.04,-.58), white)
	_box("Cab rear bulkhead", Vector3(1.22,1.43,.09), Vector3(0,1.29,.035), dark)
	_box("Seat cushion", Vector3(.43,.11,.39), Vector3(0,.89,-.27), dark)
	_box("Seat back", Vector3(.43,.51,.09), Vector3(0,1.13,-.09), dark)
	_box("Seat pedestal", Vector3(.24,.28,.26), Vector3(0,.71,-.27), metal)
	_box("Instrument console", Vector3(.48,.16,.22), Vector3(0,1.13,-1.03), dark)
	_cylinder("Steering wheel",.15,.15,.036,Vector3(0,1.27,-.88),dark,vehicle).rotation.x = .55
	var glass := Color(.24,.43,.48,.36)
	_box("Panoramic windshield", Vector3(1.14,1.33,.025), Vector3(0,1.3,-1.16), glass)
	_box("Wiper", Vector3(.026,.62,.021), Vector3(.17,1.22,-1.183), dark).rotation.z = -.63
	_build_hopper(white, dark, metal)
	_box("Rear bumper", Vector3(1.40,.17,.14), Vector3(0,.40,1.60), dark)
	_box("Suction pickup", Vector3(.68,.16,.36), Vector3(0,.13,-1.20), dark)
	_cylinder("Amber beacon",.075,.09,.13,Vector3(.44,2.17,-.1),Color("#ff9d22"),vehicle)
	for side in [-1, 1]:
		var x: float = .62 * side
		_box("Cab door glass", Vector3(.025,1.33,1.13), Vector3(x,1.29,-.56), glass)
		_box("Door sill", Vector3(.065,.13,1.20), Vector3(x,.66,-.56), dark)
		_box("Door rail", Vector3(.054,.048,1.15), Vector3(x,1.08,-.56), dark)
		_box("Door pull", Vector3(.065,.038,.16), Vector3(x,1.13,-.21), metal)
		_box("Front pillar", Vector3(.065,1.42,.067), Vector3(x,1.29,-1.16), dark)
		_box("Mirror mount", Vector3(.19,.035,.038), Vector3(x*1.10,1.73,-1.08), dark)
		_box("Mirror", Vector3(.11,.20,.07), Vector3(x*1.29,1.69,-1.08), dark)
		_box("Worklight housing", Vector3(.19,.15,.12), Vector3(x*.83,1.98,-1.23), dark)
		_box("Worklight lens", Vector3(.15,.11,.018), Vector3(x*.83,1.98,-1.30), white)
		_box("Tail lens", Vector3(.17,.13,.025), Vector3(x*.84,.57,1.63), Color("#e94233"))
		_box("Municipal stripe", Vector3(.015,.14,1.30), Vector3(side*.69,1.33,.83), teal)
		for vent in range(5):
			_box("Cooling slot", Vector3(.016,.022,.28), Vector3(side*.69,1.16+vent*.028,1.28), dark)
		for z in [-.71, 1.04]:
			var axle := Node3D.new()
			axle.name = "Sweeper front knuckle %s" % side if z < 0 else "Sweeper rear axle %s" % side
			vehicle.add_child(axle)
			axle.position = Vector3(.59*side,0,z)
			var wheel := Node3D.new()
			wheel.name = "Sweeper rolling wheel"
			axle.add_child(wheel)
			wheel.position.y = .33
			_cylinder("Tire",.33,.33,.23,Vector3.ZERO,rubber,wheel).rotation.z = PI*.5
			_cylinder("Pressed rim",.21,.21,.03,Vector3(.118*side,0,0),white,wheel).rotation.z = PI*.5
			_cylinder("Axle hub",.077,.077,.05,Vector3(.139*side,0,0),metal,wheel).rotation.z = PI*.5
			for i in range(5):
				var angle := TAU*i/5
				_cylinder("Lug nut",.018,.018,.023,Vector3(.14*side,cos(angle)*.12,sin(angle)*.12),dark,wheel).rotation.z = PI*.5
			wheel.set_meta("radius",.33)
			# The half-turn gives the shared roller a consistent positive travel angle.
			for part: Node3D in wheel.get_children():
				part.transform = Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO) * part.transform
			# Keep the half-turn on a parent so steering and roll use separate axes.
			var roll_axis := Node3D.new()
			axle.add_child(roll_axis)
			roll_axis.rotation.y = PI
			wheel.reparent(roll_axis,false)
			wheel.add_to_group("yard_wheels")
			wheels.append(wheel)
		var center := Vector3(.38*side,BRUSH_GROUND_OFFSET,-1.48)
		_box("Brush linkage", Vector3(.13,.11,.63), center+Vector3(0,.13,.20), dark).rotation.x = -.20
		world._tube_between(vehicle, center+Vector3(0,.13,0), Vector3(.29*side,.50,-1.03), .035, world._material(rubber))
		var brush := Node3D.new()
		brush.name = "Rotary gutter brush %s" % side
		vehicle.add_child(brush)
		brush.position = center
		_cylinder("Rotary brush plate",.24,.24,.046,Vector3.ZERO,metal,brush)
		_cylinder("Bristle core",.22,.36,.13,Vector3(0,-.077,0),rubber,brush)
		var bristles := MultiMesh.new()
		bristles.transform_format = MultiMesh.TRANSFORM_3D
		bristles.use_colors = true
		var tuft := BoxMesh.new()
		tuft.size = Vector3(.021,.20,.022)
		var finish := StandardMaterial3D.new()
		finish.vertex_color_use_as_albedo = true
		tuft.material = finish
		bristles.mesh = tuft
		bristles.instance_count = 64
		for i in range(64):
			var angle := TAU*i/64
			var radial := Vector3(cos(angle),0,sin(angle))
			var axis := (Vector3.UP - radial*.72).normalized()
			bristles.set_instance_transform(i, Transform3D(Basis(Quaternion(Vector3.UP,axis)), radial*.33+Vector3.DOWN*.084))
			bristles.set_instance_color(i, Color("#4b5960") if i%7 < 4 else Color("#267598"))
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = bristles
		brush.add_child(batch)
		brushes.append(brush)

func _build_hopper(white: Color, dark: Color, metal: Color) -> void:
	var rings := [
		PackedVector3Array([Vector3(-.50,.78,.32), Vector3(.50,.78,.32), Vector3(.50,.78,1.43), Vector3(-.50,.78,1.43)]),
		PackedVector3Array([Vector3(-.685,1.14,.10), Vector3(.685,1.14,.10), Vector3(.685,1.14,1.56), Vector3(-.685,1.14,1.56)]),
		PackedVector3Array([Vector3(-.685,1.70,.10), Vector3(.685,1.70,.10), Vector3(.685,1.70,1.56), Vector3(-.685,1.70,1.56)]),
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level in range(1, rings.size()):
		var lower: PackedVector3Array = rings[level - 1]
		var upper: PackedVector3Array = rings[level]
		for edge in range(4):
			var next := (edge + 1) % 4
			surface.add_triangle_fan(PackedVector3Array([upper[edge], lower[edge], lower[next], upper[next]]))
	surface.add_triangle_fan(rings[2])
	surface.generate_normals()
	var hopper := MeshInstance3D.new()
	hopper.name = "Tapered collection hopper"
	hopper.mesh = surface.commit()
	hopper.material_override = world._material(white, .52)
	vehicle.add_child(hopper)
	_box("Hopper lid", Vector3(1.41,.10,1.51), Vector3(0,1.74,.83), white)
	_box("Discharge door gasket", Vector3(1.25,.55,.045), Vector3(0,1.41,1.56), dark)
	_box("Rear discharge hatch", Vector3(1.19,.48,.047), Vector3(0,1.41,1.588), white)
	_box("Rear splash flap", Vector3(1.20,.13,.025), Vector3(0,1.20,1.618), dark).rotation.x = -.20
	for side in [-1, 1]:
		var x: float = side * .45
		_cylinder("Hatch hinge", .037, .037, .17, Vector3(x,1.66,1.61), metal, vehicle).rotation.z = PI * .5
		_box("Hatch latch bracket", Vector3(.115,.12,.028), Vector3(x,1.32,1.615), dark)
		_box("Hatch latch handle", Vector3(.075,.036,.035), Vector3(x,1.32,1.640), metal)
		_box("Rear amber reflector", Vector3(.17,.048,.018), Vector3(x,1.47,1.616), Color("#e8a82e"))

func _place() -> void:
	var at := route.sample_baked(distance)
	var next := route.sample_baked(fposmod(distance + .22, route.get_baked_length()))
	at.y = world._surface_height(at.x, at.z)
	vehicle.position = at
	next.y = at.y
	vehicle.look_at(next)
	for wheel in wheels:
		var hub := wheel.global_position
		var ground: float = world._surface_height(hub.x, hub.z)
		wheel.position.y = ground - at.y + float(wheel.get_meta("radius"))
	for brush in brushes:
		var hub := brush.global_position
		var ground: float = world._surface_height(hub.x, hub.z)
		brush.position.y = ground - at.y + BRUSH_GROUND_OFFSET

func advance(delta: float) -> void:
	var step := delta * SPEED
	var length := route.get_baked_length()
	var from := Vector3(vehicle.position.x, 0, vehicle.position.z)
	var ahead := route.sample_baked(fposmod(distance + step + 2.2, length))
	if _approach_blocked(from, ahead):
		return
	var previous := distance
	distance = fposmod(distance + step, length)
	_place()
	world._roll_wheels(wheels, step)
	for i in brushes.size():
		brushes[i].rotate_y(step * (10.0 if i == 0 else -10.0))
	if distance < previous:
		for leaf in debris:
			leaf.show()
	sweep_leaves(brushes)

func sweep_leaves(active_brushes: Array[Node3D]) -> void:
	for leaf in debris:
		if leaf.visible:
			for brush in active_brushes:
				if leaf.global_position.distance_squared_to(brush.global_position - Vector3.UP * BRUSH_GROUND_OFFSET) < BRUSH_RADIUS * BRUSH_RADIUS:
					leaf.hide()
					break

func sweep_job(active_brushes: Array[Node3D]) -> bool:
	if job_cleared == JOB_LEAF_MASK:
		return false
	for index in job_leaves.size():
		var leaf := job_leaves[index]
		if not leaf.visible:
			continue
		for brush in active_brushes:
			if leaf.global_position.distance_squared_to(brush.global_position - Vector3.UP*BRUSH_GROUND_OFFSET) < BRUSH_RADIUS*BRUSH_RADIUS:
				leaf.hide()
				job_cleared |= 1 << index
				break
	return job_cleared == JOB_LEAF_MASK

func next_job_leaf() -> MeshInstance3D:
	for leaf in job_leaves:
		if leaf.visible:
			return leaf
	return null

func cleared_job_piles() -> int:
	var count := 0
	for leaf in job_leaves:
		count += int(not leaf.visible)
	return count

func restore_job(mask: int) -> void:
	job_cleared = mask & JOB_LEAF_MASK
	for index in job_leaves.size():
		job_leaves[index].visible = (job_cleared & (1 << index)) == 0

func road_extent() -> Vector2:
	var heading := vehicle.basis.z.abs()
	return Vector2(heading.x * 1.85 + heading.z * .8, heading.z * 1.85 + heading.x * .8)

func _approach_blocked(from: Vector3, ahead: Vector3) -> bool:
	if _overlaps_approach(world.ambulance, world._player_extent(), from, ahead):
		return true
	for item in world.traffic_data:
		if _overlaps_approach(item.actor, world._traffic_extent(item), from, ahead):
			return true
	if _overlaps_approach(world.walker, Vector2(.35, .35), from, ahead):
		return true
	for entry in world.walker_data:
		if _overlaps_approach(entry.actor, Vector2(.35, .35), from, ahead):
			return true
	return false

func _overlaps_approach(actor: Node3D, half_size: Vector2, from: Vector3, ahead: Vector3) -> bool:
	if not actor.visible:
		return false
	var center := Vector3(actor.position.x, 0, actor.position.z)
	var half := Vector3(half_size.x + .8, 1, half_size.y + .8)
	return AABB(center - half, 2 * half).intersects_segment(from, ahead) != null
