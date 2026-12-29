extends SceneTree
## Measure a fixed set of distant parked casters in four full-city views.
## Keep this diagnostic separate from gameplay and the Performance preset.

const AIM := Vector3(-31.2, 1.3, -41.6)
const OFFSETS := [
	Vector3(1.35, .55, -3.3), Vector3(.8, .3, -2.25),
	Vector3(0, .3, -5), Vector3(0, .3, -11),
]
const ON := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
const OFF := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _initialize() -> void:
	_measure.call_deferred()

func _measure() -> void:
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
	camera.far = 56
	Engine.max_fps = 0
	game.time_mode = 0
	game._update_daylight(0)
	game.process_mode = Node.PROCESS_MODE_DISABLED
	camera.look_at_from_position(AIM + OFFSETS[0], AIM)
	game.solid_core_camera_guard.refresh()
	for frame in 20:
		await RenderingServer.frame_post_draw

	var parts: Array[GeometryInstance3D] = []
	for parked: Node3D in game.parked_cars + game.parked_displays:
		if parked.global_position.distance_to(camera.global_position) < 56:
			continue
		for part: GeometryInstance3D in parked.find_children("*", "GeometryInstance3D", true, false):
			if part.layers and part.cast_shadow == ON:
				parts.append(part)
	print("Casters ", parts.size(), " sun range ", game.city_sun.directional_shadow_max_distance)
	var failed: bool = parts.is_empty() or not game.city_sun.shadow_enabled
	for i in OFFSETS.size():
		camera.look_at_from_position(AIM + OFFSETS[i], AIM)
		game.solid_core_camera_guard.refresh()
		var reference := PackedByteArray()
		var draws := {}
		for mode in [ON, OFF, OFF, ON, OFF, ON, ON, OFF, ON]:
			for part in parts:
				part.cast_shadow = mode
			for frame in 3:
				await RenderingServer.frame_post_draw
			var start := Time.get_ticks_usec()
			for frame in 8:
				await RenderingServer.frame_post_draw
			var elapsed := (Time.get_ticks_usec() - start) / 8000.0
			var count := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var capture := root.get_texture().get_image()
			capture.convert(Image.FORMAT_RGB8)
			if reference.is_empty():
				reference = capture.get_data()
			if not draws.has(mode):
				draws[mode] = count
				if capture.save_png("user://townhouse-%d-%d.png" % [i, mode]) != OK:
					failed = true
			if reference != capture.get_data() or draws[mode] != count:
				push_error("Image or draw drift at view %d, mode %d" % [i, mode])
				failed = true
			print("TIME ", i, " ", mode, " ", elapsed, " ", count)
		if draws[OFF] >= draws[ON]:
			failed = true
	print("Townhouse shadows ", "FAIL" if failed else "PASS")
	game._finish_quit(false, 1 if failed else 0)
