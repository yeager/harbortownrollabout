extends SceneTree
## Run with --rendering-method gl_compatibility. The benchmark opens a 960 × 600 window.
## Use a fresh XDG_DATA_HOME so saved game preferences do not influence the run.
## Pass Godot --fixed-fps 60 before --script to compare the same simulated duration.
## The reported frame times always use the wall clock.
## Pass options after --. Use --bakery for the bakery junction,
## --no-lamp-shadows to suppress lamp shadows, and --long-view to extend the camera range.
## Use --no-sun-shadows to isolate directional shadow cost.
## Use --short-sun-shadows or --full-sun-shadows to force a 24 m or 45 m directional shadow range.
## Use --short-view to measure a 160 m camera range.
## Use --view-100 to measure a 100 m camera range.
## Use --view-130 to measure a 130 m camera range.
## Use --no-msaa to disable 3D MSAA for the benchmark.
## Use --scale-3d-75 to render the 3D scene at 75% per axis with bilinear scaling.
## Use --daylight for dry midday on the same route. The default is evening rain.
## Use --half-rain-particles to measure lower rain density without changing road wetness.
## Use --deck-window for a 1280 × 800 window. Use --hide-traffic-models
## to suppress the moving traffic meshes while retaining simulation and headlights.
## Use --no-traffic-beams to suppress road illumination while retaining traffic and the lit lenses.
## Use --short-tree-detail to switch street trees to cards at 24 m.
## Use --short-cabin-view to limit traffic occupants to 40 m in the benchmark.
## Use --short-parking-view to limit parked vehicle meshes to 80 m.
## Use --whole-parking-view to apply the same range to each whole parked vehicle.
## Experimental parking options replace the built-in Steam Deck parking limit.
## Use --traffic-shadow-radius to test a 24 m shadow range for moving road vehicles.
## Use --traffic-lod to try earlier switching to imported mesh LODs.
## Use --batch-traffic to measure merged traffic bodywork with separate wheels and occupants.
## Add --traffic-lod to generate and enable LODs for the merged meshes.
## Use --expect-traffic=NUMBER to reject a run with a different final traffic checksum.
## Use --expect-trajectory=NUMBER to check every sampled traffic position.
## Use --render-times to sample the root viewport CPU and GPU render timers.
## Use --csv=/absolute/path.csv to save frame times and route positions in frame order.
## Use --frames=NUMBER for a shorter or longer sample over the same 48 m route.
## Compare runs with the same frame count, since it also changes the simulated drive time.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("The frame benchmark requires a graphical Godot session.")
		quit(2)
		return
	var options := OS.get_cmdline_user_args()
	if "--short-parking-view" in options and "--whole-parking-view" in options:
		printerr("Select one parking distance experiment: --short-parking-view or --whole-parking-view.")
		quit(2)
		return

	var csv_path := ""
	var expected_traffic := ""
	var expected_trajectory := ""
	var sample_frames := 240
	for option in options:
		if option.begins_with("--expect-traffic="):
			expected_traffic = option.trim_prefix("--expect-traffic=")
			if not expected_traffic.is_valid_int():
				printerr("--expect-traffic requires an integer checksum.")
				quit(2)
				return
		elif option.begins_with("--expect-trajectory="):
			expected_trajectory = option.trim_prefix("--expect-trajectory=")
			if not expected_trajectory.is_valid_int():
				printerr("--expect-trajectory requires an integer checksum.")
				quit(2)
				return
		elif option.begins_with("--frames="):
			var count := option.trim_prefix("--frames=")
			if not count.is_valid_int() or count.to_int() <= 0:
				printerr("--frames requires a positive integer.")
				quit(2)
				return
			sample_frames = count.to_int()
		elif option.begins_with("--csv="):
			csv_path = option.trim_prefix("--csv=")
			if not csv_path.is_absolute_path():
				printerr("--csv requires an absolute file path.")
				quit(2)
				return

	root.mode = Window.MODE_WINDOWED
	var deck_window := "--deck-window" in options
	var requested_size := Vector2i(1280, 800) if deck_window else Vector2i(960, 600)
	root.borderless = deck_window
	root.size = requested_size
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	Engine.max_fps = 0
	if "--no-msaa" in options:
		root.msaa_3d = Viewport.MSAA_DISABLED
	if "--scale-3d-75" in options:
		root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		root.scaling_3d_scale = .75
	var daylight := "--daylight" in options
	var phase := 0.0 if daylight else .27
	game.time_mode = 2
	game.day_phase = phase
	game.weather.season_setting = 2
	game.weather.weather_setting = 1 if daylight else 2
	game.weather.tick(160)
	if "--half-rain-particles" in options:
		game.weather.rain_particles.amount /= 2
	if "--long-view" in options:
		game.long_view_distance = true
		game.camera.far = game._camera_view_distance()
	elif "--view-130" in options:
		game.camera.far = 130.0
	elif "--view-100" in options:
		game.camera.far = 100.0
	elif "--short-view" in options:
		game.camera.far = 160.0
	var traffic_beams := "--no-traffic-beams" not in options
	var traffic_beam_count: int = game.traffic_headlights.size()
	if not traffic_beams:
		for beam: SpotLight3D in game.traffic_headlights:
			beam.queue_free()
		game.traffic_headlights.clear()
	await process_frame
	var bakery := "--bakery" in options
	var lamp_shadows: bool = game.streetlamp_shadows and "--no-lamp-shadows" not in options
	for lamp: SpotLight3D in game.shadow_streetlamps:
		lamp.shadow_enabled = lamp_shadows
	if "--no-sun-shadows" in options:
		game.city_sun.shadow_enabled = false
	elif "--short-sun-shadows" in options:
		game.city_sun.directional_shadow_max_distance = 24.0
	elif "--full-sun-shadows" in options:
		game.city_sun.directional_shadow_max_distance = 45.0
	var short_parking_view := "--short-parking-view" in options
	var whole_parking_view := "--whole-parking-view" in options
	if short_parking_view or whole_parking_view:
		game.deck_short_parking_view = false
	var deck_parking_limit: bool = game.deck_short_parking_view and not game.long_view_distance
	if short_parking_view:
		for parked: Node3D in game.parked_cars:
			for mesh: MeshInstance3D in parked.find_children("*", "MeshInstance3D", true, false):
				mesh.visibility_range_end = 80.0
	var parking_layers := {}
	var parked_in_range := {}
	var parking_layer_writes := 0
	if whole_parking_view:
		for parked: Node3D in game.parked_cars:
			var layers := {}
			for geometry: GeometryInstance3D in parked.find_children("*", "GeometryInstance3D", true, false):
				layers[geometry] = geometry.layers
			parking_layers[parked] = layers
			parked_in_range[parked] = true
	var short_tree_detail := "--short-tree-detail" in options
	var tree_parts_changed := 0
	if short_tree_detail:
		for tree in game.find_children("StreetTree_*", "Node3D", false, false):
			for part: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
				if part.visibility_range_end == 32.0:
					part.visibility_range_end = 24.0
					tree_parts_changed += 1
				elif part.visibility_range_begin == 32.0:
					part.visibility_range_begin = 24.0
					tree_parts_changed += 1
	var short_cabin_view := "--short-cabin-view" in options
	var hide_traffic_models := "--hide-traffic-models" in options
	var traffic_lod := "--traffic-lod" in options
	var batch_traffic := "--batch-traffic" in options
	var wheel_rotations := {}
	var start_positions: Array[Vector3] = []
	for item in game.traffic_data:
		var actor: Node3D = item.actor
		start_positions.append(actor.position)
		if short_cabin_view:
			var cabin: Node3D = item.model.get_node_or_null("TrafficOccupants")
			if cabin:
				for mesh: MeshInstance3D in cabin.find_children("*", "MeshInstance3D", true, false):
					mesh.visibility_range_end = 40.0

		if hide_traffic_models:
			item.model.hide()
		elif batch_traffic:
			_batch_traffic_model(item.model, item.wheels, traffic_lod)
			for wheel: Node3D in item.wheels:
				wheel_rotations[wheel] = wheel.basis
		elif traffic_lod:
			for mesh: MeshInstance3D in item.model.find_children("*", "MeshInstance3D", true, false):
				mesh.lod_bias = .25
	var midpoint: float = -12.0 if bakery else game.STATION_DROP.x
	game.ambulance.rotation.y = -PI/2
	var times := PackedFloat64Array()
	var route_positions := PackedVector2Array()
	var draw_calls := PackedInt64Array()
	var primitives := PackedInt64Array()
	var previous := 0
	var shorten_shadows := "--traffic-shadow-radius" in options
	var shadow_meshes := {}
	if shorten_shadows:
		for item in game.traffic_data:
			var meshes: Array[Node] = item.model.find_children("*", "GeometryInstance3D", true, false)
			shadow_meshes[item.actor] = meshes.filter(func(mesh: GeometryInstance3D): return mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	var nearby_shadows := {}
	var largest_disabled := 0
	var traffic_trajectory := PackedVector3Array()
	var simulation_times := PackedFloat64Array()
	var measure_render_times := "--render-times" in options
	var viewport_rid := root.get_viewport_rid()
	var render_cpu_times := PackedFloat64Array()
	var render_gpu_times := PackedFloat64Array()
	if measure_render_times:
		RenderingServer.viewport_set_measure_render_time(viewport_rid, true)
	var warmup_frames := mini(60, ceili(sample_frames * .25))
	for frame in range(-warmup_frames, sample_frames + 1):
		game.day_phase = phase
		var x := midpoint - 24.0 + maxf(frame, 0) * (48.0 / sample_frames)
		game.ambulance.position = Vector3(x,game._surface_height(x,2.35),2.35)
		var simulation_start := Time.get_ticks_usec()
		game._process(1.0 / 60.0)
		if frame > 0:
			simulation_times.append((Time.get_ticks_usec() - simulation_start) / 1000.0)
		for item in game.traffic_data:
			traffic_trajectory.append(item.actor.position)
		game._update_camera(0,true)
		if whole_parking_view:
			var camera_position: Vector3 = game.camera.global_position
			for parked: Node3D in parking_layers:
				var nearby := parked.global_position.distance_squared_to(camera_position) <= 80.0 * 80.0
				if nearby == parked_in_range[parked]:
					continue
				parked_in_range[parked] = nearby
				for geometry: GeometryInstance3D in parking_layers[parked]:
					geometry.layers = parking_layers[parked][geometry] if nearby else 0
					parking_layer_writes += 1

		if shorten_shadows:
			var disabled := 0
			for actor: Node3D in shadow_meshes:
				var nearby := actor.position.distance_squared_to(game.camera.position) <= 24.0 * 24.0
				if not nearby:
					disabled += 1
				if nearby_shadows.get(actor) != nearby:
					for mesh: GeometryInstance3D in shadow_meshes[actor]:
						mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if nearby else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					nearby_shadows[actor] = nearby
			largest_disabled = maxi(largest_disabled, disabled)

		await process_frame
		var now := Time.get_ticks_usec()
		if frame > 0:
			times.append((now-previous)/1000.0)
			if measure_render_times:
				render_cpu_times.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid))
				render_gpu_times.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid))
			if not csv_path.is_empty():
				route_positions.append(Vector2(x, 2.35))
			draw_calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			primitives.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		previous = now
	var actual_rain: bool = game.weather.rain_particles.emitting
	if root.size != requested_size:
		printerr("Benchmark resolution changed: requested ", requested_size, ", got ", root.size)
		quit(1)
		return
	if game.traffic_data.is_empty() or actual_rain == daylight or (game.last_night >= .5) == daylight:
		printerr("Benchmark conditions were not active")
		quit(1)
		return
	var moved_vehicles := 0
	var final_traffic_positions := PackedVector3Array()
	for index in game.traffic_data.size():
		var actor: Node3D = game.traffic_data[index].actor
		final_traffic_positions.append(actor.position)
		if actor.position.distance_to(start_positions[index]) > .1:
			moved_vehicles += 1
	if moved_vehicles == 0:
		printerr("Traffic did not move during the benchmark")
		quit(1)
		return
	var traffic_checksum := hash(final_traffic_positions)
	if not expected_traffic.is_empty() and traffic_checksum != expected_traffic.to_int():
		printerr("Traffic replay differs: expected ", expected_traffic, ", measured ", traffic_checksum)
		quit(1)
		return
	var trajectory_checksum := hash(traffic_trajectory)
	if not expected_trajectory.is_empty() and trajectory_checksum != expected_trajectory.to_int():
		printerr("Traffic trajectory differs: expected ", expected_trajectory, ", measured ", trajectory_checksum)
		quit(1)
		return
	var rotating_wheels := 0
	for wheel: Node3D in wheel_rotations:
		if wheel.is_visible_in_tree() and not wheel.basis.is_equal_approx(wheel_rotations[wheel]):
			rotating_wheels += 1
	if batch_traffic and not hide_traffic_models and rotating_wheels == 0:
		printerr("No visible traffic wheel rotated during the benchmark")
		quit(1)
		return
	var over_60_fps_budget := 0
	var over_30_fps_budget := 0
	var consecutive_slow := 0
	var longest_slow_run := 0
	for milliseconds in times:
		if milliseconds > 1000.0 / 60.0:
			over_60_fps_budget += 1
		if milliseconds > 1000.0 / 30.0:
			over_30_fps_budget += 1
			consecutive_slow += 1
			longest_slow_run = maxi(longest_slow_run, consecutive_slow)
		else:
			consecutive_slow = 0
	if not csv_path.is_empty():
		var csv := FileAccess.open(csv_path, FileAccess.WRITE)
		if csv == null:
			printerr("Could not open frame CSV: ", csv_path, " (", error_string(FileAccess.get_open_error()), ")")
			quit(1)
			return
		csv.store_csv_line(["frame", "world_x", "world_z", "frame_ms", "draw_calls", "primitives", "game_update_ms"])
		for i in times.size():
			var position := route_positions[i]
			csv.store_csv_line([str(i + 1), "%.3f" % position.x, "%.3f" % position.y,
				"%.3f" % times[i], str(draw_calls[i]), str(primitives[i]), "%.3f" % simulation_times[i]])
		csv.flush()
		if csv.get_error() != OK:
			printerr("Could not finish writing frame CSV: ", csv_path)
			quit(1)
			return
		print("Frame CSV: ", csv_path)
	times.sort()
	draw_calls.sort()
	primitives.sort()
	var median_low := floori((times.size() - 1) * .5)
	var median_high := floori(times.size() * .5)
	if draw_calls[median_high] <= 0 or primitives[median_high] <= 0:
		printerr("The renderer reported no geometry in the median benchmark sample.")
		quit(1)
		return
	print("Renderer: ", RenderingServer.get_current_rendering_method(),
		" | driver: ", RenderingServer.get_current_rendering_driver_name(),
		" | VSync mode: ", DisplayServer.window_get_vsync_mode())
	print("Bakery junction drive" if bakery else "Station drive", " | ", RenderingServer.get_video_adapter_name(), " | ", root.size,
		" | ", "dry daylight" if daylight else "evening rain", " | camera range ", game.camera.far, " m | lamp shadows ", lamp_shadows, " | sun shadows ", game.city_sun.shadow_enabled,
		" | traffic beams ", traffic_beams, " (", traffic_beam_count, " lights) | sun shadow range ", game.city_sun.directional_shadow_max_distance, " m | 3D scale ", root.scaling_3d_scale, " | 3D MSAA mode ", root.msaa_3d,
		" | traffic ", game.traffic_data.size(), " | moved ", moved_vehicles,
		" | models visible ", not hide_traffic_models, " | short cabin view ", short_cabin_view, " | Deck parking limit ", deck_parking_limit, " | short parking view ", short_parking_view, " | whole parking view ", whole_parking_view, " | earlier traffic LOD ", traffic_lod, " | batched traffic ", batch_traffic, " | rotating wheels ", rotating_wheels, " | frames ", times.size(),
		" | median %.2f ms | p95 %.2f ms | p99 %.2f ms | max %.2f ms" % [
			(times[median_low]+times[median_high])*.5, times[ceili(times.size() * .95) - 1],
			times[ceili(times.size() * .99) - 1], times[-1]])
	print("Traffic positions checksum (start / finish): ", hash(PackedVector3Array(start_positions)), " / ", traffic_checksum)
	print("Traffic trajectory checksum: ", trajectory_checksum)
	simulation_times.sort()
	print("Game update CPU wall time | median %.2f ms | p95 %.2f ms" % [
		(simulation_times[median_low] + simulation_times[median_high]) * .5, simulation_times[ceili(simulation_times.size() * .95) - 1]])
	print("Frames over 60 fps budget: %d/%d | over 30 fps budget: %d/%d | longest over-30-budget run: %d" % [
		over_60_fps_budget, times.size(), over_30_fps_budget, times.size(), longest_slow_run])
	if measure_render_times:
		render_cpu_times.sort()
		render_gpu_times.sort()
		print("Root viewport render time | CPU median %.2f ms | GPU median %.2f ms | GPU p95 %.2f ms" % [
			(render_cpu_times[median_low] + render_cpu_times[median_high]) * .5,
			(render_gpu_times[median_low] + render_gpu_times[median_high]) * .5,
			render_gpu_times[ceili(render_gpu_times.size() * .95) - 1]])
	if shorten_shadows:
		print("Maximum distant vehicles casting no shadow: ", largest_disabled)
	if whole_parking_view:
		print("Parked vehicle render-layer updates: ", parking_layer_writes)
	print("Median per frame | draw calls %d | primitives %d" % [
		(draw_calls[median_low]+draw_calls[median_high])*.5, (primitives[median_low]+primitives[median_high])*.5])
	if short_tree_detail:
		print("Tree meshes with adjusted detail distance: ", tree_parts_changed)
	print("Rain particles capacity: ", game.weather.rain_particles.amount)
	game._finish_quit(false)

