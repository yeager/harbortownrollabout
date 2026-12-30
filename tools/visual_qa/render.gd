extends SceneTree

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	var args := OS.get_cmdline_user_args()
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var lock := FileAccess.open(args[2].path_join("camera.json"), FileAccess.WRITE)
	lock.store_buffer(FileAccess.get_file_as_bytes(args[0]))
	lock.close()
	var model: Node3D = load(args[1]).instantiate()
	var viewport := SubViewport.new()
	viewport.size = Vector2i(spec.resolution[0] + 2 * spec.padding, spec.resolution[1])
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(model)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = spec.height
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = spec.ambient
	camera.environment = env
	viewport.add_child(camera)
	var sun := DirectionalLight3D.new()
	viewport.add_child(sun)
	var target := vector(spec.target)
	for final_view in [false, true]:
		sun.rotation_degrees = vector(spec.holdout_light if final_view else spec.light)
		var views: Dictionary = spec.holdouts if final_view else spec.views
		for label in views:
			var angles: Array = views[label]
			var offset := Vector3.BACK.rotated(Vector3.RIGHT, -deg_to_rad(angles[1]))
			offset = offset.rotated(Vector3.UP, deg_to_rad(angles[0]))
			camera.look_at_from_position(target + offset * float(spec.distance), target)
			for frame in 4:
				await RenderingServer.frame_post_draw
			var path := args[2].path_join(label + ".png")
			if viewport.get_texture().get_image().save_png(path) != OK:
				quit(1)
				return
	quit()

func vector(values: Array) -> Vector3:
	return Vector3(values[0], values[1], values[2])
