extends SceneTree

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	assert(DisplayServer.get_name() != "headless")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(256, 128)
	viewport.transparent_bg = false
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var model := preload("res://vehicles/police_motorcycle.glb").instantiate()
	viewport.add_child(model)
	for marking in model.find_children("Windscreen POLIS marking", "MeshInstance3D", true, false):
		marking.visible = false
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color8(24, 48, 68)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = .8
	viewport.add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -35, 0)
	sun.light_energy = 1.4
	viewport.add_child(sun)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.8
	viewport.add_child(camera)
	camera.position = Vector3(-5, 2, 3)
	camera.look_at(Vector3(0, .7, 0))
	camera.current = true
	for frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture := viewport.get_texture().get_image()
	assert(picture.get_used_rect().has_area())
	assert(picture.save_png("res://vehicles/police_motorcycle_thumbnail.png") == OK)
	print("Rendered neutral police motorcycle gallery thumbnail")
	quit()
