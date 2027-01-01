extends Node3D
## Municipal sweeper circuit along the curb and pavement of one block.

const SPEED := 1.65
const BRUSH_REACH := 1.48
const ROAD_HALF_SIZE := Vector2(.8, 1.85)
const BRUSH_RADIUS := .40
const BRUSH_GROUND_OFFSET := .172
const SUCTION_CASTER_RADIUS := .045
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
var _brush_contacts: Array[Vector3] = []
var debris: Array[MeshInstance3D] = []
var job_leaves: Array[MeshInstance3D] = []
var job_cleared := 0
var distance := 0.0
var patrol_driver: Node3D
var patrol_wheel: Node3D
var patrol_wheel_basis := Basis.IDENTITY
var patrol_steering := 0.0
var patrol_knuckles: Array[Node] = []

func blocks_step(point: Vector3, margin: float) -> bool:
	var offset := point - vehicle.global_position
	var width := ROAD_HALF_SIZE.x + margin
	var front := maxf(ROAD_HALF_SIZE.y, BRUSH_REACH + BRUSH_RADIUS) + margin
	if offset.x * offset.x + offset.z * offset.z > width * width + front * front:
		return false
	if absf(offset.y) > world.TRAFFIC_DECK_CLEARANCE or not vehicle.is_visible_in_tree():
		return false
	var local := vehicle.to_local(point)
	return absf(local.x) < width and local.z > -front and local.z < ROAD_HALF_SIZE.y + margin

func _ready() -> void:
	world = get_parent()
	vehicle.name = "Compact street sweeper"
	add_child(vehicle)
	_build_vehicle()
	var driver: Node3D = world._add_seated_occupant(vehicle, "Street sweeper", Vector3(0, 1.65, -.33), true)
	# The sweeper's brushes and windshield face local -Z; generic traffic seats face +Z.
	driver.rotation.y = 0.0
	world._add_gripping_hands(driver)
	var steering: Node3D = vehicle.get_node("Steering wheel")
	patrol_driver = driver
	patrol_wheel = steering
	patrol_wheel_basis = steering.basis
	patrol_knuckles = vehicle.find_children("Sweeper front knuckle*", "Node3D", false, false)
	for shoulder: Node3D in driver.get_meta("arms"):
		var hand: Node3D = shoulder.get_node("Hand")
		hand.basis = Basis.from_scale(Vector3(signf(shoulder.position.x), 1.0, 1.0))
		world._fit_driver_arm(shoulder, steering.to_global(Vector3(signf(shoulder.position.x) * .147, 0, 0)))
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
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/birch_leaf.gdshader")
	for z in [ROAD_Z, WALK_Z]:
		for i in range(22):
			var point := Vector3(-398.0 + i * 2.1, 0, z + random.randf_range(-.67, .67))
			point.y = world._surface_height(point.x, point.z) + .014
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			_append_leaf(surface, Vector3.ZERO, .085, random.randf(), 0.0)
			var leaf := _leaf_mesh("Sweepable leaf", surface, finish, point)
			leaf.rotation.y = random.randf_range(0, TAU)
			debris.append(leaf)
	for index in JOB_LEAF_COUNT:
		var point := Vector3(JOB_BAY.x+2.35+index*1.12,0,JOB_BAY.y+(.39 if index%2 == 0 else -.40))
		point.y = world._surface_height(point.x,point.z) + .014
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_leaf(surface, Vector3.ZERO, .11, random.randf(), 0.0)
		var heading := random.randf_range(0, TAU)
		for spread in range(5):
			# Separate the five outer blades without moving the brush target or
			# changing the number of random draws that determine later piles.
			var angle := spread * 1.01 + random.randf_range(-.05, .05)
			var scatter := random.randf_range(.111, .155)
			var offset := Vector3(cos(angle) * scatter * 1.08, 0, sin(angle) * scatter)
			offset.y = random.randf_range(-.0035, -.0025)
			var shade := random.randf()
			_append_leaf(surface, offset, .09, shade, random.randf_range(0, TAU))
		var leaf := _leaf_mesh("Leaf on service path", surface, finish, point)
		leaf.rotation.y = heading
		job_leaves.append(leaf)
	_place()

func _leaf_mesh(label: String, surface: SurfaceTool, finish: Material, point: Vector3) -> MeshInstance3D:
	var leaf := MeshInstance3D.new()
	leaf.name = label
	leaf.position = point
	surface.generate_normals()
	# Below a few dozen pixels, retain the stem and broad shoulders without
	# drawing each tooth. Use the same vertices, colour and veins at both levels.
	var arrays := surface.commit_to_arrays()
	var indices := PackedInt32Array()
	indices.resize(arrays[Mesh.ARRAY_VERTEX].size())
	for i in indices.size():
		indices[i] = i
	arrays[Mesh.ARRAY_INDEX] = indices
	var distant := PackedInt32Array()
	const OUTLINE := [0, 2, 4, 10, 16, 18]
	for base in range(0, indices.size(), 66):
		for i in OUTLINE.size():
			distant.append(base)
			distant.append(base + 3 * OUTLINE[i] + 1)
			distant.append(base + 3 * OUTLINE[(i + 1) % OUTLINE.size()] + 1)
		for i in range(60, 66):
			distant.append(base + i)
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.0035: distant})
	leaf.mesh = mesh
	leaf.material_override = finish
	add_child(leaf)
	return leaf

