extends SceneTree
const Geometry = preload("res://tests/support/render_geometry.gd")
const Trim = preload("res://scripts/ambulance_trim_batch.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
	_check_body(game.vehicle_model)
	var sets := [game.player_wheels]
	for item in game.traffic_data:
		if item.model.scene_file_path == game.VEHICLE_SCENES_ALL[0]:
			_check_body(item.model)
			sets.append(item.wheels)
	assert(sets.size() >= 2)
	var max_error := 0.0
	for wheels in sets:
		assert(wheels.size() == 4)
		for wheel in wheels:
			var group = wheel.get_node_or_null(Trim.BOLT_NAME)
			if not group:
				printerr("No grouped bolts on ", wheel.get_path())
				game._finish_quit(false, 1)
				return
			assert(Trim.group_bolts(wheel) == 0)
			var bolts = wheel.find_children("Wheel bolt*", "MeshInstance3D", false, false)
			assert(bolts.size() == 8)
			var points := PackedVector3Array()
			for bolt in bolts:
				assert(bolt.layers == 0 and bolt.get_active_material(0) == group.get_active_material(0))
				points.append_array(bolt.transform * Geometry.triangles(bolt.mesh))
			assert(Geometry.preserves_levels(group.mesh, 0, bolts))
			var merged: PackedVector3Array = Geometry.triangles(group.mesh)
			assert(merged.size() == points.size())
			for i in points.size():
				max_error = maxf(max_error, points[i].distance_to(merged[i]))
			var caliper = wheel.get_parent().find_child("Ambulance brake caliper*", false, false)
			var fixed: Transform3D = caliper.global_transform
			var before: Transform3D = group.global_transform
			game._roll_wheels(wheels, .25)
			assert(fixed.is_equal_approx(caliper.global_transform))
			assert(not before.is_equal_approx(group.global_transform))
	print("Maximum bolt deviation in mm ", max_error * 1000)
	if max_error > .00001:
		game._finish_quit(false, 1)
		return
	print("Verified rolling bolts and fixed calipers on ", sets.size(), " ambulances")
	game._finish_quit(false, 0)

func _check_body(model: Node3D) -> void:
	var body := model.get_node("Ambulans | Pickup 9310")
	assert(body.has_node(Trim.BATCH_NAME) and body.has_node(Trim.INTERIOR_NAME))
	for part in body.get_children():
		if part is MeshInstance3D:
			assert(part.layers != 0, "Hidden fixed source still moving with the ambulance: " + str(part.name))
