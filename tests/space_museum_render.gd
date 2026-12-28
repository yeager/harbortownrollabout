extends SceneTree
## Compare the original plate nodes with the live exhibit in one paused city.
## Run with a graphical renderer and a fresh XDG_DATA_HOME.

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button) or not game.start_button.is_inside_tree():
		await process_frame
	game._on_vehicle_selected(2)
	game._start_game()
	game.set_process(false)
	game.paused = true
	game.ui.hide()
	var camera := Camera3D.new()
	game.add_child(camera)
	camera.make_current()
	camera.fov = 65
	camera.far = 108
	var site := game.get_node("Rymdhamnen") as Node3D
	if "--check-hangar-walls" in OS.get_cmdline_user_args():
		await compare_walls(game, site, camera)
		return
	var groups := site.find_children("Truss plates *", "MultiMeshInstance3D", true, false)
	var original := preload("res://environment/rymdhamnen.glb").instantiate()
	var plates := original.find_children("Roof truss gusset plate*", "MeshInstance3D", true, false)
	assert(groups.size() == 9 and plates.size() == 252)
	for plate in plates:
		plate.owner = null
		plate.reparent(groups[0].get_parent(), false)
	original.free()
	var center := site.global_position
	for i in 5:
		game.time_mode = 0 if i < 2 else 2
		game._update_daylight(0)
		var front := i % 2 == 0
		camera.position = center + (Vector3(0,5,50) if front else Vector3(12,2,17))
		camera.look_at(center + (Vector3(0,7,18) if front else Vector3(-3,9,-3)))
		if i == 4:
			camera.position = center + Vector3(1,13,2.2)
			camera.look_at(center + Vector3(0,14.64,0))
		for j in 6:
			await RenderingServer.frame_post_draw
		var reference := PackedByteArray()
		var slot := 0
		for grouped in [true, false, false, true, false, true, true, false]:
			for plate in plates:
				plate.visible = not grouped
			for batch in groups:
				batch.visible = grouped
			for j in 4:
				await RenderingServer.frame_post_draw
			var start := Time.get_ticks_usec()
			for j in 20:
				await RenderingServer.frame_post_draw
			var ms := (Time.get_ticks_usec() - start) / 20000.0
			print("SITE ", i, " ", int(grouped), " ",
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " ",
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " ", ms)
			var frame := root.get_texture().get_image()
			if slot == 0:
				reference = frame.get_data()
			var path := OS.get_environment("XDG_DATA_HOME").path_join("%s-%s.png" % [i, slot])
			if frame.save_png(path) != OK or frame.get_data() != reference:
				printerr("Capture failed or plate image changed at ", path)
				quit(1)
				return
			slot += 1
	game.queue_free()
	await process_frame
	await process_frame
	quit()

# Run with -- --check-hangar-walls on desktop Compatibility with occlusion enabled.
func compare_walls(game: Node3D, site: Node3D, camera: Camera3D) -> void:
	var walls := site.find_children("Building occluder*", "OccluderInstance3D", true, false)
	if walls.size() != 5 or not root.use_occlusion_culling:
		printerr("Expected five active hangar occluders")
		quit(1)
		return
	game.process_mode = Node.PROCESS_MODE_DISABLED
	camera.far = 95
	camera.fov = 55
	var views := [
		[Vector3(40,12,16), Vector3(21,13,0), 0],
		[Vector3(25,15.8,4), Vector3(21.3,15.8,3.5), 0],
		[Vector3(-12,10,-10), Vector3(-21,15.8,-7), 0],
		[Vector3(-38,9,-30), Vector3(-21,14,-10), 1],
		[Vector3(0,3,44), Vector3(0,6,26), 0],
		[Vector3(0,3,-48), Vector3(0,7,-24), 0],
		[Vector3(34,2,6), Vector3(21,5,0), 1],
	]
	for view in views:
		game.time_mode = view[2]
		game._update_daylight(0)
		camera.look_at_from_position(site.to_global(view[0]), site.to_global(view[1]))
		var reference := PackedByteArray()
		for enabled in [false, true, false]:
			for wall in walls:
				wall.visible = enabled
			for i in 6:
				await RenderingServer.frame_post_draw
			var pixels := root.get_texture().get_image().get_data()
			if reference.is_empty():
				reference = pixels
			if pixels != reference:
				printerr("Hangar image changed at ", view[0], " with coverage ", enabled)
				quit(1)
				return
	print("Seven hangar views matched with wall coverage off, on and restored.")
	game._finish_quit(false)
