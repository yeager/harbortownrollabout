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
	var lights := game.find_child("Helipad perimeter lights", true, false) as MultiMeshInstance3D
	var batch := lights.multimesh
	assert(batch.instance_count == 12)
	var glow := 0
	for surface in batch.mesh.get_surface_count():
		var material := batch.mesh.surface_get_material(surface) as StandardMaterial3D
		if material.emission_enabled:
			glow += 1
	assert(glow == 1)
	var pad: Vector3 = game.HOSPITAL_HELIPAD
	for index in 12:
		var point := lights.to_global(batch.get_instance_transform(index).origin)
		assert(abs(point.y - pad.y) < .001 and abs(point.distance_to(pad) - 8.11) < .001)
	var near := lights.to_global(batch.get_instance_transform(3).origin)
	for label in ["day", "night", "wide-day", "wide-night"]:
		var wide: bool = label.begins_with("wide")
		game.time_mode = 1 if label.ends_with("night") else 0
		game._update_daylight(0)
		game.camera.global_position = pad + Vector3(8, 12, 12) if wide else near + Vector3(.135,.19,.246)
		game.camera.look_at(pad if wide else near + Vector3.UP * .037)
		for frame in 12:
			await RenderingServer.frame_post_draw
		var path := OS.get_environment("LIGHT_OUT").path_join(label + ".png")
		var result := root.get_texture().get_image().save_png(path)
		assert(result == OK)
		print("Captured ", label)
	quit()
