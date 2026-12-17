extends SceneTree
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
var output := ""
var model_path := ""


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="): model_path = argument.trim_prefix("--model=")
		if argument.begins_with("--output-dir="): output = argument.trim_prefix("--output-dir=")
	assert(model_path.is_absolute_path() and output.is_absolute_path())
	verify.call_deferred()


func verify() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	assert(document.append_from_file(model_path, state) == OK)
	var model := document.generate_scene(state) as Node3D
	assert(model != null)
	var rig := Rig.new()
	rig.bind(model) # Must also solve before entering a SceneTree.
	for axle in 3:
		assert(rig.roles["wheel_%d_L" % axle].position.x > 0 and rig.roles["wheel_%d_R" % axle].position.x < 0, "Left/right wheel roles are physical driver sides with +Z nose")
	var chrome_ends: Dictionary = {}
	for item in rig.cylinders:
		var slider: Node3D = item.slider
		var mesh_nodes := slider.find_children("*", "MeshInstance3D", true, false)
		assert(mesh_nodes.size() == 1, "One actual chrome mesh is required per slider")
		var part: MeshInstance3D = mesh_nodes[0]
		var bounds := part.mesh.get_aabb()
		chrome_ends[item.role] = part.transform * Vector3(0, bounds.end.y, 0)
	root.add_child(model)
	model.transform = Transform3D(Basis(Vector3.UP, 0.63), Vector3(12, 4, -7))
	var max_error := 0.0
	var minimum_retained_rod := INF
	var minimum_exposed := INF
	var maximum_exposed := 0.0
	var poses := 0
	var hinge := Rig.relative_transform(rig.roles.tip, model).origin
	for steering in range(-45, 46):
		for tipping in range(70):
			rig.pose(steering, tipping)
			poses += 1
			assert(Rig.relative_transform(rig.roles.tip, model).origin.distance_to(hinge) < 0.00001)
			assert(absf(rad_to_deg(rig.roles.front.rotation.y) - steering) < 0.0001)
			assert(absf(rad_to_deg(rig.roles.tip.rotation.x) + tipping) < 0.0001)
			for item in rig.cylinders:
				var ram: Node3D = item.ram
				var tip: Node3D = item.end
				var target: Node3D = item.target
				assert(ram.basis.is_conformal() and ram.basis.determinant() > 0)
				var error := tip.global_position.distance_to(target.global_position)
				max_error = maxf(max_error, error)
				assert(error < 0.00005, "Cylinder pin misses its body anchor: " + item.role)
				var length := tip.position.y
				var exposed: float = length - item.barrel
				assert(exposed > 0.01 and exposed < item.max_stroke)
				minimum_retained_rod = minf(minimum_retained_rod, item.barrel_body_length - exposed)
				minimum_exposed = minf(minimum_exposed, exposed)
				maximum_exposed = maxf(maximum_exposed, exposed)
				var slider: Node3D = item.slider
				var rod_end: Vector3 = ram.transform * (slider.transform * chrome_ends[item.role])
				var expected_end := tip.position - Vector3(0, item.eye_offset, 0)
				max_error = maxf(max_error, rod_end.distance_to(ram.transform * expected_end))
				assert(max_error < 0.00005, "Chrome rod does not meet the fixed-size eye")
	# Limit clamping and reverse must restore every authored wheel pivot.
	rig.pose(500, 500)
	assert(rig.steering_degrees == 45 and rig.tip_degrees == 69)
	rig.pose(-500, -500)
	assert(rig.steering_degrees == -45 and rig.tip_degrees == 0)
	var wheel_steps := 0
	for step in range(1, 21):
		var distances := PackedFloat64Array()
		for index in 6: distances.append(step * 0.13 + index * 0.03)
		rig.roll_wheels(distances)
		for index in 6:
			var wheel: Node3D = rig.roles[Rig.WHEEL_ROLES[index]]
			assert(wheel.position.distance_to(rig.wheel_rest[index].origin) < 0.000001)
			var expected := Basis(Vector3.RIGHT, distances[index] / rig.tire_radius)
			assert(wheel.basis.is_equal_approx(rig.wheel_rest[index].basis * expected))
			distances[index] = -distances[index]
		rig.roll_wheels(distances)
		for index in 6:
			assert(rig.roles[Rig.WHEEL_ROLES[index]].transform.is_equal_approx(rig.wheel_rest[index]))
		wheel_steps += 12
	rig.pose(0, 0)
	var result := {"pass": true, "poses": poses, "wheel_forward_reverse_checks": wheel_steps,
		"cylinder_pin_max_error_m": max_error, "min_rod_retained_m": minimum_retained_rod,
		"minimum_exposed_m": minimum_exposed, "maximum_exposed_m": maximum_exposed,
		"scope": "linkage kinematics, rigid pin alignment, stroke envelope, clamp, wheel pivots; not collision or gameplay"}
	FileAccess.open(output.path_join("kinematics.json"), FileAccess.WRITE).store_string(JSON.stringify(result, "\t") + "\n")
	print("AX40_KINEMATICS ", JSON.stringify(result))
	model.free()
	quit()
