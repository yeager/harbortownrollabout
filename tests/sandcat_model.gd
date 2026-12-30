extends SceneTree
## Isolated asset import/locale/axle checks and optional graphical review.
func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	TranslationServer.set_locale("sv")
	var model := load("res://vehicles/sandcat.tscn").instantiate() as Node3D
	root.add_child(model)
	await process_frame
	assert(model.markings.size() == 3)
	_check_surfaces(model)
	for label in model.markings:
		assert(label.text == "POLIS")
	TranslationServer.set_locale("en")
	await process_frame
	for label in model.markings:
		assert(label.text == "POLICE")
	TranslationServer.set_locale("sv")
	var pivots: Array[Node3D] = []
	for title in ["Front_wheel_L", "Front_wheel_R", "Rear_wheel_L", "Rear_wheel_R"]:
		var pivot := model.find_child(title, true, false) as Node3D
		assert(pivot != null, "Missing axle pivot: " + title)
		pivots.append(pivot)
		assert(absf(pivot.global_position.y - model.TIRE_RADIUS) < .001)
	assert(absf(pivots[0].global_position.z - pivots[2].global_position.z - 3.36 * model.LONGITUDINAL_SCALE) < .001)
	assert(model.find_child("Driver_seat_anchor", true, false) != null)
	assert(model.find_child("Steering_wheel_anchor", true, false) != null)
	# Inspect exported rim vertices, not just the control node or its anchor.
	# This standalone model faces +Z; its upper rim must be nearer the windshield.
	var rim := model.find_child("Steering_rim", true, false) as MeshInstance3D
	var points: Array[Vector3] = []
	for surface in rim.mesh.get_surface_count():
		for vertex: Vector3 in rim.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
			points.append(model.to_local(rim.to_global(vertex)))
	var center := Vector3.ZERO
	for point in points: center += point
	center /= points.size()
	var anchor: Node3D = model.find_child("Steering_wheel_anchor", true, false)
	assert(model.to_local(anchor.global_position).distance_to(center) < .001, "Steering anchor must match the exported rim center")
	assert(model.to_local(model.steering_control.global_position).distance_to(center) < .001, "Steering must rotate around the actual rim center")
	var low := INF
	var high := -INF
	for point in points:
		low = minf(low, point.y)
		high = maxf(high, point.y)
	var top := Vector3.ZERO
	var bottom := Vector3.ZERO
	var top_count := 0
	var bottom_count := 0
	for point in points:
		if point.y > high - .006:
			top += point
			top_count += 1
		if point.y < low + .006:
			bottom += point
			bottom_count += 1
	top /= top_count
	bottom /= bottom_count
	assert(top.z - bottom.z > .08, "Upper steering rim toward windshield; lower rim toward driver")
	assert(top.y - bottom.y > .20, "Retain a comfortably upright steering wheel")
	print("Sandcat rim upper-minus-lower: ", top - bottom)
	if DisplayServer.get_name() != "headless":
		var world := WorldEnvironment.new()
		world.environment = Environment.new()
		world.environment.background_mode = Environment.BG_COLOR
		world.environment.background_color = Color("a2b9c9")
		world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		world.environment.ambient_light_color = Color.WHITE
		world.environment.ambient_light_energy = .65
		root.add_child(world)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-42, -35, 0)
		sun.light_energy = 1.3
		root.add_child(sun)
		var ground := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(30, 30)
		ground.mesh = plane
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color("747d80")
		finish.roughness = .9
		ground.material_override = finish
		root.add_child(ground)
		var camera := Camera3D.new()
		root.add_child(camera)
		camera.fov = 35
		camera.position = Vector3(7, 4.0, 8)
		camera.look_at(Vector3(0, 1.25, 0))
		camera.current = true
		for frame in 12: await process_frame
		for argument in OS.get_cmdline_user_args():
			if argument.begins_with("--images="):
				var directory := argument.trim_prefix("--images=")
				DirAccess.make_dir_recursive_absolute(directory)
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(directory.path_join("sandcat-front.png"))
				camera.position = Vector3(-7, 3.3, -8)
				camera.look_at(Vector3(0, 1.3, 0))
				for frame in 6: await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(directory.path_join("sandcat-rear.png"))
	print("Sandcat asset: import, four axle pivots and localized markings passed")
	quit()

func _check_surfaces(model: Node3D) -> void:
	var paint: StandardMaterial3D
	var panels := 0
	var glazing := 0
	var closed_trim := 0
	var tyres := 0
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var source := part.mesh.surface_get_material(surface) as StandardMaterial3D
			if not source:
				continue
			var finish := part.get_active_material(surface) as StandardMaterial3D
			if source.resource_name == "Sandcat_midnight_blue":
				assert(finish != source and finish.albedo_color == source.albedo_color)
				assert(finish.normal_enabled and finish.normal_texture and finish.roughness_texture)
				assert(finish.cull_mode == source.cull_mode and finish.metallic == 0.0)
				assert(not paint or finish == paint)
				paint = finish
				panels += 1
			elif source.resource_name == "Sandcat_armored_glass":
				assert(finish != source and finish.cull_mode == BaseMaterial3D.CULL_BACK)
				assert(finish.albedo_color == source.albedo_color and is_equal_approx(finish.albedo_color.a, .38))
				_check_closed_surface(part.mesh, surface, true)
				glazing += 1
			elif source.resource_name == "Sandcat_tire_rubber":
				assert(finish.cull_mode == BaseMaterial3D.CULL_BACK)
				_check_closed_surface(part.mesh, surface)
				tyres += 1
			elif source.resource_name == "Sandcat_black_armor_trim":
				if part.name == "Sandcat_fixed_01":
					assert(finish.cull_mode == BaseMaterial3D.CULL_BACK)
					_check_closed_surface(part.mesh, surface)
					closed_trim += 1
				else:
					assert(finish == source)
	assert(panels == 2 and glazing == 1 and tyres == 4 and closed_trim == 1)

func _check_closed_surface(mesh: Mesh, surface: int, unique_edges := false) -> void:
	# Use only the selected surface. The steel wheel inserts have open edges.
	var arrays := mesh.surface_get_arrays(surface)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var edges := {}
	for i in range(0, indices.size(), 3):
		for j in 3:
			var edge := [points[indices[i+j]], points[indices[i+(j+1)%3]]]
			if unique_edges:
				assert(not edges.has(edge))
			# Some tread blocks share a quantized edge after import. Count both directions.
			edges[edge] = edges.get(edge, 0) + 1
	assert(not edges.is_empty())
	for edge in edges:
		assert(edges[edge] == edges.get([edge[1], edge[0]], 0))