func _append_leaf(surface: SurfaceTool, offset: Vector3, length: float, shade: float, heading: float) -> void:
	# Keep the pickup origin and random sequence independent of the curled blade.
	# Serrated shoulders narrow towards a long, pointed tip.
	const EDGE := [
		Vector3(-.32,.02,0), Vector3(-.25,.04,-.15), Vector3(-.17,.07,-.29),
		Vector3(-.14,.065,-.265), Vector3(-.045,.08,-.32), Vector3(-.025,.07,-.28),
		Vector3(.095,.065,-.265), Vector3(.10,.06,-.225), Vector3(.24,.08,-.17),
		Vector3(.23,.075,-.14), Vector3(.50,.11,0), Vector3(.24,.055,.14),
		Vector3(.25,.06,.17), Vector3(.09,.045,.22), Vector3(.10,.055,.26),
		Vector3(-.035,.07,.29), Vector3(-.05,.08,.32), Vector3(-.135,.06,.255),
		Vector3(-.165,.07,.28), Vector3(-.26,.04,.14),
	]
	var curl := lerpf(.55, 1.25, shade)
	var width := lerpf(1.09, .91, shade)
	var axes := Basis(Vector3.UP, heading) * Basis.from_scale(Vector3(1, curl, width) * length)
	var pose := Transform3D(axes, offset - Vector3.UP * .010)
	var tint := Color("#9c4620").lerp(Color("#d5a82a"), shade)
	# Alpha carries a constant variation seed on this opaque surface.
	tint.a = shade
	for i in EDGE.size():
		surface.set_color(tint.lightened(.08 if i < 10 else .03))
		surface.set_uv(Vector2(.005, 0))
		surface.add_vertex(pose * Vector3(.005,0,0))
		for j in [i, (i + 1) % EDGE.size()]:
			surface.set_color(tint.darkened(.19 if j % 3 == 0 else .05 if i < 10 else .11))
			surface.set_uv(Vector2(EDGE[j].x, EDGE[j].z))
			surface.add_vertex(pose * EDGE[j])
	surface.set_color(Color("#754521"))
	for point in [Vector3(-.50,.02,-.012), Vector3(-.30,.025,-.018), Vector3(-.30,.025,.018),
			Vector3(-.50,.02,-.012), Vector3(-.30,.025,.018), Vector3(-.50,.02,.012)]:
		surface.set_uv(Vector2(-.5, 0))
		surface.add_vertex(pose * point)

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
	# Keep tapered housings intact; straight walls need no length subdivisions.
	if top == bottom:mesh.rings = 0
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = mesh
	part.position = at
	part.material_override = world._material(tint)
	parent.add_child(part)
	return part

func _build_beacon() -> void:
	# Bob exports the domed lens as a single mesh. Keep one draw per beacon.
	var source := preload("res://vehicles/sweeper_beacon.glb").instantiate()
	var lens := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var beacon := MeshInstance3D.new()
	beacon.name = "Amber beacon"
	beacon.mesh = lens.mesh
	beacon.material_override = world._material(Color("#ff9d22"))
	beacon.position = Vector3(.44,2.17,-.1)
	vehicle.add_child(beacon)
	source.free()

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
	var tire_carcass := _build_tire_carcass()
	var tire_tread := _build_tire_tread()
	var tire_finish: StandardMaterial3D = world._material(rubber,.87)
	var tread_finish: StandardMaterial3D = world._material(rubber.darkened(.11),.94)
	var chassis := _box("Chassis", Vector3(1.12,.28,2.38), Vector3(0,.39,.1), dark)
	chassis.material_override = _body_finish(dark,.70,-.14,.085,.23)
	_box("Cab floor", Vector3(1.26,.14,1.25), Vector3(0,.54,-.58), dark)
	_build_rounded_shell("Cab roof", -.58, [
		Vector4(.570,.565,.120,1.974), Vector4(.627,.622,.154,1.988),
		Vector4(.653,.645,.175,2.024), Vector4(.625,.600,.171,2.072),
		Vector4(.570,.550,.148,2.101),
	], white, .44)
	_box("Cab rear bulkhead", Vector3(1.22,1.43,.09), Vector3(0,1.29,.035), dark)
	_box("Seat cushion", Vector3(.43,.11,.39), Vector3(0,.89,-.27), dark)
	_box("Seat back", Vector3(.43,.51,.09), Vector3(0,1.13,-.09), dark)
	_box("Seat pedestal", Vector3(.24,.28,.26), Vector3(0,.71,-.27), metal)
	_build_dashboard(dark, metal, rubber)
	_build_cab_controls(dark, metal, rubber)
	var glass := Color(.24,.43,.48,.36)
	var window_finish := _build_panoramic_glazing(glass, dark, rubber)
	_build_hopper(white, dark, metal)
	var bumper := _build_rounded_shell("Rear bumper", 1.60, [
		Vector4(.637,.055,.043,.323), Vector4(.686,.073,.059,.342),
		Vector4(.701,.077,.064,.378), Vector4(.697,.074,.061,.445),
		Vector4(.660,.062,.047,.481),
	], dark)
	bumper.material_override = _body_finish(dark,.62,.325,.477,.27)
	_build_suction_head(dark, metal, rubber)
	_build_beacon()
	for side in [-1, 1]:
		var x: float = .62 * side
		_build_door_glass(x, window_finish, rubber)
		_box("Door sill", Vector3(.065,.13,1.20), Vector3(x,.66,-.56), dark)
		_box("Door rail", Vector3(.054,.048,1.15), Vector3(x,1.08,-.56), dark)
		_box("Door pull", Vector3(.065,.038,.16), Vector3(x,1.13,-.21), metal)
		var pillar_z := _windscreen_point(.596, (1.73 - .641) / 1.335).z
		_box("Mirror mount", Vector3(.19,.035,.038), Vector3(x*1.10,1.73,pillar_z), dark)
		_box("Mirror", Vector3(.11,.20,.07), Vector3(x*1.29,1.69,pillar_z), dark)
		_build_worklight(side,dark,metal)
		_build_tail_lamp(side,rubber)
		var lamp_z := _windscreen_point(.596, (.725 - .641) / 1.335).z - .035
		_box("Front indicator housing", Vector3(.104,.066,.032), Vector3(x*.934,.725,lamp_z), rubber)
		_box("Front amber indicator %s" % side, Vector3(.084,.049,.015), Vector3(x*.934,.725,lamp_z - .021), Color("#e8a82e"))
		# Follow the hopper taper and stop before its rounded rear corners.
		var stripe := _box("Municipal stripe", Vector3(.008,.14,.98), Vector3(side*.679,1.33,.833), teal)
		stripe.rotation.z = side * atan2(.025, .410)
		for vent in range(5):
			var y := 1.15 + vent * .027
			var reach := .685 - absf(y - 1.176) * (.025 / .410 if y >= 1.176 else .020 / .073)
			_box("Cooling slot", Vector3(.018,.021,.28), Vector3(side*(reach + .004),y,1.17), dark)
		_build_lower_service_panel(side, dark, rubber, metal)
		for z in [-.71, 1.04]:
			_build_wheel_arch(side,z,dark)
			var axle := Node3D.new()
			axle.name = "Sweeper front knuckle %s" % side if z < 0 else "Sweeper rear axle %s" % side
			vehicle.add_child(axle)
			axle.position = Vector3(.59*side,0,z)
			var wheel := Node3D.new()
			wheel.name = "Sweeper rolling wheel"
			axle.add_child(wheel)
			wheel.position.y = .33
			var carcass := MeshInstance3D.new()
			carcass.name = "Rounded tire carcass"
			carcass.mesh = tire_carcass
			carcass.material_override = tire_finish
			wheel.add_child(carcass)
			var tread := MultiMeshInstance3D.new()
			tread.name = "Staggered tire tread blocks"
			tread.multimesh = tire_tread
			tread.material_override = tread_finish
			wheel.add_child(tread)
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
		var center := Vector3(.38*side,BRUSH_GROUND_OFFSET,-BRUSH_REACH)
		var brush := Node3D.new()
		brush.name = "Rotary gutter brush %s" % side
		vehicle.add_child(brush)
		brush.position = center
		_build_brush_support(brush, side, dark, metal)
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

