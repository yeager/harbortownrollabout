extends SceneTree
## Compare the original shared fittings material with the imported wheel finish.
## Run in a graphical session with a fresh XDG_DATA_HOME.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var camera := Camera3D.new()
	root.add_child(camera)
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
	const Game = preload("res://scripts/main.gd")
	for i in Game.EVERYDAY.size():
		var model: Node3D = load(Game.VEHICLE_SCENES_ALL[Game.EVERYDAY[i]]).instantiate()
		root.add_child(model)
		model.position.z = (i - 5) * 5.5
		var fittings := model.find_child("Fittings", true, false) as MeshInstance3D
		for part: MeshInstance3D in model.find_children("Tire and alloy*", "MeshInstance3D", true, false):
			assert(part.get_active_material(0) is ShaderMaterial)
			controls[part] = fittings.get_active_material(0)
		wheels.append_array(model.find_children("Rolling wheel*", "Node3D", true, false))
	assert(controls.size() == 40 and wheels.size() == 40)
	Engine.max_fps = 0
	for view in 4:
		var distance: float = [2.5, 11, 27, 6][view]
		sun.light_energy = .14 if view == 3 else 1.0
		env.ambient_light_energy = .18 if view == 3 else .42
		for state in [0, 1, 1, 0, 1, 0, 0, 1]:
			for part: MeshInstance3D in controls:
				part.material_override = null if state else controls[part]
			var times := []
			for i in range(-6, 36):
				var z := i * .11 - 1.6
				camera.look_at_from_position(Vector3(distance, .6 + distance * .21, z + distance * .24),
						Vector3(0, .52, z))
				for wheel: Node3D in wheels:
					wheel.rotation.x = -z / wheel.position.y
				var started := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				if i >= 0:
					times.append((Time.get_ticks_usec() - started) / 1000.0)
			var draws := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			print("SITE ", view, " ", state, " ", draws, " ", times)
			var path := "user://wheel-%s-%s.png" % [view, state]
			var result := root.get_texture().get_image().save_png(path)
			assert(result == OK)
	quit()
