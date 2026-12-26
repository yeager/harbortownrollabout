extends SceneTree
const Windrows := preload("res://environment/hay_windrows.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#a3c4db")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = .65
	env.environment = e
	scene.add_child(env)
	var light := DirectionalLight3D.new()
	light.rotation = Vector3(-.9,-.6,0)
	scene.add_child(light)
	var camera := Camera3D.new()
	scene.add_child(camera)
	camera.position = Vector3(15,17,21)
	camera.look_at(Vector3(0,0,-1))
	camera.current = true
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color("#b39a51")
	finish.roughness = .96
	var batch := Windrows.new()
	batch.build([-7.0,0.0,7.0],16,finish)
	scene.add_child(batch)
	var original := Node3D.new()
	scene.add_child(original)
	var original_shape := SphereMesh.new()
	original_shape.radius = .5
	original_shape.height = 1.0
	original_shape.radial_segments = 8
	original_shape.rings = 4
	for pose in batch.poses:
		var patch := MeshInstance3D.new()
		patch.mesh = original_shape
		patch.material_override = finish
		patch.transform = Transform3D(Basis.from_scale(Vector3(.72,.29,1.08)), pose.origin)
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		original.add_child(patch)
	batch.hide()
	for i in 12: await RenderingServer.frame_post_draw
	var reference_calls := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	assert(reference_calls == 48)
	root.get_texture().get_image().save_png("user://hay-reference.png")
	original.hide()
	batch.show()
	for i in 12: await RenderingServer.frame_post_draw
	var batch_calls := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
	assert(batch_calls == 1)
	print("HAY_WINDROW_RENDER_PASS reference=", reference_calls, " batch=", batch_calls)
	root.get_texture().get_image().save_png("user://hay-batch.png")
	batch.set_collected(0,true)
	for i in 5: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://hay-collected.png")
	scene.queue_free()
	await process_frame
	await process_frame
	quit()