func _build_rounded_shell(label: String, center_z: float, stations: Array[Vector4],
		tint: Color, enamel_roughness := -1.0) -> MeshInstance3D:
	var rings: Array[PackedVector3Array] = []
	for section in stations:
		var ring := PackedVector3Array()
		for corner in 4:
			var start_angle := corner * PI * .5
			var x_sign := 1.0 if corner in [0,3] else -1.0
			var z_sign := 1.0 if corner in [0,1] else -1.0
			for sample in 5:
				var angle := start_angle + sample * PI / 8.0
				ring.append(Vector3(
					x_sign * (section.x - section.z) + cos(angle) * section.z,
					section.w,
					center_z + z_sign * (section.y - section.z) + sin(angle) * section.z))
		rings.append(ring)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(1,rings.size()):
		var lower := rings[row - 1]
		var upper := rings[row]
		for edge in upper.size():
			var next := (edge + 1) % upper.size()
			surface.add_triangle_fan(PackedVector3Array([upper[edge],lower[edge],lower[next],upper[next]]))
	surface.add_triangle_fan(rings.back())
	var bottom := rings.front() as PackedVector3Array
	bottom.reverse()
	surface.add_triangle_fan(bottom)
	surface.generate_normals()
	surface.index()
	var shell := MeshInstance3D.new()
	shell.name = label
	if enamel_roughness >= 0.0:
		# The detail normal uses UV2 triplanar projection, but roughness reads UV1.
		# All three panels are built face-up before the hatch rotates into place.
		# Leave headroom for sunlit highlights on the broad white caps.
		var finish: StandardMaterial3D = world._material(tint.darkened(.075), enamel_roughness, false, "paint")
		var arrays := surface.commit_to_arrays()
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv := PackedVector2Array()
		uv.resize(points.size())
		for i in points.size():
			uv[i] = Vector2(points[i].x, points[i].z) * finish.uv2_scale.x
		arrays[Mesh.ARRAY_TEX_UV] = uv
		var panel := ArrayMesh.new()
		panel.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		shell.mesh = panel
		shell.material_override = finish
	else:
		shell.mesh = surface.commit()
		shell.material_override = world._material(tint,.52)
	vehicle.add_child(shell)
	return shell

func _windscreen_point(x: float, height: float) -> Vector3:
	return Vector3(x,lerpf(.641,1.976,height),-1.228 + .130 * pow(x / .596,2) + .075 * height)

func _build_panoramic_glazing(tint: Color, dark: Color, rubber: Color) -> StandardMaterial3D:
	const COLUMNS := 16
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seal: StandardMaterial3D = world._material(rubber,.86)
	var seal_segment := CylinderMesh.new()
	seal_segment.top_radius = .016
	seal_segment.bottom_radius = .016
	seal_segment.height = 1.0
	seal_segment.radial_segments = 8
	seal_segment.rings = 0
	var seals := MultiMesh.new()
	seals.transform_format = MultiMesh.TRANSFORM_3D
	seals.mesh = seal_segment
	seals.instance_count = 2 * COLUMNS
	for column in COLUMNS:
		var left := lerpf(-.596,.596,float(column) / COLUMNS)
		var right := lerpf(-.596,.596,float(column + 1) / COLUMNS)
		var bottom_left := _windscreen_point(left,0)
		var bottom_right := _windscreen_point(right,0)
		var top_left := _windscreen_point(left,1)
		var top_right := _windscreen_point(right,1)
		surface.add_triangle_fan(PackedVector3Array([bottom_left,bottom_right,top_right,top_left]))
		for edge in [0,1]:
			var start := bottom_left if edge == 0 else top_left
			var end := bottom_right if edge == 0 else top_right
			var axis := end - start
			seals.set_instance_transform(2 * column + edge, Transform3D(
				Basis(Quaternion(Vector3.UP,axis.normalized())) * Basis.from_scale(Vector3(1,axis.length() + .006,1)),
				(start + end) * .5))
	var seal_mesh := MultiMeshInstance3D.new()
	seal_mesh.name = "Windscreen curved seals"
	seal_mesh.multimesh = seals
	seal_mesh.material_override = seal
	vehicle.add_child(seal_mesh)
	surface.generate_normals()
	surface.index()
	var glass := MeshInstance3D.new()
	glass.name = "Panoramic windshield"
	glass.mesh = surface.commit()
	var finish: StandardMaterial3D = world._material(tint,.22).duplicate()
	finish.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	finish.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.material_override = finish
	vehicle.add_child(glass)
	var frame: StandardMaterial3D = world._material(dark,.62)
	for x in [-.596,.596]:
		var start := _windscreen_point(x,0) + Vector3(0,-.041,0)
		var end := _windscreen_point(x,1) + Vector3(0,.036,0)
		world._tube_between(vehicle,start,end,.035,frame).name = "Front pillar"
	var blade_bottom := _windscreen_point(.08,.30) + Vector3.FORWARD * .021
	var blade_top := _windscreen_point(.302,.73) + Vector3.FORWARD * .024
	var arm_start := _windscreen_point(.057,.048) + Vector3.FORWARD * .032
	world._tube_between(vehicle,arm_start,blade_bottom.lerp(blade_top,.46),.012,frame).name = "Wiper arm"
	world._tube_between(vehicle,blade_bottom,blade_top,.011,seal).name = "Wiper blade"
	return finish

func _build_door_glass(x: float, finish: StandardMaterial3D, rubber: Color) -> void:
	var lower_front := _windscreen_point(x,.025)
	var upper_front := _windscreen_point(x,.986)
	var upper_rear := Vector3(x,upper_front.y,.002)
	var lower_rear := Vector3(x,lower_front.y,.020)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var outline := PackedVector3Array([lower_front,upper_front,upper_rear,lower_rear])
	if x < 0:
		outline.reverse()
	surface.add_triangle_fan(outline)
	surface.generate_normals()
	var window := MeshInstance3D.new()
	window.name = "Cab door glass"
	window.mesh = surface.commit()
	window.material_override = finish
	vehicle.add_child(window)
	var seal: StandardMaterial3D = world._material(rubber,.86)
	world._tube_between(vehicle,upper_front,upper_rear,.014,seal).name = "Door glass upper seal"
	world._tube_between(vehicle,upper_rear,lower_rear,.014,seal).name = "Door glass rear seal"


