extends SceneTree
## Graphical check of fixed shutter seams. Run with -- --output-dir=/absolute/path.
## For motion timing run --headless --disable-vsync --fixed-fps 60 with -- --motion [--flip] [--reflectors].
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var motion := "--motion" in OS.get_cmdline_user_args()
	if not motion and DisplayServer.get_name() == "headless":
		quit(2)
		return
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output-dir="):
			output = argument.trim_prefix("--output-dir=")
	if not motion and (not output.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output) != OK):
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
	if motion:
		if "--reflectors" in OS.get_cmdline_user_args():
			var checks := model.find_children("Locker reflective*", "MeshInstance3D", true, false).filter(func(part): return not part.visible)
			await measure_motion(model, checks, 48)
		else:
			await measure_motion(model, originals, 69)
		return
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 52
	stage.add_child(camera)
	camera.position = Vector3(-7.3, 4.2, 4.1)
	camera.look_at(Vector3(0, 1.65, 0))
	for state in ["separate", "batched"]:
		batch.layers = 0 if state == "separate" else 1
		for part in originals:
			part.set_notify_transform(state == "separate")
			if state == "separate":
				part.notification(Node3D.NOTIFICATION_TRANSFORM_CHANGED)
			part.layers = 1 if state == "separate" else 0
		for frame in 20:
			await process_frame
			await RenderingServer.frame_post_draw
		print(state, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if root.get_texture().get_image().save_png(output.path_join(state + ".png")) != OK:
			quit(1)
			return
	quit()

func measure_motion(model: Node3D, originals: Array, expected: int) -> void:
	if originals.size() != expected or originals.any(func(part): return part.is_transform_notification_enabled()):
		printerr("Expected ", expected, " retired meshes")
		quit(1)
		return
	var flip := int("--flip" in OS.get_cmdline_user_args())
	var timings := [[], []]
	for block in 40:
		var variant := int(block % 4 in [1, 2]) ^ flip
		for part in originals:
			part.set_notify_transform(variant == 0)
		var start := 0
		for frame in range(-20, 300):
			if frame == 0:
				start = Time.get_ticks_usec()
			model.transform = Transform3D(Basis(Vector3.UP, frame * .003), Vector3(0, 0, frame * .10))
			await process_frame
		timings[variant].append((Time.get_ticks_usec() - start) / 300.0)
	for variant in 2:
		var samples: Array = timings[variant]
		print("notify=", variant == 0, " blocks_us=", samples)
		samples.sort()
		print("median_us=", (samples[9] + samples[10]) / 2.0,
			" mean_us=", samples.reduce(func(a, b): return a + b) / samples.size())
	quit()
