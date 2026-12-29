extends SceneTree
## Compare the original shared fittings material with the imported wheel finish.
## Run in a graphical session with a fresh XDG_DATA_HOME.
## Pass -- --trim to compare fittings on occupied cars, optionally with --reverse.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	const Game = preload("res://scripts/main.gd")
	var trim := OS.get_cmdline_user_args().has("--trim")
	var order := [0, 1, 1, 0, 1, 0, 0, 1]
	if OS.get_cmdline_user_args().has("--reverse"):
		for i in order.size():
			order[i] = 1 - order[i]
	var game
	if trim:
		seed(634)
		game = load("res://main.tscn").instantiate()
		game.process_mode = Node.PROCESS_MODE_DISABLED
		game.traffic_occupant_random.seed = 634
		root.add_child(game)
		game.hide()
		game.ui.hide()
		game.traffic_colour_offset = 0
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	camera.fov = 39
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#455764")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	camera.environment = env
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-42, 65, 0)
	sun.shadow_enabled = true
	var controls := {}
	var wheels: Array[Node] = []
	for i in Game.EVERYDAY.size():
		var model: Node3D = load(Game.VEHICLE_SCENES_ALL[Game.EVERYDAY[i]]).instantiate()
		root.add_child(model)
		model.position.z = (i - 5) * 5.5
		var fittings := model.find_child("Fittings", true, false) as MeshInstance3D
		var baseline := fittings.mesh.surface_get_material(0)
		assert(baseline is StandardMaterial3D)
		if trim:
			game._fit_everyday_traffic(model, Game.EVERYDAY[i])
			assert(fittings.get_active_material(0) is ShaderMaterial)
			controls[fittings] = baseline
		else:
			for part: MeshInstance3D in model.find_children("Tire and alloy*", "MeshInstance3D", true, false):
				assert(part.get_active_material(0) is ShaderMaterial)
				controls[part] = baseline
		wheels.append_array(model.find_children("Rolling wheel*", "Node3D", true, false))
	assert(controls.size() == (10 if trim else 40) and wheels.size() == 40)
	Engine.max_fps = 0
	for view in 4:
		var distance: float = [5, 11, 27, 14][view] if trim else [2.5, 11, 27, 6][view]
		sun.light_energy = .14 if view == 3 else 1.0
		env.ambient_light_energy = .18 if view == 3 else .42
		for state in order:
			for part: MeshInstance3D in controls:
				part.material_override = null if state else controls[part]
			var times := []
			for i in range(-8 if trim else -6, 24 if trim else 36):
				var z := i * .11 - 1.6
				camera.look_at_from_position(Vector3(-distance if trim else distance, .6 + distance * .21, z + distance * .24),
						Vector3(0, .52, z))
				for wheel: Node3D in wheels:
					wheel.rotation.x = -z / wheel.position.y
				var started := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				if i >= 0:
					times.append((Time.get_ticks_usec() - started) / 1000.0)
			var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			print("SITE ", view, " ", state, " ", draws, " ", times)
			var path := "user://%s-%s-%s.png" % ["trim" if trim else "wheel", view, state]
			var result := root.get_texture().get_image().save_png(path)
			assert(result == OK)
	if trim:
		game._finish_quit(false)
	else:
		quit()
