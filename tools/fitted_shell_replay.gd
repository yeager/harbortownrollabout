extends SceneTree
## Time a fresh parking decode followed by a driving import. See fitted-body-detail.md.
## Measures just the shells, before the game attaches wheels and driver equipment.

const OFFSETS := [Vector3(.68, .35, 1.08), Vector3(-1.1, .24, -.8), Vector3(-2, 1, 3.8)]


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var loader = load("res://scripts/local_vehicle_bodies.gd").new()
	assert(DisplayServer.get_name() != "headless" and not loader.folder.is_empty())
	loader.parking_images = loader.ParkingImages.new()
	GLTFDocument.register_gltf_document_extension(loader.parking_images)
	var camera := Camera3D.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(.44, .49, .56)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = .66
	camera.environment = env
	root.add_child(camera)
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-42, 30, 0)
	for key in ["tridem", "red", "steel", "trail", "sleeper", "orange"]:
		var begin := Time.get_ticks_usec()
		var packed: PackedScene = loader._decode(loader.folder.path_join(key + ".glb"))
		var parking := Time.get_ticks_usec() - begin
		assert(packed)
		await process_frame
		begin = Time.get_ticks_usec()
		var model: Node3D = loader._load_shell(key)
		var driving := Time.get_ticks_usec() - begin
		assert(model)
		print("LOAD ", key, " ", parking, " ", driving)
		root.add_child(model)
		var first: MeshInstance3D = model.find_children("*", "MeshInstance3D", true, false)[0]
		var bounds := first.global_transform * first.get_aabb()
		var center := bounds.get_center()
		for i in OFFSETS.size():
			camera.look_at_from_position(center + OFFSETS[i] * bounds.size.z, center)
			for frame in 5:
				await RenderingServer.frame_post_draw
			var result := root.get_texture().get_image().save_png("user://%s%d.png" % [key, i])
			assert(result == OK)
		model.free()
	loader.stop_loading()
	print("CAPTURES ", OS.get_user_data_dir())
	quit()
