extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	for frame in 5:
		await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	var roof := game.get_node("station_canopy/StationCanopy/Soffit") as MeshInstance3D
	var bounds := roof.global_transform * roof.get_aabb()
	print("Canopy bounds ", bounds)
	assert(bounds.position.distance_to(Vector3(-140.12,4.34,10.23)) < .003)
	assert(bounds.size.distance_to(Vector3(16.24,.705,9.24)) < .003)
	var ribbons := 0
	for surface in roof.mesh.get_surface_count():
		print(roof.mesh.surface_get_material(surface).resource_name)
		if roof.get_active_material(surface) == game.entrance_diffuser:
			ribbons += 1
	assert(ribbons == 1)
	for side in [-5,5]:
		var column := AABB(Vector3(-132+side-.24,-1.83,13.73),Vector3(.48,6.23,.54))
		assert(column.intersects(bounds))
		var matched := false
		for box: AABB in game.roadside_solids:
			if box.position.distance_to(column.position) < .001 and box.size.distance_to(column.size) < .001:
				assert(box.intersects(bounds))
				matched = true
		assert(matched)
	for label in ["day", "night", "corner"]:
		game.time_mode = 1 if label == "night" else 0
		game._update_daylight(0)
		assert(is_equal_approx(game.entrance_diffuser.emission_energy_multiplier, 2.0 if label == "night" else 0.0))
		print(label, " energy ", game.entrance_diffuser.emission_energy_multiplier)
		game.camera.global_position = Vector3(-121,3.2,6) if label == "corner" else Vector3(-117,2,-1)
		game.camera.look_at(Vector3(-125,4.8,11) if label == "corner" else Vector3(-132,3,14))
		for frame in 10:
			await RenderingServer.frame_post_draw
		var path := OS.get_environment("LIGHT_OUT").path_join(label + ".png")
		var result := root.get_texture().get_image().save_png(path)
		assert(result == OK)
		print("Captured ", label)
	quit()
