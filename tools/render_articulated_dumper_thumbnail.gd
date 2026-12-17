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
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	assert(document.append_from_file("res://vehicles/articulated_dumper.glb",state)==OK)
	var model := document.generate_scene(state)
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
	camera.size = 9.0
	viewport.add_child(camera)
	camera.position = Vector3(10,6,12)
	camera.look_at(Vector3(0,1.8,-1))
	camera.current = true
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	var picture := viewport.get_texture().get_image()
	assert(picture.get_used_rect().has_area())
	assert(picture.save_png("res://vehicles/articulated_dumper_thumbnail.png")==OK)
	print("Rendered AX40 gallery thumbnail from the current game model.")
	quit()