func _build_lower_service_panel(side: int, dark: Color, rubber: Color, metal: Color) -> void:
	var seal := _build_rounded_shell("Lower service door seal", .160, [
		Vector4(.127,.353,.034,.000), Vector4(.127,.353,.034,.019),
	], rubber)
	seal.position = Vector3(side * .547,.490,0)
	seal.rotation.z = -side * PI * .5
	var cover := _build_rounded_shell("Lower service door", .160, [
		Vector4(.118,.341,.032,.016), Vector4(.120,.343,.035,.025),
		Vector4(.109,.333,.028,.039),
	], dark.lightened(.11))
	cover.position = seal.position
	cover.rotation.z = seal.rotation.z
	_box("Recessed service latch surround", Vector3(.012,.036,.091),
		Vector3(side * .588,.521,.340), rubber)
	_box("Service latch tab", Vector3(.009,.013,.055), Vector3(side * .595,.520,.340), metal)
	for z in [-.088,.419]:
		var pin := _cylinder("Lower service door hinge", .012,.012,.056,
			Vector3(side * .579,.375,z), dark, vehicle)
		pin.rotation.x = PI * .5

func _build_wheel_arch(side: int, axle_z: float, color: Color) -> void:
	# Return flange, outer shoulder and inner liner share a closed cross-section.
	var profile := PackedVector2Array([
		Vector2(.546,.457), Vector2(.551,.474), Vector2(.582,.487),
		Vector2(.696,.487), Vector2(.734,.479), Vector2(.756,.465),
		Vector2(.754,.450), Vector2(.734,.449), Vector2(.692,.460),
		Vector2(.566,.454),
	])
	var rings: Array[PackedVector3Array] = []
	const SECTIONS := 20
	for step in range(SECTIONS + 1):
		var angle := lerpf(deg_to_rad(20.0), deg_to_rad(160.0), float(step) / SECTIONS)
		var ring := PackedVector3Array()
		for point in profile:
			ring.append(Vector3(side * point.x,.33 + point.y * sin(angle),
				axle_z + point.y * cos(angle)))
		rings.append(ring)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(1,rings.size()):
		var first := rings[row - 1]
		var second := rings[row]
		for edge in profile.size():
			var next := (edge + 1) % profile.size()
			var face := PackedVector3Array([first[edge],second[edge],second[next],first[next]])
			if side < 0:
				face.reverse()
			surface.add_triangle_fan(face)
	# The section is slightly concave where the return meets the liner.
	var cap := PackedVector2Array()
	for point in profile:
		cap.append(Vector2(point.x,point.y))
	var triangles := Geometry2D.triangulate_polygon(cap)
	for end in [0,SECTIONS]:
		var ring := rings[end]
		for step in range(0,triangles.size(),3):
			var face := PackedVector3Array([ring[triangles[step]],ring[triangles[step + 1]],ring[triangles[step + 2]]])
			if (end == 0) != (side < 0):
				face.reverse()
			surface.add_triangle_fan(face)
	surface.generate_normals()
	surface.index()
	var arch := MeshInstance3D.new()
	arch.name = "Sweeper wheel arch %s %s" % [side, axle_z]
	arch.mesh = surface.commit()
	arch.material_override = _body_finish(color,.66,.42,.71,.24)
	vehicle.add_child(arch)

func _build_tire_carcass() -> ArrayMesh:
	# Cross-section in axial offset and radius, closed beneath the rim.
	var profile := PackedVector2Array([
		Vector2(-.101,.195), Vector2(-.119,.216), Vector2(-.120,.230),
		Vector2(-.117,.236), Vector2(-.123,.273), Vector2(-.119,.294),
		Vector2(-.109,.313), Vector2(-.089,.321), Vector2(-.047,.324),
		Vector2(.047,.324), Vector2(.089,.321), Vector2(.109,.313),
		Vector2(.119,.294), Vector2(.123,.273), Vector2(.117,.236),
		Vector2(.120,.230), Vector2(.119,.216), Vector2(.101,.195),
	])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SEGMENTS := 48
	for row in profile.size():
		var a := profile[row]
		var b := profile[(row + 1) % profile.size()]
		for step in SEGMENTS:
			var first := TAU * step / SEGMENTS
			var second := TAU * ((step + 1) % SEGMENTS) / SEGMENTS
			surface.add_triangle_fan(PackedVector3Array([
				Vector3(a.x,cos(first) * a.y,sin(first) * a.y),
				Vector3(b.x,cos(first) * b.y,sin(first) * b.y),
				Vector3(b.x,cos(second) * b.y,sin(second) * b.y),
				Vector3(a.x,cos(second) * a.y,sin(second) * a.y),
			]))
	surface.generate_normals()
	surface.index()
	return surface.commit()

func _build_tire_tread() -> MultiMesh:
	var block := BoxMesh.new()
	block.size = Vector3(.041,.014,.037)
	var tread := MultiMesh.new()
	tread.transform_format = MultiMesh.TRANSFORM_3D
	tread.mesh = block
	const BLOCKS_PER_ROW := 40
	var rows := [-.077,-.026,.026,.077]
	tread.instance_count = BLOCKS_PER_ROW * rows.size()
	for row in rows.size():
		var x: float = rows[row]
		var radius := .3224 if absf(x) < .05 else .3205
		var tilt := .20 if x < 0 else -.20
		for step in BLOCKS_PER_ROW:
			var angle := TAU * (step + .5 * (row % 2)) / BLOCKS_PER_ROW
			var basis := Basis(Vector3.RIGHT,angle) * Basis(Vector3.UP,tilt)
			var center := Vector3(x,cos(angle) * radius,sin(angle) * radius)
			tread.set_instance_transform(row * BLOCKS_PER_ROW + step, Transform3D(basis,center))
	return tread

func _build_suction_head(dark: Color, metal: Color, rubber: Color) -> void:
	var shadow := Color("#12191b")
	var supports: Array[Node3D] = []
	_box("Suction head top plate", Vector3(.666,.032,.31), Vector3(0,.179,-1.19), metal)
	_box("Suction throat rear wall", Vector3(.59,.133,.029), Vector3(0,.108,-1.05), shadow)
	_box("Intake upper rubber flap", Vector3(.584,.044,.023), Vector3(0,.149,-1.353), rubber)
	for side in [-1, 1]:
		var x: float = side * .315
		_box("Suction head cheek", Vector3(.044,.109,.305), Vector3(x,.119,-1.19), dark)
		_box("Replaceable rubber skirt", Vector3(.035,.058,.30), Vector3(x,.051,-1.19), rubber)
		_box("Skirt retainer strip", Vector3(.014,.025,.279), Vector3(x * 1.07,.091,-1.19), metal)
		for z in [-1.30, -1.19, -1.08]:
			var bolt := _cylinder("Skirt retainer bolt", .008, .008, .014, Vector3(x * 1.101,.092,z), metal, vehicle)
			bolt.rotation.z = PI * .5
		supports.append(_build_suction_caster(side, dark, metal, rubber))
	vehicle.set_meta("suction_supports", supports)
	_cylinder("Suction duct coupling", .089,.121,.054,Vector3(0,.207,-1.13), dark, vehicle)
	_cylinder("Suction duct", .085,.085,.126,Vector3(0,.278,-1.13), rubber, vehicle)

