extends SceneTree
## Graphical check of fixed shutter seams. Run with -- --output-dir=/absolute/path.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output-dir="):
			output = argument.trim_prefix("--output-dir=")
	if not output.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 800)
	var stage := Node3D.new()
	root.add_child(stage)
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#aebfce")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.WHITE
	environment.ambient_light_energy = .8
	world.environment = environment
	stage.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -40, 0)
	stage.add_child(sun)
	var model := preload("res://vehicles/brandbil.glb").instantiate()
	stage.add_child(model)
	var locker := preload("res://scripts/fire_locker.gd").new()
	locker.fit(model)
	var batch := model.find_child("Fixed shutter seams", true, false) as MeshInstance3D
	if batch == null:
		quit(1)
		return
	var originals := model.find_children("Shutter seam*", "MeshInstance3D", true, false).filter(func(part): return part.layers == 0)
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 52
	stage.add_child(camera)
	camera.position = Vector3(-7.3, 4.2, 4.1)
	camera.look_at(Vector3(0, 1.65, 0))
	for state in ["separate", "batched"]:
		batch.layers = 0 if state == "separate" else 1
		for part in originals:
			part.layers = 1 if state == "separate" else 0
		for frame in 20:
			await process_frame
			await RenderingServer.frame_post_draw
		print(state, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if root.get_texture().get_image().save_png(output.path_join(state + ".png")) != OK:
			quit(1)
			return
	quit()
