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
	var hospital := game.find_child("Harbor Town hospital", true, false) as Node3D
	var lights := hospital.find_children("Intake luminaire housing*", "MeshInstance3D", false, false)
	assert(lights.size() == 4)
	var roof := hospital.find_child("Ambulance intake roof", true, false) as MeshInstance3D
	var ceiling := (roof.global_transform * roof.get_aabb()).position.y
	for light: MeshInstance3D in lights:
		assert(light.mesh == lights[0].mesh)
		assert(absf((light.global_transform * light.get_aabb()).end.y - ceiling) < .001)
		var glow := 0
		for surface in light.mesh.get_surface_count():
			if light.get_active_material(surface).emission_enabled:
				glow += 1
		assert(glow == 1)
	var near: Vector3 = lights[1].global_position
	var center := hospital.global_position + Vector3(0, 3.75, 1.30)
	for label in ["day", "night", "wide-day", "wide-night"]:
		var wide: bool = label.begins_with("wide")
		game.time_mode = 1 if label.ends_with("night") else 0
		game._update_daylight(0)
		game.camera.global_position = center + Vector3(0, -2.1, 3.8) if wide else near + Vector3(.31,-.53,.61)
		game.camera.look_at(center if wide else near + Vector3.UP * .037)
		for frame in 12:
			await RenderingServer.frame_post_draw
		var path := OS.get_environment("LIGHT_OUT").path_join(label + ".png")
		var result := root.get_texture().get_image().save_png(path)
		assert(result == OK)
		print("Captured ", label)
	quit()
