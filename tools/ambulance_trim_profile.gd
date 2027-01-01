extends SceneTree
## Run graphically with a fresh XDG_DATA_HOME and -- --output-dir=/absolute/path.
## Compares fixed day/night views and checks the moving assemblies remain independent.
## Add --interior to isolate the patient fittings instead of the exterior.
## Add --paired-drive to alternate trim states at the same simulated driving snapshots.
## Paired samples measure rendering while gameplay is held at each snapshot, not total game FPS.
const Trim = preload("res://scripts/ambulance_trim_batch.gd")
var output := ""
var interval_focus_lost := false
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("The trim profile needs a graphical rendering device.")
		quit(2)
		return
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output-dir="):
			output = argument.trim_prefix("--output-dir=")
	if not output.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output) != OK:
		printerr("Pass --output-dir=/absolute/writable/path")
		quit(2)
		return
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,800)
	var paired_drive := "--paired-drive" in OS.get_cmdline_user_args()
	seed(74)
	if not paired_drive:
		Engine.time_scale = 0
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.retain_ambulance_trim_sources = true
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,800)
	game.ui.hide()
	game.time_mode = 2
	game.day_phase = .18
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game._process(0)
	await process_frame
	var interior := "--interior" in OS.get_cmdline_user_args()
	var batch_name := Trim.INTERIOR_NAME if interior else Trim.BATCH_NAME
	var batch := game.vehicle_model.find_child(batch_name, true, false) as MeshInstance3D
	if not batch:
		printerr("Normal ambulance setup did not build the fixed trim batch")
		quit(1)
		return
	var traffic_model: Node3D = null
	for item: Dictionary in game.traffic_data:
		if String(item.model.scene_file_path).ends_with("/ambulance.glb"):
			traffic_model = item.model
			break
	assert(traffic_model != null, "The normal route must include a traffic ambulance")
	var traffic_batch := traffic_model.find_child(batch_name, true, false) as MeshInstance3D
	assert(traffic_batch != null and traffic_batch.mesh.get_surface_count() == batch.mesh.get_surface_count(),
		"Normal traffic ambulance must use the same fixed trim grouping")
	assert(preload("res://scripts/ambulance_trim_batch.gd").build(traffic_model) == 0)
	var originals: Array[MeshInstance3D] = []
	for child in game.vehicle_model.find_children("*", "MeshInstance3D", true, false):
		if child is MeshInstance3D and child.layers == 0 and child.get_parent().name == "Ambulans | Pickup 9310" and \
				Trim.is_patient_fitting(child) == interior:
			originals.append(child)
	print("TRIM original nodes ",originals.size()," replacement surfaces ",batch.mesh.get_surface_count())
	var traffic_originals: Array[MeshInstance3D] = []
	for child in traffic_model.find_children("*", "MeshInstance3D", true, false):
		if child is MeshInstance3D and child.layers == 0 and child.get_parent().name == "Ambulans | Pickup 9310" and \
				Trim.is_patient_fitting(child) == interior:
			traffic_originals.append(child)
	assert(traffic_originals.size() == originals.size())
	if interior:
		assert(originals.size() == 16 and batch.mesh.get_surface_count() == 1)
		assert(batch.cast_shadow == 0 and traffic_batch.cast_shadow == 0)
	if paired_drive:
		if not await profile_drive(game, batch, originals):
			quit(1)
			return
	else:
		for view in ["front","side","rear","night-front"]:
			game.day_phase = .65 if view == "night-front" else .18
			game._update_daylight(0)
			var offset := Vector3(4.5, 2.6, -6.5)
			if view == "side":
				offset = Vector3(4.8, 2.4, 1)
			elif view == "rear":
				offset = Vector3(-3.2, 2.2, 7)
			game.camera.global_position = game.ambulance.to_global(offset)
			game.camera.look_at(game.ambulance.to_global(Vector3(0,1.3,0)))
			for state in ["separate","batched"]:
				batch.layers = 1 if state == "batched" else 0
				for part in originals:
					part.layers = 0 if state == "batched" else 1
				for frame in 20:
					if game.paused: game._toggle_pause()
					await process_frame
					await RenderingServer.frame_post_draw
				print(view," ",state," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
				assert(root.get_texture().get_image().save_png(output.path_join(view+"-"+state+".png")) == OK)
		game.day_phase = .18
		game._update_daylight(0)
		var traffic_actor: Node3D = traffic_model.get_parent()
		game.camera.global_position = traffic_actor.to_global(Vector3(4.5, 2.6, -6.5))
		game.camera.look_at(traffic_actor.to_global(Vector3(0, 1.3, 0)))
		for state in ["separate", "batched"]:
			traffic_batch.layers = 1 if state == "batched" else 0
			for part in traffic_originals:
				part.layers = 0 if state == "batched" else 1
			for frame in 20:
				await process_frame
				await RenderingServer.frame_post_draw
			print("traffic-front ",state," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			assert(root.get_texture().get_image().save_png(output.path_join("traffic-front-"+state+".png")) == OK)
		traffic_batch.layers = 1
		for part in traffic_originals:
			part.layers = 0
	for muddy in game.muddy_parts:
		assert(not originals.has(muddy.part))
	game.calm_mode = false
	game.steady_player_lights = false
	game.lights_on = true
	game.light_phase = 0.0
	game._update_emergency_lights()
	assert(game.blue_light_meshes.any(func(lamp): return lamp.visible))
	assert(not game.red_light_meshes.any(func(lamp): return lamp.visible))
	game.light_phase = .5
	game._update_emergency_lights()
	assert(game.red_light_meshes.any(func(lamp): return lamp.visible))
	assert(not game.blue_light_meshes.any(func(lamp): return lamp.visible))
	for lamp in game.blue_light_meshes + game.red_light_meshes:
		assert(not originals.has(lamp))
	var wiper_before: Basis = game.wiper_pivots[0].basis
	game.weather.intensity.x = 1.0
	game._advance_wipers(.3)
	assert(not wiper_before.is_equal_approx(game.wiper_pivots[0].basis))
	var before: Transform3D = game.player_wheels[0].transform
	game._roll_wheels(game.player_wheels, 2.0, game.ambulance.global_basis.z)
	assert(not before.is_equal_approx(game.player_wheels[0].transform))
	for wheel in game.player_wheels:
		assert(not wheel.is_ancestor_of(batch))
	assert(preload("res://scripts/ambulance_trim_batch.gd").build(game.vehicle_model) == 0)
	print("PASS wheel rotation, wiper movement, alternating warning lights, independent mud and idempotent installation")
	game.queue_free()
	for frame in 10: await process_frame
	quit()


func profile_drive(game, batch: MeshInstance3D, originals: Array[MeshInstance3D]) -> bool:
	root.size = Vector2i(960, 600)
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	root.focus_exited.connect(func(): interval_focus_lost = true)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var samples := FileAccess.open(output.path_join("paired-drive.csv"), FileAccess.WRITE)
	if samples == null:
		printerr("Cannot write paired-drive.csv")
		return false
	samples.store_csv_line(PackedStringArray([
		"pose", "block", "state", "sample", "world_x", "world_z", "frame_ms", "render_cpu_ms",
		"render_gpu_ms", "draw_calls", "primitives", "focused",
	]))
	game.ambulance.position = Vector3(-449.5, game._surface_height(-449.5, 37.35), 37.35)
	game.ambulance.rotation.y = -PI / 2.0
	game.speed = 7.0
	var unfocused := 0
	# Prime both states at every snapshot. ABBA/BAAB order balances short-term drift.
	for pose in 12:
		for step in 20:
			if game.paused:
				game._toggle_pause()
			var frame := pose * 20 + step + 1
			game.mouse_gas = true
			game.mouse_steering = .12 if frame < 30 else (-.12 if frame < 59 else 0.0)
			game._process(1.0 / 60.0)
		game._update_camera(0, true)
		var position: Vector3 = game.ambulance.position
		var states := [false, true, true, false] if pose % 2 == 0 else [true, false, false, true]
		for block in states.size():
			var batched: bool = states[block]
			batch.layers = 1 if batched else 0
			for part in originals:
				part.layers = 0 if batched else 1
			for warmup in 5:
				if game.paused:
					game._toggle_pause()
				await process_frame
				await RenderingServer.frame_post_draw
			for sample in 7:
				interval_focus_lost = false
				var focused_before := root.has_focus()
				var started := Time.get_ticks_usec()
				await process_frame
				await RenderingServer.frame_post_draw
				var frame_ms := (Time.get_ticks_usec() - started) / 1000.0
				var focused := focused_before and root.has_focus() and not interval_focus_lost
				if not focused:
					unfocused += 1
				if not game.ambulance.position.is_equal_approx(position):
					printerr("Player moved during a held rendering snapshot")
					return false
				samples.store_csv_line(PackedStringArray([
					str(pose), str(block), "batched" if batched else "separate", str(sample),
					str(position.x), str(position.z), str(frame_ms),
					str(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())),
					str(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())),
					str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)),
					str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)),
					str(int(focused)),
				]))
		print("Paired trim snapshot ", pose + 1, "/12 | position ", position)
	game.mouse_gas = false
	game.mouse_steering = 0.0
	batch.layers = 1
	for part in originals:
		part.layers = 0
	samples.close()
	print("Paired trim samples: 336 | unfocused: ", unfocused, " | CSV: ", output.path_join("paired-drive.csv"))
	return unfocused == 0
