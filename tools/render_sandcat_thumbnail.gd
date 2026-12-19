extends SceneTree
## Render the actual game asset for its menu tile; no model export or image synthesis.
func _initialize() -> void: render.call_deferred()
func render() -> void:
	assert(DisplayServer.get_name()!="headless","Use a graphical renderer for menu artwork")
	TranslationServer.set_locale("en")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(480,300)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var model = preload("res://vehicles/sandcat.tscn").instantiate()
	viewport.add_child(model)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = .8
	viewport.add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45,-35,0)
	sun.light_energy = 1.4
	viewport.add_child(sun)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 7.1
	viewport.add_child(camera)
	camera.position = Vector3(7,4.2,8)
	camera.look_at(Vector3(0,1.30,0))
	camera.current = true
	for frame in 8: await process_frame
	# Keep the vehicle unchanged while removing language-specific police text
	# from the fixed gallery image. Hiding the Label3D nodes breaks GLES3
	# capture of the body, while transparent modulation preserves its pixels.
	for marking: Label3D in model.markings:
		marking.modulate.a = 0.0
	for frame in 32: await process_frame
	await RenderingServer.frame_post_draw
	var picture := viewport.get_texture().get_image()
	assert(picture.get_used_rect().has_area())
	assert(picture.save_png("res://vehicles/sandcat_thumbnail.png")==OK)
	print("Rendered SandCat gallery thumbnail from the current game model.")
	quit()
