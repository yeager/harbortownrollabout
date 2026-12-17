extends SceneTree
const Rig = preload("res://scripts/articulated_dumper_rig.gd")
const Driver = preload("res://scripts/articulated_dumper_driver.gd")
var output := ""
var model_path := ""
var capture := false


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--model="): model_path = argument.trim_prefix("--model=")
		if argument.begins_with("--output-dir="): output = argument.trim_prefix("--output-dir=")
		if argument == "--capture": capture = true
	assert(model_path.is_absolute_path() and output.is_absolute_path())
	assert(not capture or DisplayServer.get_name() != "headless")
	verify.call_deferred()


func verify() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	var baseline := Node.get_orphan_node_ids()
	# Use actual production figure/limb helpers without starting an entire city.
	var provider = preload("res://scripts/main.gd").new()
	var stage := Node3D.new()
	root.add_child(stage)
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	assert(document.append_from_file(model_path, state) == OK)
	var model := document.generate_scene(state) as Node3D
	stage.add_child(model)
	if not capture: model.transform = Transform3D(Basis(Vector3.UP, 0.4), Vector3(12, 3, -7))
	var rig := Rig.new()
	rig.bind(model)
	var camera: Camera3D
	if capture: camera = _camera(stage)
	var reports := []
	for alma in [false, true]:
		provider._make_walker("SUV driver", 0, 0, 1, Color("#a85641") if alma else Color("#648faa"), Color("#30414d"))
		var actor: Node3D = provider.walker_data.pop_back().actor
		actor.get_node("Face").mesh = preload("res://characters/AlmaFace.obj") if alma else preload("res://characters/Face.obj")
		actor.get_node("AxelPortrait").visible = not alma
		actor.get_node("AlmaPortrait").visible = alma
		actor.get_node("Hair").mesh = preload("res://characters/Bob.obj") if alma else preload("res://characters/Hair.obj")
		actor.get_node("Jacket/WeatherClothing").hide() # Indoor, summer-clothed fit scope.
		provider._build_driving_legs(actor, "CarLegs", Vector3(0.16, 0.76, -0.35), Vector3(0.15, 0.4, -0.5))
		actor.get_node("CarLegs").show() # Simulate the currently active previous vehicle pose.
		actor.reparent(stage, false)
		var driver := Driver.new()
		driver.bind(provider, rig, actor, alma)
		assert(not actor.get_node("CarLegs").visible, "Previous vehicle legs must be hidden")
		var front: Node3D = rig.roles.front
		var head := _bounds(front, actor.get_node("Face")).merge(_bounds(front, actor.get_node("Hair")))
		var face_bottom := head.position.y
		for part: MeshInstance3D in actor.find_children("*", "MeshInstance3D", true, false):
			if part.is_visible_in_tree() and _bounds(front, part).end.y > face_bottom: head = head.merge(_bounds(front, part))
		var headroom := INF
		var roof_faces := _upper_faces(front, model)
		for sample in [Vector2.ZERO, Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			var point := Vector3(head.get_center().x + sample.x * head.size.x * 0.5, head.end.y, head.get_center().z + sample.y * head.size.z * 0.5)
			var nearest := INF
			for i in range(0, roof_faces.size(), 3):
				var hit: Variant = Geometry3D.segment_intersects_triangle(point + Vector3.UP, point, roof_faces[i], roof_faces[i + 1], roof_faces[i + 2])
				if hit != null: nearest = minf(nearest, hit.y - point.y)
			assert(is_finite(nearest), "Head must lie under actual roof geometry")
			headroom = minf(headroom, nearest)
		assert(headroom > 0.08, "At least 80mm headroom is required; actual=" + str(headroom))
		var trousers := _bounds(front, actor.get_node("TrouserSeat"))
		var hip := Rig.relative_transform(rig.roles.driver_hip, front).origin
		var upper := Vector3(0, -INF, 0)
		var lower := Vector3(0, INF, 0)
		for part: MeshInstance3D in rig.roles.steering_control.find_children("*", "MeshInstance3D", true, false):
			for vertex: Vector3 in part.mesh.get_faces():
				var point := front.to_local(part.to_global(vertex))
				if point.y > upper.y: upper = point
				if point.y < lower.y: lower = point
		assert(upper.z - lower.z > 0.10, "Upper steering rim must lean toward +Z windshield, lower toward driver")
		assert(absf(trousers.position.y - hip.y) < 0.001)
		assert(absf(trousers.get_center().x) < 0.001, "Driver belongs on the machine centreline")
		var cushion_hits := _ray_parts(model, actor, front, hip + Vector3.UP * 0.08, hip - Vector3.UP * 0.08)
		assert(not cushion_hits.is_empty())
		var cushion_y: float = cushion_hits[0].point.y
		assert(absf(cushion_y - hip.y - 0.008) < 0.002, "Trouser seat must sink 8mm into actual cushion geometry")
		var back_gap := _backrest_gap(front, actor, rig.roles.driver_seat)
		assert(back_gap > -0.008 and back_gap < 0.04, "Backrest must support central jacket back; median signed gap=" + str(back_gap))
		var foot := Rig.relative_transform(rig.roles.driver_foot_contact, front).origin
		var floor := Rig.relative_transform(rig.roles.cab_floor, front).origin
		var support_error := 0.0
		for index in 4:
			var support: Node3D = rig.roles["driver_footrest_support_%d" % index]
			var meshes := support.find_children("*", "MeshInstance3D", true, false)
			assert(meshes.size() == 1)
			var bounds := _bounds(front, meshes[0])
			support_error = maxf(support_error, absf(bounds.position.y - floor.y))
			support_error = maxf(support_error, absf(bounds.end.y - foot.y + 0.04))
		assert(support_error < 0.001, "Adjustable footboard supports must meet floor AND board at both profile heights")
		var shoe_error := 0.0
		var pedal_gap := 0.0
		for shoe: MeshInstance3D in driver.legs.get_children():
			if not String(shoe.name).ends_with("boot"): continue
			shoe_error = maxf(shoe_error, absf(_bounds(front, shoe).position.y - foot.y))
			var gap := _pedal_gap(front, rig.roles.driver_footrest, shoe)
			assert(is_finite(gap) and gap < 0.055, "Toe must lie within 55mm of actual pedal geometry; gap=" + str(gap))
			pedal_gap = maxf(pedal_gap, gap)
		assert(shoe_error < 0.001, "Soles must rest on the real footboard plane")
		var grip_error := 0.0
		var reach_max := 0.0
		var knee_checks := 0
		for angle in [-70, -45, 0, 45, 70]:
			driver.pose_hands(angle)
			var wheel: Node3D = rig.roles.steering_control
			for shoulder: Node3D in actor.get_meta("arms"):
				var hand := shoulder.get_node("Hand") as Node3D
				var palm: Vector3 = hand.to_global(provider.PALM_GRIP)
				var local := wheel.to_local(palm)
				grip_error = maxf(grip_error, absf(local.length() - Driver.GRIP_RADIUS))
				reach_max = maxf(reach_max, shoulder.to_local(hand.global_position).length())
				assert(grip_error < 0.001)
				assert(reach_max < 0.80, "Arm must not stretch to meet the wheel")
			for leg: MeshInstance3D in driver.legs.get_children():
				if String(leg.name).ends_with("boot"): continue
				for part: MeshInstance3D in wheel.find_children("*", "MeshInstance3D", true, false):
					assert(not _surface_hit(leg, part) and not _surface_hit(part, leg), "Knee/trouser surface crosses the actual rim/hub/spokes")
					knee_checks += 1
			if capture:
				camera.position = Vector3(3.2, 3.2, 1.65)
				camera.look_at(Vector3(0, 2.85, 1.45))
				camera.fov = 43
				await _shot(("alma" if alma else "axel") + "-side-%d" % angle)
		for articulation in [-45, 45]:
			rig.pose(articulation, 69)
			driver.pose_hands(45)
			for shoulder: Node3D in actor.get_meta("arms"):
				var hand: Node3D = shoulder.get_node("Hand")
				var point: Vector3 = rig.roles.steering_control.to_local(hand.to_global(provider.PALM_GRIP))
				assert(absf(point.length() - Driver.GRIP_RADIUS) < 0.001)
		rig.pose(0, 0)
		driver.pose_hands(0)
		var eye := _eye(front, actor, alma)
		var display := Rig.relative_transform(rig.roles.copilot_display, front).origin
		assert(display.x < -0.4, "Portrait display belongs on driver's RIGHT when looking +Z")
		var display_hits := _ray_parts(model, actor, front, display - Vector3(0, 0, 0.03), display + Vector3(0, 0, 0.03))
		assert(not display_hits.is_empty() and display_hits[0].point.distance_to(display) < 0.001, "Display anchor must meet the actual display face")
		var sight_rays := 0
		for yaw in [-30, -20, -10, 0, 10, 20, 30]:
			for pitch in [-8, 2]:
				var direction := Vector3(0, 0, 1).rotated(Vector3.RIGHT, deg_to_rad(-pitch)).rotated(Vector3.UP, deg_to_rad(yaw))
				var hits := _ray_parts(model, actor, front, eye + direction * 0.10, eye + direction * 60)
				assert(not hits.is_empty(), "Sight sample must cross actual glazing")
				var glass_hits := 0
				for hit in hits:
					if hit.transparent: glass_hits += 1
					else: assert(false, "Opaque cab obstruction on sight sample: " + hit.name)
				assert(glass_hits > 0)
				sight_rays += 1
		reports.append({"profile": "Alma" if alma else "Axel", "stature": driver.stature, "headroom_m": headroom,
			"shoe_height_error_m": shoe_error, "palm_rim_error_m": grip_error, "arm_reach_local_m": reach_max,
			"eye_in_front_frame": str(eye), "hip_in_front_frame": str(hip), "footrest_height_m": foot.y,
			"actual_cushion_compression_m": cushion_y - hip.y, "unobstructed_glazing_rays": sight_rays})
		reports[-1]["toe_pedal_forward_gap_m"] = pedal_gap
		reports[-1]["knee_wheel_mesh_pair_checks"] = knee_checks
		reports[-1]["median_jacket_backrest_gap_m"] = back_gap
		reports[-1]["footboard_support_endpoint_error_m"] = support_error
		reports[-1]["steering_upper_lower_forward_offset_m"] = upper.z - lower.z
		if capture:
			camera.position = Vector3(-2.0, 3.1, 3.3)
			camera.look_at(Vector3(0, 2.85, 1.45))
			camera.fov = 43
			await _shot(("alma" if alma else "axel") + "-front")
			actor.hide()
			camera.position = eye
			camera.look_at(eye + Vector3(0, -0.55, 2.0))
			camera.fov = 75
			await _shot(("alma" if alma else "axel") + "-pov")
			camera.look_at(eye + Vector3(-0.6, -0.4, 1.3))
			await _shot(("alma" if alma else "axel") + "-glance-right")
			actor.show()
			var hidden: Array[Node3D] = []
			for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
				if actor.is_ancestor_of(part) or rig.roles.cab_interior.is_ancestor_of(part): continue
				if part.visible: hidden.append(part); part.hide()
			camera.position = Vector3(2.2, 2.7, 1.4)
			camera.look_at(Vector3(0, 2.65, 1.65))
			camera.fov = 43
			await _shot(("alma" if alma else "axel") + "-cutaway")
			for part in hidden: part.show()
		actor.free()
	var result := {"pass": true, "profiles": reports, "scope": "actual playable meshes, indoor summer appearance, static seating and five hand/rim poses; normal gameplay and full limb/cabin collision proof pending"}
	FileAccess.open(output.path_join("seating.json"), FileAccess.WRITE).store_string(JSON.stringify(result, "\t") + "\n")
	print("AX40_SEATING ", JSON.stringify(result))
	stage.free()
	provider.free()
	# Main's detached constructor owns UI/vehicle Nodes not parented until _ready.
	# Dispose only newly allocated orphan roots from THIS isolated fixture.
	for id in Node.get_orphan_node_ids():
		if id in baseline: continue
		var node = instance_from_id(id)
		if is_instance_valid(node) and node is Node and node.get_parent() == null: node.free()
	quit()


func _bounds(space: Node3D, part: MeshInstance3D) -> AABB:
	return (space.global_transform.affine_inverse() * part.global_transform) * part.mesh.get_aabb()


func _ray_parts(model: Node3D, actor: Node3D, space: Node3D, start: Vector3, end: Vector3) -> Array:
	var result := []
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if actor.is_ancestor_of(part) or not part.is_visible_in_tree(): continue
		var pose := space.global_transform.affine_inverse() * part.global_transform
		var inverse := pose.affine_inverse()
		var hit := part.mesh.generate_triangle_mesh().intersect_segment(inverse * start, inverse * end)
		if hit.is_empty(): continue
		var point: Vector3 = pose * hit.position
		var finish := part.mesh.surface_get_material(0) as BaseMaterial3D
		result.append({"point": point, "distance": start.distance_to(point), "name": String(part.name),
			"transparent": finish != null and finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED})
	result.sort_custom(func(a, b): return a.distance < b.distance)
	return result


func _surface_hit(a: MeshInstance3D, b: MeshInstance3D) -> bool:
	var pose := b.global_transform.affine_inverse() * a.global_transform
	var faces: PackedVector3Array = pose * a.mesh.get_faces()
	var target := b.mesh.generate_triangle_mesh()
	for i in range(0, faces.size(), 3):
		for edge in 3:
			if not target.intersect_segment(faces[i + edge], faces[i + (edge + 1) % 3]).is_empty(): return true
	return false


func _pedal_gap(front: Node3D, controls: Node3D, shoe: MeshInstance3D) -> float:
	var pedal_faces := PackedVector3Array()
	for part: MeshInstance3D in controls.find_children("*", "MeshInstance3D", true, false):
		var local_faces: PackedVector3Array = Rig.relative_transform(part, controls) * part.mesh.get_faces()
		for i in range(0, local_faces.size(), 3):
			var allowed := true
			for j in 3: allowed = allowed and local_faces[i + j].y >= 2.229 and local_faces[i + j].y <= 2.421
			if allowed:
				for j in 3: pedal_faces.append(Rig.relative_transform(controls, front) * local_faces[i + j])
	assert(not pedal_faces.is_empty())
	var minimum := INF
	for surface in shoe.mesh.get_surface_count():
		for vertex: Vector3 in shoe.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
			if vertex.z > shoe.mesh.get_aabb().position.z + 0.018: continue
			var toe := front.to_local(shoe.to_global(vertex))
			for i in range(0, pedal_faces.size(), 3):
				var hit: Variant = Geometry3D.segment_intersects_triangle(toe - Vector3(0, 0, 0.01), toe + Vector3(0, 0, 0.09), pedal_faces[i], pedal_faces[i + 1], pedal_faces[i + 2])
				if hit != null: minimum = minf(minimum, absf(hit.z - toe.z))
	return minimum


func _backrest_gap(front: Node3D, actor: Node3D, seat: Node3D) -> float:
	var jacket := actor.get_node("Jacket") as MeshInstance3D
	var gaps := PackedFloat64Array()
	for surface in jacket.mesh.get_surface_count():
		for vertex: Vector3 in jacket.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
			if absf(vertex.x) >= 0.10 or absf(vertex.y) >= 0.12 or vertex.z < 0.08: continue
			var point := front.to_local(jacket.to_global(vertex))
			var hits := _ray_parts(seat, actor, front, point + Vector3(0, 0, 0.02), point - Vector3(0, 0, 0.30))
			assert(not hits.is_empty(), "Central jacket back must face actual backrest geometry")
			gaps.append(point.z - hits[0].point.z)
	assert(gaps.size() > 20)
	gaps.sort()
	return gaps[gaps.size() / 2]


func _upper_faces(space: Node3D, model: Node3D) -> PackedVector3Array:
	var result := PackedVector3Array()
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if _bounds(space, part).end.y < 3.45: continue
		result.append_array((space.global_transform.affine_inverse() * part.global_transform) * part.mesh.get_faces())
	return result


func _eye(space: Node3D, actor: Node3D, alma: bool) -> Vector3:
	var portrait: Node3D = actor.get_node("AlmaPortrait" if alma else "AxelPortrait")
	var sum := Vector3.ZERO
	var count := 0
	for part: MeshInstance3D in portrait.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			if part.mesh.surface_get_material(surface).resource_name != "Pupil": continue
			for vertex: Vector3 in part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
				sum += space.to_local(part.to_global(vertex)); count += 1
	assert(count > 0)
	return sum / count


func _camera(stage: Node3D) -> Camera3D:
	root.size = Vector2i(1280, 900)
	root.msaa_3d = Viewport.MSAA_4X
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -25, 0)
	sun.light_energy = 1.1
	stage.add_child(sun)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.35, 0.43, 0.50)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.8, 0.85, 1)
	world.environment.ambient_light_energy = 0.75
	stage.add_child(world)
	var camera := Camera3D.new()
	camera.current = true
	camera.near = 0.04
	stage.add_child(camera)
	return camera


func _shot(label: String) -> void:
	for frame in 4: await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(label + ".png")) == OK)