func _batch_traffic_model(model: Node3D, wheels: Array[Node3D], generate_lods: bool) -> void:
	var surfaces := {}
	var world_to_model := model.global_transform.affine_inverse()
	var moving_roots: Array[Node] = []
	var occupants := model.get_node_or_null("TrafficOccupants")
	if occupants:
		moving_roots.append(occupants)
	for wheel: Node3D in wheels:
		var steering_pivot := wheel.get_parent()
		moving_roots.append(wheel if steering_pivot == model else steering_pivot)
	var originals: Array[MeshInstance3D] = []
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree() or part.mesh == null or part.get_child_count() > 0 or String(part.name).begins_with("Flash"):
			continue
		if moving_roots.any(func(branch: Node) -> bool: return branch == part or branch.is_ancestor_of(part)):
			continue
		var transform := world_to_model * part.global_transform
		var indices := range(part.mesh.get_surface_count())
		if part.mesh is ArrayMesh and indices.any(func(index: int) -> bool:
				return part.mesh.surface_get_primitive_type(index) != Mesh.PRIMITIVE_TRIANGLES):
			continue
		# Transparent panes need separate instances for depth sorting.
		if indices.any(func(index: int) -> bool:
				var material := part.get_active_material(index)
				return material is ShaderMaterial or (material is BaseMaterial3D and material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED)):
			continue
		for index in indices:
			var material := part.get_active_material(index)
			if not surfaces.has(material):
				var builder := SurfaceTool.new()
				builder.begin(Mesh.PRIMITIVE_TRIANGLES)
				builder.set_material(material)
				surfaces[material] = builder
			surfaces[material].append_from(part.mesh, index, transform)
		originals.append(part)
	var merged := ArrayMesh.new()
	for builder: SurfaceTool in surfaces.values():
		builder.commit(merged)
	if merged.get_surface_count() == 0:
		return
	if generate_lods:
		var imported := ImporterMesh.new()
		for index in merged.get_surface_count():
			imported.add_surface(Mesh.PRIMITIVE_TRIANGLES, merged.surface_get_arrays(index),
				[], {}, merged.surface_get_material(index))
		imported.generate_lods(60.0, 25.0, [])
		merged = imported.get_mesh()
	var replica := MeshInstance3D.new()
	if generate_lods:
		replica.lod_bias = .25
	replica.mesh = merged
	model.add_child(replica)
	for part in originals:
		part.hide()
