extends SceneTree
## Add --shopping-center --experimental-shopping-materials to compare the mall's candidate finishes.
## Compare private and pooled warehouse finishes in a fixed, rendered game view.
## Use a fresh XDG_DATA_HOME. Optional -- --output-dir=/absolute/cache/path.
## Add --shopping-views with --shopping-center for exterior/interior day/night comparisons.
## Add --uncapped to disable the frame cap and VSync during the comparison.

var output_dir := ""
var samples: FileAccess
var require_focus := false
var interval_focus_lost := false

func _initialize() -> void:
	run.call_deferred()

func median(values: Array) -> float:
	values.sort()
	return (float(values[(values.size()-1)/2]) + float(values[values.size()/2])) * .5

func measure(game: Node3D, stage: String) -> bool:
	var cpu: Array = []
	var gpu: Array = []
	var primitives: Array = []
	var calls: Array = []
	var previous := 0
	for frame in 100:
		if game.paused:
			game._toggle_pause()
		var focused := root.has_focus()
		interval_focus_lost = false
		await process_frame
		await RenderingServer.frame_post_draw
		focused = focused and root.has_focus() and not interval_focus_lost
		var now := Time.get_ticks_usec()
		if frame >= 40:
			if require_focus and not focused:
				printerr("Profile lost focus during measured interval in ", stage)
				return false
			var cpu_ms := RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())
			var gpu_ms := RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
			var primitive_count := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			var draw_calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			cpu.append(cpu_ms)
			primitives.append(primitive_count)
			gpu.append(gpu_ms)
			calls.append(draw_calls)
			if samples != null:
				samples.store_csv_line(PackedStringArray([stage, str(frame - 40), str((now-previous)/1000.0),
					str(gpu_ms), str(draw_calls), str(int(focused)), str(cpu_ms), str(primitive_count), str(Engine.max_fps), str(DisplayServer.window_get_vsync_mode())]))
		previous = now
	print("RESULT %s cpu_ms=%.3f gpu_ms=%.3f draw_calls=%.0f primitives=%.0f" % [stage, median(cpu), median(gpu), median(calls), median(primitives)])
	if not output_dir.is_empty():
		assert(root.get_texture().get_image().save_png(output_dir.path_join(stage+".png")) == OK)
	return true

static func is_factory_finish(material: StandardMaterial3D) -> bool:
	var expected := StandardMaterial3D.new()
	expected.albedo_color = material.albedo_color
	expected.roughness = .82
	for property in material.get_property_list():
		var key: String = property.name
		if not property.usage & PROPERTY_USAGE_STORAGE or key.begins_with("resource_") or key.begins_with("metadata/"):
			continue
		if material.get(key) != expected.get(key):
			return false
	return true

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("This profile needs a graphical rendering device.")
		quit(2)
		return
	if "--shopping-center" in OS.get_cmdline_user_args() and not "--experimental-shopping-materials" in OS.get_cmdline_user_args():
		printerr("The shopping material profile requires --experimental-shopping-materials")
		quit(2)
		return
	if "--shopping-views" in OS.get_cmdline_user_args() and not "--shopping-center" in OS.get_cmdline_user_args():
		printerr("--shopping-views requires --shopping-center")
		quit(2)
		return
	require_focus = "--require-focus" in OS.get_cmdline_user_args()
	root.focus_exited.connect(func(): interval_focus_lost = true)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output-dir="):
			output_dir = argument.trim_prefix("--output-dir=")
	if not output_dir.is_empty():
		if not output_dir.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output_dir) != OK:
			printerr("Use an absolute, writable output directory.")
			quit(2)
			return
		samples = FileAccess.open(output_dir.path_join("samples.csv"), FileAccess.WRITE)
		if samples == null:
			printerr("Could not create the profile CSV.")
			quit(2)
			return
		samples.store_csv_line(PackedStringArray(["stage", "sample", "frame_ms", "gpu_ms", "draw_calls", "focused", "cpu_ms", "primitives", "frame_limit_fps", "vsync_mode"]))
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.ui.hide()
	game.time_mode = 2
	game.day_phase = .18
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game._process(0)
	if "--uncapped" in OS.get_cmdline_user_args():
		Engine.max_fps = 0
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var shopping := "--shopping-center" in OS.get_cmdline_user_args()
	var building: Node3D = game.shopping_center if shopping else game.warehouse
	game.camera.global_position = building.to_global(Vector3(24,12,30) if shopping else Vector3(0,6,-29))
	game.camera.look_at(building.to_global(Vector3(0,2,0) if shopping else Vector3(0,3,-7)))
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var pooled := {}
	var finishes := {}
	for child in building.get_children():
		if not child is MeshInstance3D or not child.mesh is BoxMesh:
			continue
		var material := child.material_override as StandardMaterial3D
		if material == null or not is_factory_finish(material):
			continue
		pooled[child] = material
		finishes[material] = true
	print("Profile: display=", DisplayServer.get_name(), " renderer=", RenderingServer.get_current_rendering_method(),
		" building=", building.name, " max_fps=", Engine.max_fps, " vsync=", DisplayServer.window_get_vsync_mode(), " window=",root.size,
		" viewport=",root.get_visible_rect().size," camera=",game.camera.global_transform,
		" boxes=",pooled.size()," production_materials=",finishes.size())
	var focus_wait_start := Time.get_ticks_msec()
	while require_focus and not root.has_focus():
		if Time.get_ticks_msec() - focus_wait_start > 10000:
			printerr("Profile requires the game window to have focus before measurement.")
			if samples != null:
				samples.close()
			game.free()
			quit(1)
			return
		await process_frame
	var views: Array[Dictionary] = [{"name": "", "phase": .18,
		"position": Vector3(24,12,30) if shopping else Vector3(0,6,-29),
		"target": Vector3(0,2,0) if shopping else Vector3(0,3,-7)}]
	if "--shopping-views" in OS.get_cmdline_user_args():
		views = [
			{"name": "day-exterior", "phase": .18, "position": Vector3(24,12,30), "target": Vector3(0,2,0)},
			{"name": "night-exterior", "phase": .65, "position": Vector3(24,12,30), "target": Vector3(0,2,0)},
			{"name": "day-interior", "phase": .18, "position": Vector3(-.5,1.65,7), "target": Vector3(.3,1.45,-6)},
			{"name": "night-interior", "phase": .65, "position": Vector3(-.5,1.65,7), "target": Vector3(.3,1.45,-6)},
		]
	for view in views:
		game.day_phase = view.phase
		game._update_daylight(0)
		game.camera.global_position = building.to_global(view.position)
		game.camera.look_at(building.to_global(view.target))
		if shopping:
			for finish in finishes:
				assert(is_factory_finish(finish), "Lighting changed an immutable pooled finish")
			assert(not finishes.has(building.sign_wash_diffuser))
			assert(not finishes.has(building.opal))
			assert(not finishes.has(building.glass))
		# Recreate private bindings with the same geometry and material properties.
		for stage in ["separate-1", "pooled-1", "separate-2", "pooled-2"]:
			for child in pooled:
				child.material_override = pooled[child] if stage.begins_with("pooled") else pooled[child].duplicate()
			var label: String = stage if view.name == "" else str(view.name) + "-" + stage
			if not await measure(game, label):
				if samples != null:
					samples.close()
				game.free()
				quit(1)
				return
	if samples != null:
		samples.close()
	game._finish_quit(false)