func _build_suction_caster(side: int, dark: Color, metal: Color, rubber: Color) -> Node3D:
	var base := Vector3(side * .293, .0, -.998)
	_box("Suction caster mounting plate", Vector3(.089,.043,.126),
		base + Vector3(0,.176,-.028), dark)
	_cylinder("Caster guide sleeve", .027,.027,.077,base + Vector3(0,.166,0), metal, vehicle)
	var swivel := Node3D.new()
	swivel.name = "Suction caster swivel %s" % side
	swivel.position = base + Vector3.UP * SUCTION_CASTER_RADIUS
	vehicle.add_child(swivel)
	_cylinder("Caster sliding stem", .014,.014,.23, Vector3(0,.132,0), metal, swivel)
	_cylinder("Caster swivel bearing", .033,.033,.026, Vector3(0,.059,0), dark, swivel)
	_box("Caster fork crown", Vector3(.092,.018,.075), Vector3(0,.042,.022), metal, swivel)
	for x in [-.039,.039]:
		_box("Caster fork cheek", Vector3(.014,.064,.043), Vector3(x,.017,.035), metal, swivel)
	var roller := Node3D.new()
	roller.name = "Suction caster roller"
	roller.position.z = .035
	swivel.add_child(roller)
	_cylinder("Caster rubber tire", SUCTION_CASTER_RADIUS,SUCTION_CASTER_RADIUS,.064,
		Vector3.ZERO,rubber,roller).rotation.z = PI * .5
	_cylinder("Caster axle and hubs", .020,.020,.096, Vector3.ZERO,dark,roller).rotation.z = PI * .5
	swivel.set_meta("roller", roller)
	return swivel

func fit_suction_supports(model: Node3D, step: float) -> void:
	var supports: Array[Node3D] = model.get_meta("suction_supports")
	for swivel in supports:
		if absf(step) > .0001:
			swivel.rotation.y = lerp_angle(swivel.rotation.y, PI if step < 0.0 else 0.0,
				minf(absf(step) * 9.0,1.0))
		var roller: Node3D = swivel.get_meta("roller")
		var hub := roller.global_position
		var ground: float = world._surface_height(hub.x,hub.z)
		swivel.position.y = clampf(swivel.position.y + ground + SUCTION_CASTER_RADIUS - hub.y,
			SUCTION_CASTER_RADIUS - .14, SUCTION_CASTER_RADIUS + .14)
		roller.rotation.x = fposmod(roller.rotation.x - absf(step) / SUCTION_CASTER_RADIUS, TAU)

func _build_brush_support(brush: Node3D, side: int, dark: Color, metal: Color) -> void:
	var arm := Node3D.new()
	arm.name = "Brush swing arm %s" % side
	arm.position = Vector3(.33 * side,.404,-1.04)
	vehicle.add_child(arm)
	_box("Brush arm outer sleeve", Vector3(.133,.087,.58), Vector3(0,0,-.29), dark, arm)
	_box("Brush arm steel slide", Vector3(.089,.057,.48), Vector3(0,0,-.76), metal, arm)
	for offset in [-.073,.073]:
		_box("Chassis clevis ear", Vector3(.032,.133,.141), arm.position + Vector3(offset,.034,.031), dark)
	var pin := _cylinder("Brush arm pivot pin", .026,.026,.188,arm.position, metal, vehicle)
	pin.rotation.z = PI * .5

	var carrier := Node3D.new()
	carrier.name = "Brush motor carrier %s" % side
	vehicle.add_child(carrier)
	_box("Brush motor saddle", Vector3(.14,.059,.139), Vector3(0,.109,0), dark, carrier)
	_cylinder("Hydraulic brush drive", .061,.072,.077,Vector3(0,.060,0), metal, carrier)
	_cylinder("Brush shaft seal", .044,.044,.035,Vector3(0,.037,0), dark, carrier)
	_build_brush_service_lines(arm.position, carrier, side, dark, metal)
	var lift := Node3D.new()
	lift.name = "Brush lift cylinder %s" % side
	lift.position = arm.position + Vector3(0,.128,.077)
	vehicle.add_child(lift)
	_cylinder("Lift cylinder barrel", .028,.033,.60,Vector3(0,.30,0), dark, lift)
	_cylinder("Lift cylinder exposed rod", .015,.015,.44,Vector3(0,.78,0), metal, lift)
	for attachment in [Vector3.ZERO, Vector3.UP]:
		var eye := _cylinder("Lift cylinder pin", .024,.024,.081,attachment, metal, lift)
		eye.rotation.z = PI * .5
	brush.set_meta("swing_arm", arm)
	brush.set_meta("motor_carrier", carrier)
	brush.set_meta("lift_cylinder", lift)
	fit_brush_support(brush)

func fit_brush_support(brush: Node3D) -> void:
	var arm: Node3D = brush.get_meta("swing_arm")
	var carrier: Node3D = brush.get_meta("motor_carrier")
	if carrier.position.is_equal_approx(brush.position):
		return
	var lift: Node3D = brush.get_meta("lift_cylinder")
	var motor_pivot := brush.position + Vector3.UP * .109
	var reach := motor_pivot - arm.position
	arm.basis = Basis.looking_at(reach) * Basis.from_scale(Vector3(1,1,reach.length()))
	carrier.position = brush.position
	for hose: MultiMeshInstance3D in carrier.get_meta("service_hoses"):
		_fit_service_hose(hose, carrier.position)
	var lift_travel := arm.position.lerp(motor_pivot,.60) - lift.position
	lift.basis = Basis(Quaternion(Vector3.UP,lift_travel.normalized())) * Basis.from_scale(Vector3(1,lift_travel.length(),1))

