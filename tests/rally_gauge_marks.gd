extends SceneTree
## Run graphically so MultiMesh instance transforms are available.

func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("The gauge comparison requires a graphical renderer.")
		quit(2)
		return
	verify.call_deferred()

func verify() -> void:
	root.disable_3d = true
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	check_part_groups(game, preload("res://vehicles/taxi.glb"), "Taxi instrument graduation", 36)
	check_part_groups(game, preload("res://vehicles/porsje_911_turbo86.glb"), "Turbo dial tick", 45)
	check_part_groups(game, preload("res://vehicles/bargare.glb"), "Loading lip fastener", 11, 1)
	var view := SubViewport.new()
	view.own_world_3d = true
	view.size = Vector2i(960, 760)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var source := preload("res://vehicles/rally_coupe.glb")
	var original := source.instantiate()
	var revised := source.instantiate()
	game._group_quattro_marks(revised)
	game._group_quattro_intakes(revised)
	check_instances(original, revised, "Gauge tick*", 65)
	check_instances(original, revised, "Bumper intake*", 48)
	assert(revised.find_children("Bumper intake*", "MultiMeshInstance3D", true, false).size() == 6)
	for model in [original, revised]:
		view.add_child(model)
		game._fit_quattro_gauges(model)
	var camera := Camera3D.new()
	camera.near = .004
	camera.fov = 39
	view.add_child(camera)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	camera.environment = env
	for night in [false, true]:
		game._update_quattro_gauge_light(float(night))
		env.ambient_light_energy = .08 if night else .62
		for i in 3:
			var target := [Vector3(.412,.861,.403), Vector3(.35,.861,.403), Vector3(0,.617,.196)][i] as Vector3
			var eye := [Vector3(.412,.866,.277), Vector3(.36,.936,-.086), Vector3(.035,.643,-.109)][i] as Vector3
			camera.look_at_from_position(eye, target)
			var baseline: Image
			for model in [original, revised]:
				original.visible = model == original
				revised.visible = model == revised
				game.quattro_speed_needle = model.find_child("KvattroSpeedNeedle", true, false)
				game._update_road_speed_needles(100.0 / 3.6 if night else 0.0)
				assert(is_equal_approx(game.quattro_speed_needle.rotation_degrees.z, -105.0 if night else 0.0))
				for frame in 4:
					await RenderingServer.frame_post_draw
				var image := view.get_texture().get_image()
				if model == original:
					baseline = image
				else:
					var changed := 0
					var bright := 0
					for y in image.get_height():
						for x in image.get_width():
							var colour := image.get_pixel(x, y)
							changed += int(colour != baseline.get_pixel(x, y))
							bright += int(colour.g > .4)
					print("Gauge comparison ", night, " ", i, " changed ", changed, " bright ", bright)
					assert(bright > 500 and changed < 80)
	game._finish_quit(false)

func check_part_groups(game, source: PackedScene, prefix: String, count: int, groups := 2) -> void:
	var original := source.instantiate() as Node3D
	var revised := source.instantiate() as Node3D
	game._group_matching_parts(revised, prefix)
	var pattern := prefix + "*"
	assert(revised.find_children(pattern, "MultiMeshInstance3D", true, false).size() == groups)
	assert(revised.find_children(pattern, "MeshInstance3D", true, false).is_empty())
	check_instances(original, revised, pattern, count)
	original.free()
	revised.free()
	print(prefix, " matched all ", count, " parts across ", groups, " groups.")

func check_instances(original: Node3D, revised: Node3D, pattern: String, count: int) -> void:
	const LODs := preload("res://scripts/native_mesh_lods.gd")
	var remaining := original.find_children(pattern, "MeshInstance3D", true, false)
	assert(remaining.size() == count)
	for batch: MultiMeshInstance3D in revised.find_children(pattern, "MultiMeshInstance3D", true, false):
		var marks := batch.multimesh
		for i in marks.instance_count:
			var pose := marks.get_instance_transform(i)
			var matched := false
			for part: MeshInstance3D in remaining:
				if part.transform.is_equal_approx(pose):
					assert(part.get_aabb().is_equal_approx(marks.mesh.get_aabb()))
					assert(part.get_active_material(0) == batch.material_override)
					if pattern == "Bumper intake*":
						var normals: PackedVector3Array = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
						var shared: PackedVector3Array = marks.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
						assert(normals.size() == shared.size() and not normals.is_empty())
						for vertex in normals.size():
							assert(normals[vertex].distance_to(shared[vertex]) < .001)
						assert(part.mesh.get_faces() == marks.mesh.get_faces())
						assert(LODs.decode(part.mesh, 0) == LODs.decode(marks.mesh, 0))
						assert(part.cast_shadow == batch.cast_shadow)
					elif pattern in ["Taxi instrument graduation*", "Turbo dial tick*", "Loading lip fastener*"]:
						assert(part.mesh.surface_get_arrays(0) == marks.mesh.surface_get_arrays(0))
						assert(LODs.decode(part.mesh, 0) == LODs.decode(marks.mesh, 0))
						assert(part.cast_shadow == batch.cast_shadow)
					remaining.erase(part)
					matched = true
					break
			assert(matched)
	assert(remaining.is_empty())