func _build_brush_service_lines(pivot: Vector3, carrier: Node3D, side: int,
		dark: Color, metal: Color) -> void:
	var hoses: Array[MultiMeshInstance3D] = []
	var brass := Color("#a98755")
	var water_line := Color("#304d58")
	var supply_base := pivot + Vector3(0,.046,-.119)
	_box("Brush service manifold", Vector3(.162,.057,.071), supply_base + Vector3(0,0,.027), dark)
	var nozzle_mount := Vector3(side * .122,.108,-.052)
	_box("Spray nozzle bracket", Vector3(.114,.022,.042), nozzle_mount - Vector3(side * .037,0,0),
		metal, carrier)
	var spray_axis := Vector3(0,-.78,-.63).normalized()
	var nozzle := _cylinder("Brass water nozzle", .013,.019,.045,
		nozzle_mount + spray_axis * .019, brass, carrier)
	nozzle.quaternion = Quaternion(Vector3.UP, spray_axis)
	var orifice := _cylinder("Water nozzle orifice", .007,.007,.004,
		nozzle_mount + spray_axis * .042, dark, carrier)
	orifice.quaternion = nozzle.quaternion

	for line in 3:
		var is_water := line == 2
		var lateral := side * (line - 1) * .046
		var inlet := supply_base + Vector3(lateral,0,0)
		var outlet := nozzle_mount if is_water else Vector3(lateral + side * .019,.116,.039)
		var ferrule_color := brass if is_water else metal
		var start_fitting := _cylinder("Supply hex fitting", .014,.014,.028,inlet,ferrule_color,vehicle)
		(start_fitting.mesh as CylinderMesh).radial_segments = 6
		start_fitting.rotation.x = PI * .5
		var end_fitting := _cylinder("Brush service fitting", .014,.014,.033,outlet,ferrule_color,carrier)
		(end_fitting.mesh as CylinderMesh).radial_segments = 6
		end_fitting.rotation.x = PI * .5

		var hose := MultiMeshInstance3D.new()
		hose.name = "Brush water hose" if is_water else "Brush hydraulic hose %s" % line
		hose.set_meta("inlet", inlet)
		hose.set_meta("outlet", outlet)
		hose.set_meta("bow", Vector3(side * (.21 if is_water else .12),.132,.0))
		vehicle.add_child(hose)
		var radius := .006 if is_water else .009
		var section := CylinderMesh.new()
		section.top_radius = radius
		section.bottom_radius = radius
		section.height = 1.0
		section.radial_segments = 8
		section.rings = 0
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = section
		batch.instance_count = 8
		hose.multimesh = batch
		hose.material_override = world._material(water_line if is_water else dark)
		hoses.append(hose)
	carrier.set_meta("service_hoses", hoses)

func _fit_service_hose(hose: MultiMeshInstance3D, carrier_position: Vector3) -> void:
	var inlet: Vector3 = hose.get_meta("inlet")
	var outlet: Vector3 = carrier_position + Vector3(hose.get_meta("outlet"))
	var bow: Vector3 = hose.get_meta("bow")
	var count := hose.multimesh.instance_count
	var start := inlet
	for index in count:
		var t := float(index + 1) / count
		var finish := inlet.lerp(outlet,t) + bow * t * (1.0 - t)
		var axis := finish - start
		hose.multimesh.set_instance_transform(index, Transform3D(
			Basis(Quaternion(Vector3.UP,axis.normalized())) * Basis.from_scale(Vector3(1,axis.length() + .004,1)),
			(start + finish) * .5))
		start = finish

func _build_worklight(side: int, dark: Color, metal: Color) -> void:
	var center := Vector3(side * .515,1.98,-1.276)
	_box("Worklight mounting foot", Vector3(.134,.049,.097),
		center + Vector3(0,.068,.071), dark)
	var mount := _cylinder("Worklight aiming pin", .017,.017,.089,
		center + Vector3(0,.041,.046), metal, vehicle)
	mount.rotation.z = PI * .5
	var housing := _build_rounded_shell("Worklight housing", 0.0, [
		Vector4(.076,.060,.019,-.080), Vector4(.088,.070,.021,-.064),
		Vector4(.095,.076,.023,-.026), Vector4(.091,.071,.021,-.003),
	], dark)
	housing.position = center
	housing.rotation.x = -PI * .5

	# The reflector is an open bowl, with the emitter in front of its base.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile := PackedVector2Array([Vector2(.16,.005),Vector2(.45,-.003),
		Vector2(.76,-.015),Vector2(1.0,-.024)])
	for band in range(1,profile.size()):
		var inner := profile[band - 1]
		var outer := profile[band]
		for step in 24:
			var a := TAU * step / 24
			var b := TAU * ((step + 1) % 24) / 24
			var start := Vector3(.071 * cos(a),.048 * sin(a),0)
			var end := Vector3(.071 * cos(b),.048 * sin(b),0)
			surface.add_triangle_fan(PackedVector3Array([
				start * inner.x + Vector3.BACK * inner.y,
				start * outer.x + Vector3.BACK * outer.y,
				end * outer.x + Vector3.BACK * outer.y,
				end * inner.x + Vector3.BACK * inner.y,
			]))
	surface.generate_normals()
	surface.index()
	var bowl := MeshInstance3D.new()
	bowl.name = "Worklight reflector bowl"
	bowl.position = center
	bowl.mesh = surface.commit()
	var reflector: StandardMaterial3D = world._material(Color("#cbd5da"),.26).duplicate()
	reflector.metallic = .72
	bowl.material_override = reflector
	vehicle.add_child(bowl)

	var emitter := _cylinder("Worklight lens %s" % side, .020,.026,.022,
		center + Vector3.FORWARD * .021, Color("#f0ebdc"), vehicle)
	emitter.rotation.x = -PI * .5
	var cover := _build_rounded_shell("Worklight clear shield %s" % side, 0.0, [
		Vector4(.086,.064,.021,.023), Vector4(.087,.065,.021,.027),
		Vector4(.082,.061,.020,.035),
	], metal)
	cover.position = center
	cover.rotation.x = -PI * .5
	var clear: StandardMaterial3D = world._material(Color(.66,.79,.84,.21),.25).duplicate()
	clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cover.material_override = clear
	cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-.070,.070]:
		var screw := _cylinder("Worklight cover fastener", .006,.006,.009,
			center + Vector3(x,.045,-.032), dark, vehicle)
		screw.rotation.x = PI * .5

func _build_tail_lamp(side: int, rubber: Color) -> void:
	var center := Vector3(side * .521,.415,1.666)
	var housing := _build_rounded_shell("Rear lamp housing", 0.0, [
		Vector4(.084,.043,.012,-.014), Vector4(.088,.048,.015,.006),
		Vector4(.082,.044,.014,.021),
	], rubber)
	housing.position = center
	housing.rotation.x = PI * .5
	var red := Color("#a32924")
	var lens := _build_rounded_shell("Tail lens", 0.0, [
		Vector4(.073,.033,.009,.018), Vector4(.075,.035,.010,.025),
		Vector4(.071,.030,.009,.033),
	], red)
	lens.position = center
	lens.rotation.x = PI * .5
	for y in [-.018,0.0,.018]:
		_box("Moulded tail lens flute", Vector3(.129,.004,.005),
			center + Vector3(0,y,.034), Color("#cd3b30"))

func _build_dashboard(dark: Color, metal: Color, rubber: Color) -> void:
	var panel := Color("#343d41")
	var screen_tint := Color("#102b2d")
	_box("Instrument console", Vector3(.496,.133,.237), Vector3(.042,1.112,-1.024), dark)
	_box("Display support", Vector3(.102,.115,.118), Vector3(.218,1.214,-1.067), dark)
	var pod := _box("Sweeper display housing", Vector3(.271,.134,.069),
		Vector3(.218,1.310,-1.050), panel)
	pod.rotation.x = -.29
	_box("Display gasket", Vector3(.223,.101,.010), Vector3(-.013,.002,.034), rubber, pod)
	var screen := _box("Sweeper speed display", Vector3(.206,.087,.007),
		Vector3(-.013,.002,.041), screen_tint, pod)
	var speed_text: Label3D = world._station_sign(tr("%d km/h") % 0,
		Vector3(0,0,.006), .00056, Color("#dbf4ea"), 0.0, screen)
	speed_text.name = "Sweeper speed reading"
	world._size_world_sign(speed_text, .180)
	for y in [-.025,.018]:
		_box("Display function key", Vector3(.017,.020,.013), Vector3(.110,y,.040), dark, pod)
	for x in [-.173,-.105,-.037]:
		_box("Recessed console rocker", Vector3(.042,.010,.057), Vector3(x,1.183,-.981), rubber)
		_box("Rocker switch face", Vector3(.027,.010,.041), Vector3(x,1.192,-.981), panel)
		_box("Switch locator stripe", Vector3(.016,.004,.005), Vector3(x,1.198,-.988), metal)
	_box("Brush control armrest support", Vector3(.053,.302,.093), Vector3(.306,.806,-.195), dark)
	_box("Padded control armrest", Vector3(.130,.066,.186), Vector3(.306,.981,-.168), rubber)
	_box("Brush control panel", Vector3(.143,.056,.190), Vector3(.306,.974,-.339), panel)
	for x in [.269,.340]:
		_box("Brush control key", Vector3(.035,.015,.029), Vector3(x,1.008,-.287), Color("#508aa0"))
	_cylinder("Brush joystick gaiter", .021,.036,.035,Vector3(.306,1.020,-.384), rubber, vehicle)
	_cylinder("Brush joystick stalk", .012,.012,.070,Vector3(.306,1.060,-.384), metal, vehicle)
	_box("Brush joystick grip", Vector3(.055,.042,.044), Vector3(.306,1.104,-.384), rubber)

func _build_cab_controls(dark: Color, metal: Color, rubber: Color) -> void:
	var wheel := Node3D.new()
	wheel.name = "Steering wheel"
	wheel.position = Vector3(0, 1.27, -.69)
	wheel.rotation.x = .98
	vehicle.add_child(wheel)

	var ring := TorusMesh.new()
	ring.inner_radius = .133
	ring.outer_radius = .161
	ring.rings = 40
	ring.ring_segments = 10
	var rim := MeshInstance3D.new()
	rim.name = "Steering wheel rim"
	rim.mesh = ring
	rim.material_override = world._material(rubber)
	wheel.add_child(rim)
	_cylinder("Steering wheel hub", .065, .054, .035, Vector3.ZERO, dark, wheel)
	for index in 3:
		var angle := TAU * index / 3.0
		var spoke := _box("Steering wheel spoke %s" % index, Vector3(.105,.026,.031),
			Vector3(.095 * cos(angle), 0, -.095 * sin(angle)), dark, wheel)
		spoke.rotation.y = angle

	var column_base := Vector3(0, 1.06, -.99)
	var shaft := wheel.position - column_base
	var column := _cylinder("Steering column", .039, .048, shaft.length(),
		column_base + shaft * .5, dark, vehicle)
	column.quaternion = Quaternion(Vector3.UP, shaft.normalized())
	for x in [-.11, .11]:
		var pedal := _box("Pedal pad", Vector3(.082,.024,.113), Vector3(x,.66,-.81), rubber)
		pedal.rotation.x = -.35
		for bar in 3:
			_box("Pedal grip rib", Vector3(.065,.007,.011),
				Vector3(0,.015,(bar - 1) * .028), metal, pedal)

func _body_finish(color: Color, roughness: float, bottom: float, top: float, dust: float) -> ShaderMaterial:
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://environment/sweeper_body_finish.gdshader")
	finish.set_shader_parameter("finish_grain", preload("res://art/surfaces/paint.png"))
	finish.set_shader_parameter("paint", color)
	finish.set_shader_parameter("paint_roughness", roughness)
	finish.set_shader_parameter("dust_bottom", bottom)
	finish.set_shader_parameter("dust_top", top)
	finish.set_shader_parameter("dust_strength", dust)
	return finish

func _build_hopper(white: Color, dark: Color, metal: Color) -> void:
	_box("Hopper chassis crossmember", Vector3(.932,.087,.148), Vector3(0,.554,1.205), dark)
	for side in [-1, 1]:
		var bearing_x: float = .367 * side
		_box("Hopper front rest", Vector3(.124,.261,.191), Vector3(bearing_x,.654,.593), dark)
		_box("Hopper rear bearing pedestal", Vector3(.135,.242,.150), Vector3(bearing_x,.673,1.205), dark)
		var pin := _cylinder("Hopper tipping axle end", .041,.041,.161,
			Vector3(bearing_x,.734,1.205), metal, vehicle)
		pin.rotation.z = PI * .5
	var seal := Color("#363d40")
	var hopper := _build_rounded_shell("Tapered collection hopper", .833, [
		Vector4(.472,.490,.090,.780), Vector4(.512,.535,.120,.812),
		Vector4(.665,.714,.180,1.103), Vector4(.685,.729,.205,1.176),
		Vector4(.660,.715,.215,1.586), Vector4(.630,.700,.225,1.670),
		Vector4(.610,.690,.210,1.692),
	], white)
	hopper.material_override = _body_finish(white,.46,.78,1.13,.53)
	_build_rounded_shell("Hopper lid perimeter seal", .833, [
		Vector4(.610,.690,.215,1.686), Vector4(.620,.700,.220,1.696),
		Vector4(.628,.708,.220,1.708),
	], seal)
	_build_rounded_shell("Hopper lid", .833, [
		Vector4(.625,.707,.220,1.705), Vector4(.645,.725,.226,1.716),
		Vector4(.650,.727,.228,1.747), Vector4(.630,.710,.218,1.778),
		Vector4(.600,.680,.200,1.792),
	], white, .45)

	var gasket := _build_rounded_shell("Discharge door gasket", 0.0, [
		Vector4(.540,.248,.082,-.109), Vector4(.618,.272,.059,0.0), Vector4(.618,.272,.059,.027),
	], seal)
	gasket.position = Vector3(0,1.390,1.548)
	gasket.rotation.x = PI * .5
	var hatch := _build_rounded_shell("Rear discharge hatch", 0.0, [
		Vector4(.585,.235,.047,.0), Vector4(.600,.250,.058,.013),
		Vector4(.589,.242,.052,.034), Vector4(.565,.220,.041,.045),
	], white, .48)
	hatch.position = Vector3(0,1.390,1.573)
	hatch.rotation.x = PI * .5
	_box("Rear splash flap", Vector3(1.15,.122,.025), Vector3(0,1.171,1.603), dark).rotation.x = -.20
	var splash_clamp := _box("Splash flap clamping rail", Vector3(1.156,.027,.021),Vector3(0,1.221,1.620),metal)
	for index in 6:
		var x := lerpf(-.53,.53,float(index) / 5.0)
		var rivet := _cylinder("Splash flap rivet", .008,.008,.008,Vector3(x,0,.013),dark,splash_clamp)
		rivet.rotation.x = PI * .5
	for side in [-1, 1]:
		_build_hopper_hardware(side, dark, metal)

func _build_hopper_hardware(side: int, dark: Color, metal: Color) -> void:
	var x := .438 * side
	_box("Hatch hinge fixed leaf", Vector3(.149,.067,.116), Vector3(x,1.663,1.552), dark)
	_box("Hatch hinge moving leaf", Vector3(.107,.061,.033), Vector3(x,1.609,1.607), metal)
	for offset in [-.054, .0, .054]:
		var pin := _cylinder("Hatch hinge knuckle", .024,.024,.047,
			Vector3(x + offset,1.635,1.626), metal if offset == 0.0 else dark, vehicle)
		pin.rotation.z = PI * .5
	var axle := _cylinder("Hatch hinge through-pin", .012,.012,.171,Vector3(x,1.635,1.626),metal,vehicle)
	axle.rotation.z = PI * .5
	var latch_x := .471 * side
	_box("Hatch latch bracket", Vector3(.097,.109,.023), Vector3(latch_x,1.322,1.620), dark)
	var latch := _box("Hatch latch handle", Vector3(.034,.091,.022), Vector3(latch_x,1.331,1.643), metal)
	latch.rotation.z = .24 * side
	for y in [1.286,1.361]:
		var bolt := _cylinder("Hatch latch fastener", .009,.009,.009,Vector3(latch_x,y,1.635),metal,vehicle)
		bolt.rotation.x = PI * .5
	_box("Rear indicator lens %s" % side, Vector3(.149,.046,.017), Vector3(x,1.469,1.626), Color("#e8a82e"))

func _place(step := 0.0) -> void:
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
		fit_brush_support(brush)
	fit_suction_supports(vehicle,step)

func advance(delta: float) -> void:
	var step := delta * SPEED
	var length := route.get_baked_length()
	var from := vehicle.position
	var ahead := route.sample_baked(fposmod(distance + step + 2.2, length))
	ahead.y = world._surface_height(ahead.x, ahead.z)
	if _approach_blocked(from, ahead):
		_pose_patrol_steering(0.0, delta)
		return
	var tangent_now := route.sample_baked(fposmod(distance + .22, length)) - route.sample_baked(distance)
	var tangent_ahead := route.sample_baked(fposmod(distance + .82, length)) - route.sample_baked(fposmod(distance + .60, length))
	var turn := clampf(-tangent_now.signed_angle_to(tangent_ahead, Vector3.UP) * 2.0, -0.55, 0.55)
	_pose_patrol_steering(turn, delta)
	var previous := distance
	distance = fposmod(distance + step, length)
	_place(step)
	world._roll_wheels(wheels, step)
	for i in brushes.size():
		brushes[i].rotate_y(step * (10.0 if i == 0 else -10.0))
	if distance < previous:
		for leaf in debris:
			leaf.show()
	sweep_leaves(brushes)

func _pose_patrol_steering(target: float, delta: float) -> void:
	var next := move_toward(patrol_steering, target, delta * 2.5)
	if is_equal_approx(next, patrol_steering):
		return
	patrol_steering = next
	for knuckle: Node3D in patrol_knuckles:
		knuckle.rotation.y = -next
	patrol_wheel.basis = patrol_wheel_basis * Basis(Vector3.UP, -next * 3.0)
	for shoulder: Node3D in patrol_driver.get_meta("arms"):
		var hand: Node3D = shoulder.get_node("Hand")
		var side := signf(shoulder.position.x)
		var radial := Vector3.RIGHT * side * .147
		hand.basis = Basis.from_scale(Vector3(side, 1, 1))
		world._fit_driver_arm(shoulder, patrol_wheel.to_global(radial))

func sweep_leaves(active_brushes: Array[Node3D]) -> void:
	# Rebuild the contact list on the first visible leaf, including after a vehicle swap.
	var sampled := false
	for leaf in debris:
		if leaf.visible:
			if not sampled:
				_brush_contacts.resize(active_brushes.size())
				for i in active_brushes.size():
					_brush_contacts[i] = active_brushes[i].global_position - Vector3.UP * BRUSH_GROUND_OFFSET
				sampled = true
			var point := leaf.global_position
			for contact in _brush_contacts:
				if point.distance_squared_to(contact) < BRUSH_RADIUS * BRUSH_RADIUS:
					leaf.hide()
					world.vehicle_audio.sweep_leaf(world, point, false)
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
				world.vehicle_audio.sweep_leaf(world, leaf.global_position, true)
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
	for person: Node3D in world._mission_pedestrians():
		if _overlaps_approach(person, Vector2(.35, .35), from, ahead):
			return true
	var companions: Array[AABB] = []
	for entry in world.walker_data:
		if _overlaps_approach(entry.actor, Vector2(.35, .35), from, ahead):
			return true
		world._append_walker_companions(companions, entry)
	for bounds in companions:
		if bounds.grow(.8).intersects_segment(from, ahead) != null:
			return true
	return false

func _overlaps_approach(actor: Node3D, half_size: Vector2, from: Vector3, ahead: Vector3) -> bool:
	if not actor.is_visible_in_tree():
		return false
	var center := actor.global_position
	var half := Vector3(half_size.x + .8, world.TRAFFIC_DECK_CLEARANCE, half_size.y + .8)
	return AABB(center - half, 2 * half).intersects_segment(from, ahead) != null
