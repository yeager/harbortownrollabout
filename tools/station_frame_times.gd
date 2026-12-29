extends SceneTree
## Pass --render-thread safe or --render-thread separate before --script to compare submission threading.
## Use the same --render-times choice in both runs. Timer samples are collected on the rendering thread.
## Pass --rendering-method before --script to select the renderer. The benchmark opens a 960 × 600 window.
## Add --no-radio to exclude song/cover resource variation from controlled comparisons.
## Use a fresh XDG_DATA_HOME so saved game preferences do not influence the run.
## Add --box-inventory with --draw-detail for local same-size and material candidates.
## Add --full-displays to --display-route to reproduce the original police displays without distance limits.
## Add --repeat-minibus to --display-route to freeze at the first reveal and repeat layer transitions.
## Use --display-route with --drive --performance-settings --frames=240 for the police yard approach.
## Add --display-times to --display-detail to time eight alternating blocks after the screenshot checks.
## Add --display-detail to --draw-breakdown with --performance-settings to restore each distant police display.
## Add --import-detail to --draw-breakdown to isolate imported scenery by source file.
## Add --draw-detail to --draw-breakdown to split world and player geometry by mesh type.
## Add --pickup-open to --pickup-cells for elevated ABBA samples and user:// images.
## Add --pickup-cells to --parking-breakdown to test spatial batches at the last stop.
## Add --parking-controls to compare full mesh detail and bypass occlusion in the last frozen view.
## Use --facade-instances for three held facade comparisons instead of route timings.
## Use --parking-breakdown with --experimental-parked-batching for three frozen views instead of timings.
## Use --draw-breakdown to stop at 25% of the route and isolate geometry groups instead of recording timings.
## Add --update-phases to include instrumented game update durations in the CSV.
## Add --canal-bridge for the eastbound bridge with eight seconds of ferry wake history.
## Add --construction-site for the avenue along the construction yard.
## Pass Godot --fixed-fps 60 before --script to compare the same simulated duration.
## The reported frame times always use the wall clock.
## Use --arcade-approach --drive for the westbound Glasgården lane.
## Add --no-arcade-panels to disable only the six solid arcade occluders.
## Pass options after --. Use --west-clinic, --clinic-east, --bakery, --depot, --warehouse, --shopping-center or --construction-site to select a route.
## Add --private-warehouse-materials with --warehouse to reconstruct the old separate-material control.
## Add --experimental-shopping-materials to enable the mall candidate; it is disabled by default.
## Add --shopping-side to track the storefront from the pavement during a shopping centre drive.
## Use --shopping-panels on that route to test the five shopping centre occluders.
## Add --private-shopping-materials with --shopping-center to compare separate factory finishes.
## Use --lamp-shadows or --no-lamp-shadows to compare cast shadows independently of the platform default.
## Use --long-view to extend the camera range.
## Use --experimental-lamp-lod to simplify distant streetlamp housings and diffusers.
## Use --experimental-lamp-lod-late instead to retain the full silhouette farther away.
## Use --near-lamp-shadows to cut off lamp shadows at 12 m while leaving the lights on.
## Use --no-streetlamp-beams to suppress streetlamp illumination while retaining the emissive lenses.
## --restore-cabinet-shadows restores the player ambulance fittings for matched drives.
## Use --single-shadow-map with --near-sun-shadows to measure a single orthographic shadow map.
## Use --no-sun-shadows to isolate directional shadow cost.
## Use --near-sun-shadows, --short-sun-shadows or --full-sun-shadows to force a 12 m, 24 m or 45 m range.
## Explicit sun shadow settings suspend adaptive graphics for the measurement.
## Use --short-view to measure a 160 m camera range.
## Use --view-100 or --view-80 to measure a 100 m or 80 m camera range.
## Use --view-130 to measure a 130 m camera range.
## Use --view-220 to restore the previous 220 m range for comparisons with the performance preset.
## Use --no-msaa to disable 3D MSAA for the benchmark.
## Use --scale-3d-75 or --scale-3d-50 to set the 3D resolution per axis with bilinear scaling.
## Use --performance-settings to apply the in-game graphics preset.
## Use --adaptive-graphics to explicitly enable adaptation even on fresh Linux profiles.
## Combine with --view-130 to use the starting range of a new Windows profile.
## Add --no-adaptive-graphics to hold the preset resolution, shadows and view distance fixed.
## Add --default-model-detail to let adaptive graphics manage model detail after applying the preset.
## Add --full-parked-shadows to keep parked shadows at full range after applying the preset.
## Add --full-parking-view to keep parked vehicles visible at a distance for comparison.
## Use --sky-transition to change the sky reflection uniforms along the route.
## Add --full-sky-reflections to compare 256 px sky reflections with the 128 px preset.
## Use --quality-sky to compare processing each sky reflection update in one frame.
## Use --vehicle=N to select a zero-based garage index before starting the game.
## Use --daylight for dry midday on the same route. The default is evening rain.
## Use --sunset for a dry transition from daylight to night during the measured frames.
## Use --dry-night for fixed dry midnight or --dry-dusk for the former 18:29 lighting on the same route.
## Add --warning-lights to either fixed dry lighting mode for blue lights without the siren.
## Use --half-rain-particles to measure lower rain density without changing road wetness.
## Use --hide-rain-particles to suppress rendering airborne drops while retaining the weather simulation.
## Use --deck-window for a 1280 × 800 window. Use --hide-traffic-models
## to suppress the moving traffic meshes while retaining simulation and headlights.
## Use --hide-player-geometry to isolate player rendering while retaining simulation and lights.
## Use --isolate-hidden-driver-poses to keep unused poses in a stationary hidden cache.
## This diagnostic keeps empty named placeholders; vehicle switching is unsupported in that test.
## Use --no-traffic-beams to suppress road illumination while retaining traffic and the lit lenses.
## Use --near-traffic-beams or --default-traffic-beams to select the corresponding road headlight setting.
## Use --short-tree-detail to switch street trees to cards at 24 m.
## Use --short-cabin-view to limit traffic occupants to 40 m in the benchmark.
## Use --report-traffic-geometry to list mesh instances and surfaces by traffic model.
## Use --short-parking-view to limit parked vehicle meshes to 80 m.
## Use --hide-parked-models to isolate parked vehicle rendering while retaining collision.
## Use --no-parked-shadows to isolate the shadows cast by parked vehicle geometry.
## Use --parked-shadow-24 to keep ordinary parked-vehicle shadows within 24 m of the camera.
## Use --whole-parking-view to apply the same range to each whole parked vehicle.
## Use --game-parking-view to test the game's 80 m whole-vehicle limit without changing other graphics settings.
## Use --parking-view-60 with --performance-settings to test shorter in-game parked vehicle visibility.
## Experimental parking options replace the built-in Steam parked vehicle limit.
## Use --traffic-shadow-radius to test a 24 m shadow range for moving road vehicles.
## Use --traffic-lod to try earlier switching to imported mesh LODs.
## Use --mesh-lod-4 or --mesh-lod-1 to force the viewport mesh LOD threshold.
## Desktop Compatibility enables solid building occlusion by default.
## Add --station-sign-occluders to test the four opaque roof signs when occlusion is enabled.
## Use --museum-approach --drive --daylight --frames=150 to drive west along the museum avenue.
## Add --no-hangar-walls to disable only the thirteen museum occluders for comparison.
## Use --building-occluders to enable them explicitly in other renderers.
## Use --no-building-occluders to compare without them, including after applying the performance preset.
## Add --experimental-parked-batching to measure the game's seven batched parked vehicles.
## Use --batch-parking-lod with --depot --full-parking-view to profile a static parking snapshot.
## Add --cache-parking-lod to save and reuse that snapshot in the benchmark user directory.
## Use --batch-traffic to measure merged motor-vehicle bodywork with separate wheels and occupants.
## Add --traffic-lod to generate and enable LODs for the merged meshes.
## Use --expect-traffic=NUMBER to match the finish value on the "Traffic positions checksum" line.
## Use --fixed-traffic-paint to keep ordinary-car colours identical across fresh benchmark profiles.
## Use --expect-trajectory=NUMBER to match the "Traffic trajectory checksum" across every sampled position.
## Use --vsync to enable vertical sync for the sample. The benchmark defaults to off.
## Use --render-times to sample the root viewport CPU and GPU render timers.
## Add --engine-times for engine process/physics/navigation snapshots and pre/post draw wall time.
## Add --warm-equipment to reproduce the Compatibility splash material pass.
## Reports setup and time to the first post-draw separately. This includes other
## frame work and does not wait for background cache writes or GPU completion.
## Add --update-scheduler alongside --draw-scheduler to sample game._process separately.
## Add --draw-scheduler with --engine-times and --csv on Linux for per-draw thread and host counters.
## In the pinned engine, process monitors report per-window maxima, updated about once a second.
## These snapshots and the render span are not disjoint additive frame phases.
## With --csv, these timers and the cumulative pipeline counters are appended in sampling order.
## Use --image=/absolute/path.png for a final-view capture after sampling.
## Use --csv=/absolute/path.csv to save frame times, route positions and effective graphics settings in frame order.
## Use --frames=NUMBER to set the sample length. The default camera path covers 48 m.
## Add --drive to use fixed throttle and steering through the normal driving code.
## In driving mode, the CSV records the actual positions reached by the player vehicle.
## Compare runs with the same frame count, since it also changes the simulated drive time.
## The window_focused CSV column is 1 only when the measurement interval retained focus.
## Each measured interval must include one completed draw, even without --require-focus.
## Use --require-focus to reject a run with any unfocused samples.
## Use --max-frame-ms=NUMBER to reject a run above a caller-selected frame time.
## Use --min-drive-progress=METRES with --drive to reject a route that stops before its target.
## Both checks preserve the CSV and summary before returning a nonzero exit code.
## Use --warm-route to render the full route once before advancing the traffic simulation.
## Add --warm-sunset with --warm-route and --sunset to render the lighting transition during warmup.

var focus_lost_in_interval := false

# Nested timers overlap the parent update phases. Keep their CSV prefix distinct.
class RouteProbe extends "res://tools/update_phase_profile.gd".PhaseProbe:
	var nested_times := {}
	func begin() -> void:
		nested_times.clear()
		super.begin()
	func record_pickup(part: String, start_usec: int) -> void:
		var elapsed := Time.get_ticks_usec() - start_usec
		var key := "pickup_%s_ms" % part
		nested_times[key] = nested_times.get(key, 0.0) + elapsed / 1000.0
	func record_star_dispatch(prepare_usec: int, dispatch_usec: int, encode_usec: int) -> void:
		# Encoding is a subset of preparation.
		nested_times["save_star_encode_ms"] = nested_times.get("save_star_encode_ms", 0.0) + encode_usec / 1000.0
		nested_times["save_star_prepare_ms"] = nested_times.get("save_star_prepare_ms", 0.0) + prepare_usec / 1000.0
		nested_times["save_star_dispatch_ms"] = nested_times.get("save_star_dispatch_ms", 0.0) + dispatch_usec / 1000.0
	func record_save(source: String, prepare_usec: int, pending_usec: int, rename_usec: int) -> void:
		var parts := {"prepare": prepare_usec, "write": pending_usec + rename_usec,
			"pending": pending_usec, "rename": rename_usec}
		for part in parts:
			var key := "save_%s_%s_ms" % [source, part]
			nested_times[key] = nested_times.get(key, 0.0) + float(parts[part]) / 1000.0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("The frame benchmark requires a graphical Godot session.")
		quit(2)
		return
	if FileAccess.file_exists(preload("res://l10n/localization.gd").SETTINGS_PATH) \
			or FileAccess.file_exists("user://graphics.cfg"):
		printerr("The frame benchmark needs an isolated user directory without saved preferences or graphics settings. Existing mesh caches are supported.")
		quit(2)
		return
	var options := OS.get_cmdline_user_args()
	if "--clinic-east" in options:
		for conflict in ["--west-clinic", "--display-route", "--bakery", "--depot", "--warehouse",
				"--shopping-center", "--construction-site", "--canal-bridge", "--museum-approach", "--arcade-approach"]:
			if conflict in options:
				printerr("--clinic-east conflicts with ", conflict)
				quit(2)
				return
	var scheduler := preload("res://tools/draw_scheduler.gd").new() if "--draw-scheduler" in options else null
	var scheduler_rows: Array[PackedStringArray] = []
	if scheduler and ("--engine-times" not in options or not scheduler.available()):
		printerr("Draw scheduler sampling requires --engine-times and Linux per-thread and I/O pressure counters.")
		quit(2)
		return
	var update_scheduler := preload("res://tools/draw_scheduler.gd").new() if "--update-scheduler" in options else null
	var update_rows: Array[PackedStringArray] = []
	if update_scheduler and not scheduler:
		printerr("Update scheduler sampling requires --draw-scheduler.")
		quit(2)
		return
	var shadow_override_count := 0
	for flag in ["--no-sun-shadows", "--near-sun-shadows", "--short-sun-shadows", "--full-sun-shadows"]:
		shadow_override_count += int(flag in options)
	var force_adaptive := "--adaptive-graphics" in options
	if force_adaptive and ("--no-adaptive-graphics" in options or shadow_override_count or "--view-80" in options):
		printerr("Adaptive graphics requires a supported view range and no fixed shadow or adaptation override.")
		quit(2)
		return
	if shadow_override_count > 1:
		printerr("Select only one directional shadow override.")
		quit(2)
		return
	if "--building-occluders" in options and "--no-building-occluders" in options:
		printerr("Select only one building occlusion override.")
		quit(2)
		return
	if "--lamp-shadows" in options and ("--no-lamp-shadows" in options or "--no-streetlamp-beams" in options):
		printerr("Use --lamp-shadows only with active streetlamps and without --no-lamp-shadows.")
		quit(2)
		return
	var drive := "--drive" in options
	var museum := "--museum-approach" in options
	var arcade := "--arcade-approach" in options
	var shopping_side := "--shopping-side" in options
	if shopping_side or "--shopping-panels" in options:
		if not drive or "--shopping-center" not in options or "--no-building-occluders" in options:
			printerr("Shopping panel comparisons require --shopping-center --drive and building occlusion.")
			quit(2)
			return
	if "--no-arcade-panels" in options and not arcade:
		printerr("--no-arcade-panels requires --arcade-approach")
		quit(2)
		return
	if museum or arcade:
		var route_flag := "--museum-approach" if museum else "--arcade-approach"
		if not drive or "--no-building-occluders" in options:
			printerr(route_flag, " requires --drive and building occlusion.")
			quit(2)
			return
		# The standard warmup sweeps east, away from these westbound routes.
		for conflict in ["--warm-route", "--display-route", "--west-clinic", "--bakery", "--depot",
				"--warehouse", "--shopping-center", "--construction-site", "--canal-bridge",
				"--arcade-approach" if museum else "--museum-approach"]:
			if conflict in options:
				printerr(route_flag, " conflicts with ", conflict)
				quit(2)
				return
	if "--no-hangar-walls" in options and not museum:
		printerr("--no-hangar-walls requires --museum-approach")
		quit(2)
		return
	if int("--bakery" in options) + int("--depot" in options) + int("--warehouse" in options) + int("--shopping-center" in options) + int("--construction-site" in options) + int("--canal-bridge" in options) > 1:
		printerr("Select one route: --bakery, --depot, --warehouse, --shopping-center, --construction-site or --canal-bridge.")
		quit(2)
		return
	if "--private-warehouse-materials" in options and not "--warehouse" in options:
		printerr("--private-warehouse-materials requires --warehouse.")
		quit(2)
		return
	if "--private-shopping-materials" in options and not "--shopping-center" in options:
		printerr("--private-shopping-materials requires --shopping-center.")
		quit(2)
		return
	var hide_parked_models := "--hide-parked-models" in options
	var limit_parked_shadows := "--parked-shadow-24" in options
	if limit_parked_shadows and (hide_parked_models or "--no-parked-shadows" in options):
		printerr("--parked-shadow-24 requires parked vehicles and their shadows.")
		quit(2)
		return
	var batch_parking_lod := "--batch-parking-lod" in options
	var cache_parking_lod := "--cache-parking-lod" in options
	if cache_parking_lod and not batch_parking_lod:
		printerr("--cache-parking-lod requires --batch-parking-lod.")
		quit(2)
		return
	if batch_parking_lod and ("--depot" not in options or "--full-parking-view" not in options or hide_parked_models or "--short-parking-view" in options or "--whole-parking-view" in options or "--no-parked-shadows" in options):
		printerr("--batch-parking-lod requires --depot --full-parking-view without other parking experiments.")
		quit(2)
		return
	if hide_parked_models and ("--whole-parking-view" in options or "--short-parking-view" in options):
		printerr("Use --hide-parked-models without a parking distance experiment.")
		quit(2)
		return
	if "--short-parking-view" in options and "--whole-parking-view" in options:
		printerr("Select one parking distance experiment: --short-parking-view or --whole-parking-view.")
		quit(2)
		return

	var csv_path := ""
	var image_path := ""
	var expected_traffic := ""
	var expected_trajectory := ""
	var sample_frames := 240
	var facade_check = preload("res://tools/facade_instance_check.gd").new() if "--facade-instances" in options else null
	var max_frame_ms := INF
	var min_drive_progress := 0.0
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
		elif option.begins_with("--max-frame-ms="):
			var limit := option.trim_prefix("--max-frame-ms=")
			if not limit.is_valid_float() or not is_finite(limit.to_float()) or limit.to_float() <= 0.0:
				printerr("--max-frame-ms requires a positive finite number.")
				quit(2)
				return
			max_frame_ms = limit.to_float()
		elif option.begins_with("--min-drive-progress="):
			var distance := option.trim_prefix("--min-drive-progress=")
			if not drive or not distance.is_valid_float() or not is_finite(distance.to_float()) or distance.to_float() <= 0.0:
				printerr("--min-drive-progress requires --drive and a positive finite distance in metres.")
				quit(2)
				return
			min_drive_progress = distance.to_float()
		elif option.begins_with("--image="):
			image_path = option.trim_prefix("--image=")
			if not image_path.is_absolute_path():
				printerr("--image requires an absolute file path.")
				quit(2)
				return
		elif option.begins_with("--csv="):
			csv_path = option.trim_prefix("--csv=")
			if not csv_path.is_absolute_path():
				printerr("--csv requires an absolute file path.")
				quit(2)
				return

	root.mode = Window.MODE_WINDOWED
	var deck_window := "--deck-window" in options
	var requested_size := Vector2i(1280, 800) if deck_window else Vector2i(960, 600)
	# Keep the requested render area on desktops that subtract window decorations.
	root.borderless = true
	root.size = requested_size
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	# Observe the callback's actual thread; CLI overrides need not change ProjectSettings.
	var render_thread_identity := [0]
	RenderingServer.call_on_render_thread(func(): render_thread_identity[0] = OS.get_thread_caller_id())
	for frame in 3:
		await process_frame
	if render_thread_identity[0] == 0:
		printerr("Could not observe the rendering callback thread")
		quit(2)
		return
	print("Render callback thread | main ", OS.get_main_thread_id(), " | rendering ", render_thread_identity[0],
		" | separate ", render_thread_identity[0] != 0 and render_thread_identity[0] != OS.get_main_thread_id())
	seed(74)
	_print_host_pressure("before_scene")
	var scene_started := Time.get_ticks_usec()
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	if "--fixed-traffic-paint" in options:
		game.traffic_colour_offset = 0
	root.add_child(game)
	var city_ready := Time.get_ticks_usec()
	var requested_vehicle := -1
	for option in options:
		if option.begins_with("--vehicle="):
			var value := option.trim_prefix("--vehicle=")
			if not value.is_valid_int() or value.to_int() < 0 or value.to_int() >= game.parked_cars.size():
				printerr("Invalid garage index ", value)
				game._finish_quit(false, 2)
				return
			requested_vehicle = value.to_int()
			game._on_vehicle_selected(requested_vehicle)
	var exclude_radio := "--no-radio" in options
	if exclude_radio:
		game.restoring_radio = true
	game._start_game()
	# The panel trial reduced submissions but regressed storefront frame times.
	if "--shopping-panels" in options:
		game.shopping_center.add_panel_occluders()
	if "--experimental-lamp-lod-late" in options:
		_install_lamp_lods(game, .05)
	elif "--experimental-lamp-lod" in options:
		_install_lamp_lods(game, .025)
	if exclude_radio:
		game.radio_enabled = false
		game.restoring_radio = false
		game._sync_radio()
		assert(game.radio.stream == null, "Excluded radio must not load a song")
	if requested_vehicle >= 0 and game.vehicle_index != requested_vehicle:
		printerr("Vehicle selection failed")
		game._finish_quit(false, 2)
		return
	print("Route vehicle | ", game.vehicle_index, " | ", game.VEHICLE_NAMES_ALL[game.vehicle_index])
	var play_started := Time.get_ticks_usec()
	var runtime_parked_batches := 0
	for car: Node3D in game.parked_cars:
		if car.has_node("Batched park geometry"):
			runtime_parked_batches += 1
	print("Scene setup wall time | city ready %.2f ms | start game %.2f ms | runtime parked batches %d" % [
		(city_ready - scene_started) / 1000.0, (play_started - city_ready) / 1000.0, runtime_parked_batches])
	game.set_process(false)
	if "--isolate-hidden-driver-poses" in options:
		var isolated := _isolate_hidden_driver_poses(game)
		if isolated != 66:
			printerr("Expected 66 unused ambulance driver poses, found ", isolated)
			game._finish_quit(false, 1)
			return
		print("Stationary hidden driver poses: ", isolated)
	if "--private-warehouse-materials" in options:
		var private_finishes := 0
		for part in game.warehouse.get_children():
			if not part is MeshInstance3D or not part.mesh is BoxMesh:
				continue
			var material := part.material_override as StandardMaterial3D
			if material != null and preload("res://tools/warehouse_material_profile.gd").is_factory_finish(material):
				part.material_override = material.duplicate()
				private_finishes += 1
		print("Warehouse private-material control: ", private_finishes, " box parts")
	if "--private-shopping-materials" in options:
		var private_finishes := 0
		for part in game.shopping_center.get_children():
			if not part is MeshInstance3D or not part.mesh is BoxMesh:
				continue
			var material := part.material_override as StandardMaterial3D
			if material != null and preload("res://tools/warehouse_material_profile.gd").is_factory_finish(material):
				part.material_override = material.duplicate()
				private_finishes += 1
		print("Shopping centre private-material control: ", private_finishes, " box parts")
	var hidden_player_parts := 0
	if "--hide-player-geometry" in options:
		for part: GeometryInstance3D in game.ambulance.find_children("*", "GeometryInstance3D", true, false):
			if part.layers != 0:
				part.layers = 0
				hidden_player_parts += 1
		if hidden_player_parts == 0:
			printerr("No player geometry was available for the render isolation test.")
			quit(1)
			return
	Engine.max_fps = 0
	if "--performance-settings" in options:
		var performance: Button = game.find_child("GraphicsPerformance", true, false)
		performance.pressed.emit()
	if "--no-adaptive-graphics" in options:
		game.graphics_quality.select("adaptive_resolution", 0)
	if "--no-building-occluders" in options:
		game.graphics_quality.select("building_occlusion", 0)
		game._apply_building_occlusion()
	if "--building-occluders" in options and not root.use_occlusion_culling:
		printerr("No solid building cores found for the occlusion benchmark.")
		quit(1)
		return
	var occluder_count: int = game.find_children("Building occluder*", "OccluderInstance3D", true, false).size()
	if "--vsync" in options:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	if "--full-sky-reflections" in options:
		game.graphics_quality.select("sky_reflections", 256)
		game.graphics_quality.apply_lighting(game.city_sun, game.city_env)
	if "--full-parked-shadows" in options:
		var parking_shadows := game.find_child("LimitParkedVehicleShadows", true, false) as CheckButton
		parking_shadows.button_pressed = false
	if "--full-parking-view" in options:
		var parking_view: CheckButton = game.find_child("LimitParkedVehicleView", true, false)
		parking_view.button_pressed = false
	if "--default-model-detail" in options:
		game.graphics_quality.select("model_detail", game.graphics_quality.DEFAULT)
		root.mesh_lod_threshold = game.graphics_quality.startup.mesh_lod_threshold
	if "--mesh-lod-4" in options or "--mesh-lod-1" in options:
		var model_detail := 4 if "--mesh-lod-4" in options else 1
		game.graphics_quality.select("model_detail", model_detail)
		root.mesh_lod_threshold = float(model_detail)
	if "--no-msaa" in options:
		root.msaa_3d = Viewport.MSAA_DISABLED
	if "--scale-3d-75" in options or "--scale-3d-50" in options:
		root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		root.scaling_3d_scale = .50 if "--scale-3d-50" in options else .75
	var sunset := "--sunset" in options
	var dry_night := "--dry-night" in options
	var dry_dusk := "--dry-dusk" in options
	var warning_lights := "--warning-lights" in options
	if (int(dry_night) + int(dry_dusk) + int(sunset) + int("--daylight" in options) > 1) \
			or (warning_lights and not (dry_night or dry_dusk)):
		printerr("Choose one dry lighting mode; --warning-lights requires --dry-night or --dry-dusk.")
		quit(2)
		return
	var daylight := "--daylight" in options or sunset or dry_night or dry_dusk
	var phase := .18 if sunset else .5 if dry_night else .27 if dry_dusk else 0.0 if daylight else .27
	game.time_mode = 2
	game.day_phase = phase
	# Apply the benchmark clock before the first draw, independent of local time.
	game._update_daylight(0)
	game.weather.season_setting = 2
	game.weather.weather_setting = 1 if daylight else 2
	game.weather.tick(160)
	if warning_lights:
		game._toggle_lights()
		if not game.lights_on or game.sound_on:
			printerr("Warning lights must be on with the siren off")
			quit(2)
			return
	if "--half-rain-particles" in options:
		game.weather.rain_particles.amount /= 2
	if "--hide-rain-particles" in options:
		game.weather.rain_particles.hide()
	if "--long-view" in options:
		game.long_view_distance = true
		game.camera.far = game._camera_view_distance()
	elif "--view-220" in options:
		game.camera.far = 220.0
	elif "--view-130" in options:
		game.camera.far = 130.0
	elif "--view-100" in options or "--view-80" in options:
		game.camera.far = 80.0 if "--view-80" in options else 100.0
	elif "--short-view" in options:
		game.camera.far = 160.0
	if force_adaptive:
		if not game.graphics_quality.supports("adaptive_resolution"):
			printerr("This renderer configuration does not support adaptive graphics.")
			game._finish_quit(false, 2)
			return
		# A camera-only override would jump back to the profile range on the first change.
		if not game.long_view_distance:
			game.graphics_quality.select("view_range", roundi(game.camera.far))
		game.graphics_quality.select("adaptive_resolution", 1)
	print("Adaptive graphics enabled ", game.graphics_quality.adaptive_enabled(),
		" | configured range ", game._configured_view_distance())
	var traffic_beams := "--no-traffic-beams" not in options
	var traffic_beam_count: int = game.traffic_headlights.size()
	var short_beams := "--near-traffic-beams" in options
	var default_beams := "--default-traffic-beams" in options
	if (short_beams and default_beams) or (not traffic_beams and (short_beams or default_beams)):
		printerr("Select only one traffic headlight override.")
		quit(2)
		return
	if short_beams or default_beams:
		var quality = game.graphics_quality
		quality.select("traffic_headlight_range", quality.TRAFFIC_HEADLIGHTS_SHORT if short_beams else quality.DEFAULT)
		game._apply_traffic_headlight_range()
	if traffic_beams:
		for beam: SpotLight3D in game.traffic_headlights:
			if beam.has_meta(&"adjustable_traffic_headlight"):
				print("Road traffic headlight fade: %.0f–%.0f m" % [
					beam.distance_fade_begin, beam.distance_fade_begin + beam.distance_fade_length])
				break
	if not traffic_beams:
		for beam: SpotLight3D in game.traffic_headlights:
			beam.queue_free()
		game.traffic_headlights.clear()
	await process_frame
	var bakery := "--bakery" in options
	var lamp_beams := "--no-streetlamp-beams" not in options
	if not lamp_beams:
		for lamp in game.street_lights:
			lamp.hide()
		game.street_lights.clear()
	var lamp_shadows: bool = lamp_beams and (game.streetlamp_shadows or "--lamp-shadows" in options) and "--no-lamp-shadows" not in options
	for lamp: SpotLight3D in game.shadow_streetlamps:
		lamp.shadow_enabled = lamp_shadows
		if "--near-lamp-shadows" in options:
			lamp.distance_fade_shadow = 12.0
	var forced_sun_range := -1.0
	var sun_ranges := {"--no-sun-shadows": 0.0, "--near-sun-shadows": 12.0,
		"--short-sun-shadows": 24.0, "--full-sun-shadows": 45.0}
	for option in sun_ranges:
		if option in options:
			forced_sun_range = sun_ranges[option]
			break
	if forced_sun_range >= 0.0:
		game.graphics_quality.select("adaptive_resolution", 0)
		if forced_sun_range == 0.0:
			# Normal day/night updates must preserve this benchmark choice.
			game.graphics_quality.select("sun_shadows", 0)
		game.city_sun.shadow_enabled = forced_sun_range > 0.0
		if forced_sun_range > 0.0:
			game.city_sun.directional_shadow_max_distance = forced_sun_range
	if "--restore-cabinet-shadows" in options:
		var restored_fittings := 0
		for part in game.vehicle_model.get_node("Ambulans | Pickup 9310").get_children():
			if part is MeshInstance3D and part.layers == 1 and part.visible \
					and preload("res://scripts/ambulance_trim_batch.gd").is_patient_fitting(part) \
					and part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				restored_fittings += 1
		print("Restored player ambulance shadows ", restored_fittings)
		if restored_fittings != 26:
			game._finish_quit(false, 2)
			return
	if "--single-shadow-map" in options:
		if "--near-sun-shadows" not in options:
			printerr("Single shadow map comparison requires --near-sun-shadows")
			game._finish_quit(false, 2)
			return
		game.city_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	print("Directional shadow mode ", game.city_sun.directional_shadow_mode)
	var short_parking_view := "--short-parking-view" in options
	var whole_parking_view := "--whole-parking-view" in options
	if "--game-parking-view" in options:
		game.limit_parked_vehicle_view = true
		game._update_parked_render_distance()
	if short_parking_view or whole_parking_view or hide_parked_models:
		game.limit_parked_vehicle_view = false
		game._update_parked_render_distance()
	var parked_limit: bool = game.limit_parked_vehicle_view and not game.long_view_distance
	if "--parking-view-60" in options:
		if not parked_limit:
			printerr("--parking-view-60 requires the in-game parked vehicle limit.")
			quit(2)
			return
		game.parked_vehicle_view_range = 60.0
		game._update_parked_render_distance()
	if short_parking_view:
		for parked: Node3D in game.parked_cars:
			for mesh: MeshInstance3D in parked.find_children("*", "MeshInstance3D", true, false):
				mesh.visibility_range_end = 80.0
	if batch_parking_lod:
		var started := Time.get_ticks_usec()
		var original_nodes := 0
		var replacement_surfaces := 0
		for index in game.parked_cars.size():
			var parked: Node3D = game.parked_cars[index]
			if not parked.visible or parked.global_position.distance_to(Vector3(-37, 0, 37.35)) > 100:
				continue
			var cache_path := "user://benchmark-parked-batch-%d.res" % index if cache_parking_lod else ""
			var counts := preload("res://scripts/parked_vehicle_batch.gd").build(parked, cache_path)
			original_nodes += counts.x
			replacement_surfaces += counts.y
		if original_nodes == 0:
			printerr("No parked geometry was available for the LOD experiment.")
			quit(1)
			return
		print("Parking snapshot construction time (ms): ", (Time.get_ticks_usec() - started) / 1000.0)
		print("Parking snapshot nodes / surfaces: ", original_nodes, " / ", replacement_surfaces)
	var hidden_parked_parts := 0
	if hide_parked_models:
		for parked: Node3D in game.parked_cars:
			for part: GeometryInstance3D in parked.find_children("*", "GeometryInstance3D", true, false):
				if part.layers != 0:
					part.layers = 0
					hidden_parked_parts += 1
		if hidden_parked_parts == 0:
			printerr("No parked geometry was available for the render isolation test.")
			quit(1)
			return
	var parked_shadow_parts := 0
	if "--no-parked-shadows" in options:
		for parked: Node3D in game.parked_cars:
			for part: GeometryInstance3D in parked.find_children("*", "GeometryInstance3D", true, false):
				if part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
					part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					parked_shadow_parts += 1
		if parked_shadow_parts == 0:
			printerr("No parked geometry casts shadows.")
			quit(1)
			return
	var parked_shadow_meshes := {}
	var parked_shadow_near := {}
	var suppressed_parked_max := 0
	if limit_parked_shadows:
		for parked: Node3D in game.parked_cars:
			var shadows: Array[GeometryInstance3D] = []
			for part: GeometryInstance3D in parked.find_children("*", "GeometryInstance3D", true, false):
				if part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
					shadows.append(part)
			if not shadows.is_empty():
				parked_shadow_meshes[parked] = shadows
				parked_shadow_near[parked] = true
		if parked_shadow_meshes.is_empty():
			printerr("No parked geometry was available for shadow range measurement.")
			quit(1)
			return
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
	var tree_cards_changed := 0
	if short_tree_detail:
		for tree in game.find_children("StreetTree_*", "Node3D", false, false):
			var card := tree.get_node("DistantTree") as MeshInstance3D
			card.visibility_range_begin = 24.0
			tree_cards_changed += 1
	var short_cabin_view := "--short-cabin-view" in options
	var hide_traffic_models := "--hide-traffic-models" in options
	var traffic_lod := "--traffic-lod" in options
	var batch_traffic := "--batch-traffic" in options
	if "--report-traffic-geometry" in options:
		for item in game.traffic_data:
			var instances := 0
			var surfaces := 0
			var occupant_instances := 0
			var rigid_opaque_instances := 0
			var rigid_opaque_surfaces := 0
			var occupants: Node3D = item.model.get_node_or_null("TrafficOccupants")
			var moving_roots: Array[Node] = []
			if occupants:
				moving_roots.append(occupants)
			for wheel: Node3D in item.wheels:
				var steering_pivot := wheel.get_parent()
				moving_roots.append(wheel if steering_pivot == item.model else steering_pivot)
			for part: MeshInstance3D in item.model.find_children("*", "MeshInstance3D", true, false):
				if part.mesh == null or not part.is_visible_in_tree():
					continue
				instances += 1
				surfaces += part.mesh.get_surface_count()
				if occupants and occupants.is_ancestor_of(part):
					occupant_instances += 1
				if part.get_child_count() > 0 or part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON or part.visibility_range_begin > 0.0 or part.visibility_range_end > 0.0:
					continue
				if moving_roots.any(func(branch: Node) -> bool: return branch == part or branch.is_ancestor_of(part)):
					continue
				var opaque := true
				for index in part.mesh.get_surface_count():
					var material := part.get_active_material(index)
					if material is BaseMaterial3D and (material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or (material.uv1_triplanar and not material.uv1_world_triplanar) or (material.uv2_triplanar and not material.uv2_world_triplanar)) or material is ShaderMaterial:
						opaque = false
						break
				if opaque:
					rigid_opaque_instances += 1
					rigid_opaque_surfaces += part.mesh.get_surface_count()
			print("Traffic geometry | ", item.model.name, " | instances ", instances, " | surfaces ", surfaces, " | occupant instances ", occupant_instances, " | rigid opaque ", rigid_opaque_instances, " / ", rigid_opaque_surfaces)
	var wheel_rotations := {}
	var pedal_poses := {}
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
			# The cyclist pose also animates cranks, pedals and individual leg meshes.
			if item.pedals == null:
				_batch_traffic_model(item.model, item.wheels, traffic_lod)
			else:
				for leg in item.pedals.legs:
					var pedal: MeshInstance3D = leg.pedal
					pedal_poses[pedal] = pedal.position
			for wheel: Node3D in item.wheels:
				wheel_rotations[wheel] = wheel.basis
		elif traffic_lod:
			for mesh: MeshInstance3D in item.model.find_children("*", "MeshInstance3D", true, false):
				mesh.lod_bias = .25
	var depot := "--depot" in options
	var route_name := "Bakery junction drive" if bakery else "Station drive"
	var midpoint: float = -12.0 if bakery else game.STATION_DROP.x
	var display_route := "--display-route" in options
	var display_masks := PackedInt32Array()
	var repeat_minibus := "--repeat-minibus" in options
	var minibus_layers := {}
	if repeat_minibus and (not display_route or "--full-displays" in options):
		printerr("--repeat-minibus needs the limited --display-route")
		quit(2)
		return
	var display_models: Array = game.parked_displays.duplicate()
	var full_displays := "--full-displays" in options
	if full_displays:
		if not display_route or not parked_limit:
			printerr("--full-displays requires --display-route with a parking limit")
			quit(2)
			return
		var shadow_limit: bool = game.limit_parked_vehicle_shadows
		game.limit_parked_vehicle_view = false
		game.limit_parked_vehicle_shadows = false
		game._update_parked_render_distance()
		game._update_parked_shadow_distance()
		game.parked_displays.clear()
		game.limit_parked_vehicle_view = true
		game.limit_parked_vehicle_shadows = shadow_limit
		game._update_parked_render_distance()
		game._update_parked_shadow_distance()
	if display_route:
		route_name = "Police yard approach"
		midpoint = -95.0
	var lane_z := 2.35
	if "--west-clinic" in options:
		route_name = "West clinic approach"
		midpoint = -475.0
	elif "--clinic-east" in options:
		route_name = "Clinic road eastern apartments"
		midpoint = -392.0
	if depot:
		route_name = "Motor pool drive"
		midpoint = -34.5
		lane_z = 37.35
	if "--warehouse" in options:
		route_name = "Warehouse frontage drive"
		# Begin twelve metres west of the centre, on the eastbound avenue lane.
		midpoint = game.warehouse.position.x + 12.0
		lane_z = 37.35
	if "--shopping-center" in options:
		route_name = "Shopping centre avenue drive"
		if shopping_side or "--shopping-panels" in options:
			var boxes: Array[Node] = game.shopping_center.find_children("Shopping panel occluder*", "OccluderInstance3D", false, false)
			var expected_panels := 5 if "--shopping-panels" in options else 0
			if not root.use_occlusion_culling or boxes.size() != expected_panels:
				printerr("Unexpected shopping centre occlusion configuration.")
				game._finish_quit(false, 2)
				return
			print("Shopping coverage ", not boxes.is_empty())
		midpoint = game.shopping_center.position.x
		# The road lane lies outside the tram median on this avenue.
		lane_z = game.tram.NORTH + game.tram.LANE_OFFSET
	if "--construction-site" in options:
		route_name = "Construction site avenue drive"
		midpoint = game.construction_site.position.x
		lane_z = game.tram.SOUTH + game.tram.LANE_OFFSET
	if "--canal-bridge" in options:
		route_name = "Canal bridge drive"
		midpoint = 68.0
		game.boat_wakes.clear()
		game.wave_time = 8.0
		game.ferry_delay = 0.0
		for i in 480:
			game._update_moorings(1.0 / 60.0)
		assert(game.boat_wakes.packets.size() >= 10)
	if museum:
		route_name = "Space Museum approach"
		midpoint = game.WESTMOST_STREET_X + 64.0
		lane_z = -50.35
		var walls: Array[Node] = game.get_node("Rymdhamnen").find_children("Building occluder*", "OccluderInstance3D", true, false)
		if not root.use_occlusion_culling or walls.size() != 13:
			printerr("Museum drive requires --drive and active building occlusion.")
			game._finish_quit(false, 2)
			return
		for wall in walls:
			wall.visible = "--no-hangar-walls" not in options
		print("Hangar coverage ", walls[0].visible)
	if arcade:
		route_name = "Glasgården approach"
		# Drive starts 24 m before the nominal midpoint. Start 18 m east of the entrance.
		midpoint = game.GLASGARDEN_ORIGIN.x + 42.0
		lane_z = game.tram.SOUTH - game.tram.LANE_OFFSET
		var panels := (game.get_node("Glasgarden") as Node3D).find_children("Building occluder*", "OccluderInstance3D", true, false)
		if not root.use_occlusion_culling or panels.size() != 6:
			printerr("Arcade approach requires all six building occluders.")
			game._finish_quit(false, 2)
			return
		for panel: OccluderInstance3D in panels:
			panel.visible = "--no-arcade-panels" not in options
		print("Arcade coverage ", panels[0].visible)
	var heading := PI / 2 if museum or arcade else -PI / 2
	game.ambulance.rotation.y = heading
	var times := PackedFloat64Array()
	var route_positions := PackedVector2Array()
	var route_camera_path: Array[Transform3D] = []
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
	var phase_rows: Array[Dictionary] = []
	var phase_names := {}
	var nested_names := {}
	var probe := RouteProbe.new() if "--update-phases" in options else null
	game.update_phase_probe = probe
	var simulation_times := PackedFloat64Array()
	var measure_engine_times := "--engine-times" in options
	var engine_samples := PackedVector4Array()
	var render_setup_samples := PackedFloat64Array()
	var prior_readback_samples := PackedFloat64Array()
	var prior_readback_ms := 0.0
	var preparation_samples := PackedFloat64Array()
	var frame_wait_samples := PackedFloat64Array()
	var latest_draw_span_ms := [0.0]
	if measure_engine_times:
		var draw_start_usec := [0]
		RenderingServer.frame_pre_draw.connect(func():
			if scheduler: scheduler.begin()
			draw_start_usec[0] = Time.get_ticks_usec())
		RenderingServer.frame_post_draw.connect(func():
			latest_draw_span_ms[0] = (Time.get_ticks_usec() - draw_start_usec[0]) / 1000.0
			if scheduler: scheduler.finish())
	var measure_render_times := "--render-times" in options
	var viewport_rid := root.get_viewport_rid()
	var render_samples := preload("res://scripts/render_time_samples.gd").new()
	var pipeline_samples: Array[PackedStringArray] = []
	if measure_render_times:
		render_samples.begin(viewport_rid)
	var warmup_frames := mini(60, ceili(sample_frames * .25))
	var sky_transition := "--sky-transition" in options
	var sky: Sky = game.city_env.sky
	var quality_sky := "--quality-sky" in options
	var trace_frames := "--trace-route-frames" in options
	var warm_route := "--warm-route" in options
	if "--warm-equipment" in options:
		var warm_start := Time.get_ticks_usec()
		preload("res://scripts/equipment_warmup.gd").schedule(root, game)
		var scheduled := Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		var drawn := Time.get_ticks_usec()
		print("Equipment warmup | setup %.3f ms | wait for post-draw %.3f ms | total %.3f ms" % [
			(scheduled - warm_start) / 1000.0, (drawn - scheduled) / 1000.0, (drawn - warm_start) / 1000.0])
	if warm_route:
		var warmup_start := Time.get_ticks_usec()
		var slowest_warmup_ms := 0.0
		var slowest_warmup_frame := 0
		game.day_phase = phase
		game._update_daylight(0)
		# Visit every sampled camera position without advancing gameplay.
		var warm_sunset := sunset and "--warm-sunset" in options
		for frame in range(sample_frames + 1):
			var warmup_frame_start := Time.get_ticks_usec()
			if warm_sunset:
				game.day_phase = lerpf(phase, .34, float(frame) / sample_frames)
				game._update_daylight(0)
			var x := midpoint - 24.0 + frame * (48.0 / sample_frames)
			game.ambulance.position = Vector3(x, game._surface_height(x, lane_z), lane_z)
			game._update_camera(0, true)
			if shopping_side:
				_track_shopfront(game)
			if game.limit_parked_vehicle_shadows:
				game._update_parked_shadow_distance()
			if limit_parked_shadows:
				_update_parked_shadow_range(game.camera.global_position, parked_shadow_meshes, parked_shadow_near)
			await process_frame
			await RenderingServer.frame_post_draw
			var warmup_ms := (Time.get_ticks_usec() - warmup_frame_start) / 1000.0
			if warmup_ms > slowest_warmup_ms:
				slowest_warmup_ms = warmup_ms
				slowest_warmup_frame = frame
		print("Warmed %d route views | sunset %s | total %.2f ms | slowest %.2f ms at step %d" % [
			sample_frames + 1, str(warm_sunset), (Time.get_ticks_usec() - warmup_start) / 1000.0,
			slowest_warmup_ms, slowest_warmup_frame])
	root.grab_focus()
	await process_frame
	var focused_samples := PackedByteArray()
	var alert_samples := PackedByteArray()
	var depth_prepass_configured := bool(ProjectSettings.get_setting("rendering/driver/depth_prepass/enable", true))
	print("Depth prepass configured: ", depth_prepass_configured, " | player lights: ", game.lights_on, " | player siren: ", game.sound_on and not game._siren_path(game.vehicle_index).is_empty())
	var graphics_samples := PackedVector4Array()
	var darkness_samples := PackedFloat32Array()
	var drive_start := Vector2.ZERO
	root.focus_exited.connect(func() -> void: focus_lost_in_interval = true)
	# Compositors may suspend rendering while process_frame keeps running.
	# In that case even nonzero geometry counters can be from the last draw.
	var completed_draws := [0]
	RenderingServer.frame_post_draw.connect(func(): completed_draws[0] += 1)
	var previous_draw_count := 0
	var focused_at_previous_sample := root.has_focus()
	print("Route clock | begin_unix_usec ", int(Time.get_unix_time_from_system() * 1000000.0))
	print("Starting route | display: ", DisplayServer.get_name(), " | refresh: ",
		DisplayServer.screen_get_refresh_rate(root.current_screen), " Hz | VSync mode: ",
		DisplayServer.window_get_vsync_mode(), " | window focused: ", focused_at_previous_sample)
	for frame in range(-warmup_frames, sample_frames + 1):
		var preparation_start := Time.get_ticks_usec()
		if trace_frames:
			print("Route frame | ", frame)
		# A compositor focus change may pause the game while this script owns the clock.
		if game.paused:
			game._toggle_pause()
		game.day_phase = lerpf(phase, .34, clampf(float(frame) / sample_frames, 0.0, 1.0)) if sunset else phase
		var x := midpoint - 24.0 + maxf(frame, 0) * (48.0 / sample_frames)
		if not drive or frame <= 0:
			game.ambulance.position = Vector3(x, game._surface_height(x, lane_z), lane_z)
			if drive:
				game.ambulance.rotation.y = heading
				game.speed = 7.0
		if drive:
			game.mouse_gas = true
			game.mouse_steering = 0.0
			if frame >= 1 and frame < 30:
				game.mouse_steering = .12
			elif frame >= 30 and frame < 59:
				game.mouse_steering = -.12
		if update_scheduler and frame > 0:
			update_scheduler.begin()
		var simulation_start := Time.get_ticks_usec()
		game._process(1.0 / 60.0)
		if frame > 0:
			simulation_times.append((Time.get_ticks_usec() - simulation_start) / 1000.0)
			if display_route:
				var mask := 0
				for index in display_models.size():
					if game.culled_parked_layers.has(display_models[index]):
						mask |= 1 << index
				display_masks.append(mask)
				if repeat_minibus and mask == 4 and minibus_layers.is_empty():
					minibus_layers = game.culled_parked_layers[display_models[2]].duplicate()
			if update_scheduler:
				update_scheduler.finish()
				update_rows.append(update_scheduler.latest)
			if probe:
				phase_rows.append(probe.durations.duplicate())
				phase_rows.back().merge(probe.nested_times)
				for key in probe.nested_times:
					nested_names[key] = true
				for label in probe.durations:
					phase_names[label] = true
		if exclude_radio:
			assert(not game.radio_enabled and game.radio.stream == null, "Radio state changed during controlled benchmark")
		if drive and frame == 0:
			drive_start = Vector2(game.ambulance.position.x, game.ambulance.position.z)
		if quality_sky:
			# The game's callback restores incremental mode after a day/night jump.
			sky.process_mode = Sky.PROCESS_MODE_QUALITY
		if sky_transition and frame >= 0 and frame % 6 == 0:
			sky.sky_material.set_shader_parameter("overcast", lerpf(.55, 1.0, float(frame) / sample_frames))
		for item in game.traffic_data:
			traffic_trajectory.append(item.actor.position)
		game._update_camera(0,true)
		if shopping_side:
			_track_shopfront(game)
		if (arcade or shopping_side) and frame > 0:
			route_camera_path.append(game.camera.global_transform)
		if limit_parked_shadows:
			var suppressed := _update_parked_shadow_range(game.camera.global_position, parked_shadow_meshes, parked_shadow_near)
			suppressed_parked_max = maxi(suppressed_parked_max, suppressed)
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

		var preparation_end := Time.get_ticks_usec()
		await process_frame
		var now := Time.get_ticks_usec()
		var draw_count: int = completed_draws[0]
		if frame > 0 and draw_count - previous_draw_count != 1:
			printerr("Benchmark rejected at step %d: expected one completed draw, got %d." % [
				frame, draw_count - previous_draw_count])
			game._finish_quit(false, 2)
			return
		previous_draw_count = draw_count
		var focused_now := root.has_focus()
		if frame > 0:
			times.append((now-previous)/1000.0)
			focused_samples.append(int(focused_at_previous_sample and focused_now and not focus_lost_in_interval))
			alert_samples.append(int(game.lights_on) | (int(game.sound_on and not game._siren_path(game.vehicle_index).is_empty()) << 1))
			if measure_engine_times:
				preparation_samples.append((preparation_end - preparation_start) / 1000.0)
				frame_wait_samples.append((now - preparation_end) / 1000.0)
				prior_readback_samples.append(prior_readback_ms)
				engine_samples.append(Vector4(
					Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
					Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
					Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS) * 1000.0,
					latest_draw_span_ms[0]))
				if scheduler: scheduler_rows.append(scheduler.latest)
				render_setup_samples.append(RenderingServer.get_frame_setup_time_cpu())
			if not csv_path.is_empty():
				var sun_range: float = game.city_sun.directional_shadow_max_distance if game.city_sun.shadow_enabled else 0.0
				graphics_samples.append(Vector4(root.scaling_3d_scale, game.camera.far, sun_range, root.mesh_lod_threshold))
				darkness_samples.append(game.last_night)
			if measure_render_times:
				render_samples.sample()
				if not csv_path.is_empty():
					pipeline_samples.append(PackedStringArray([
						str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE)),
						str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW)),
						str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION)),
						str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS)),
						str(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH)),
					]))
			if drive:
				route_positions.append(Vector2(game.ambulance.position.x, game.ambulance.position.z))
			elif not csv_path.is_empty():
				route_positions.append(Vector2(x, lane_z))
			draw_calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			primitives.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if facade_check and frame > 0 and frame in [roundi(sample_frames * .25), roundi(sample_frames * .5), sample_frames]:
			var valid_facades: bool = await facade_check.check(game, frame)
			if not valid_facades or frame == sample_frames:
				game._finish_quit(false, 0 if valid_facades else 1)
				return
			await process_frame
			previous_draw_count = completed_draws[0]
		if "--parking-breakdown" in options and frame > 0 and frame in [roundi(sample_frames * .25), roundi(sample_frames * .6), sample_frames]:
			var valid_parking := await _parking_breakdown(game, frame)
			if valid_parking and frame == sample_frames and "--parking-controls" in options:
				valid_parking = await _parking_controls(game, frame)
			if valid_parking and frame == sample_frames and "--pickup-cells" in options:
				valid_parking = await _pickup_cells(game)
			if not valid_parking or frame == sample_frames:
				game._finish_quit(false, 0 if valid_parking else 1)
				return
			await process_frame
			previous_draw_count = completed_draws[0]
		if repeat_minibus and frame > 0 and not minibus_layers.is_empty() and display_masks[-1] == 0:
			print("FIRST_REVEAL ",frame," ",times[-1]," ms ",minibus_layers.size()," parts")
			var passed := await _repeat_minibus(minibus_layers)
			game._finish_quit(false, 0 if passed else 1)
			return
		if "--draw-breakdown" in options and frame == maxi(1, floori(sample_frames * 0.25)):
			print("DRAW_POSITION ", frame, " ", game.ambulance.position)
			var ok := await _draw_breakdown(game)
			game._finish_quit(false, 0 if ok else 1)
			return
		prior_readback_ms = (Time.get_ticks_usec() - now) / 1000.0
		previous = now
		focused_at_previous_sample = focused_now
		focus_lost_in_interval = false
	if repeat_minibus:
		printerr("No minibus transition on this route")
		game._finish_quit(false, 1)
		return
	print("Route clock | end_unix_usec ", int(Time.get_unix_time_from_system() * 1000000.0))
	_print_host_pressure("after_route")
	if measure_render_times and not render_samples.finish(times.size()):
		printerr("Incomplete viewport timer samples")
		quit(1)
		return
	var render_cpu_times := render_samples.cpu
	var render_gpu_times := render_samples.gpu
	if drive:
		game.mouse_gas = false
		game.mouse_steering = 0.0
		if route_positions[-1].is_equal_approx(drive_start):
			printerr("The player vehicle did not travel during the driving benchmark.")
			quit(1)
			return
		var drive_progress := route_positions[-1].distance_to(drive_start)
		print("Player displacement: %.3f m" % drive_progress)
		if drive_progress < min_drive_progress:
			printerr("Benchmark rejected: player displacement %.3f m is below %.3f m." % [drive_progress, min_drive_progress])
			quit(1)
			return
		print("Player path checksum: ", hash(route_positions), " | finish: ", route_positions[-1])
		if arcade or shopping_side:
			print("Arcade camera checksum: " if arcade else "Shopping camera checksum: ", hash(route_camera_path), " | poses: ", route_camera_path.size())
	var actual_rain: bool = game.weather.rain_particles.emitting
	if root.size != requested_size:
		printerr("Benchmark resolution changed: requested ", requested_size, ", got ", root.size)
		quit(1)
		return
	var expected_dark := sunset or not daylight or dry_night or dry_dusk
	if game.traffic_data.is_empty() or actual_rain == daylight or (game.last_night >= .5) != expected_dark:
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
	var moving_pedals := 0
	for pedal: MeshInstance3D in pedal_poses:
		if pedal.is_visible_in_tree() and not pedal.position.is_equal_approx(pedal_poses[pedal]):
			moving_pedals += 1
	if not pedal_poses.is_empty() and moving_pedals == 0:
		printerr("Cyclist pedals did not remain visible and moving in the traffic merge benchmark.")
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
	if display_route:
		print("Display approach masks ", display_masks[0], " -> ", display_masks[-1])
		if display_models.size() != 3 or display_masks[0] != (0 if full_displays else 7) or display_masks[-1] != 0:
			printerr("Unexpected police display visibility at the route endpoints.")
			game._finish_quit(false, 1)
			return
	if not csv_path.is_empty():
		var csv := FileAccess.open(csv_path, FileAccess.WRITE)
		if csv == null:
			printerr("Could not open frame CSV: ", csv_path, " (", error_string(FileAccess.get_open_error()), ")")
			quit(1)
			return
		var columns := PackedStringArray(["frame", "world_x", "world_z", "frame_ms", "draw_calls", "primitives", "game_update_ms"])
		if measure_render_times:
			columns.append_array(["viewport_render_cpu_ms", "viewport_render_gpu_ms",
				"pipelines_surface_total", "pipelines_draw_total", "pipelines_specialization_total",
				"pipelines_canvas_total", "pipelines_mesh_total"])
		if measure_engine_times:
			columns.append_array(["engine_process_snapshot_ms", "engine_physics_snapshot_ms", "engine_navigation_snapshot_ms", "render_server_span_ms", "render_setup_cpu_ms", "prior_sample_readback_ms", "harness_preparation_ms", "process_frame_wait_ms"])
		columns.append_array(["window_focused", "scale_3d", "view_range_m", "sun_shadow_range_m", "mesh_lod_threshold_px", "darkness", "building_occlusion_enabled", "depth_prepass_configured", "player_warning_lights", "player_siren_enabled"])
		if scheduler: columns.append_array(scheduler.COLUMNS)
		if update_scheduler:
			for column in update_scheduler.COLUMNS:
				columns.append(column.replace("draw_", "update_"))
		for label in phase_names:
			columns.append("phase_%s_ms" % label)
		for key in nested_names:
			columns.append(key)
		if display_route: columns.append("hidden_police_display_mask")
		csv.store_csv_line(columns)
		for i in times.size():
			var position := route_positions[i]
			var row := PackedStringArray([str(i + 1), "%.3f" % position.x, "%.3f" % position.y,
				"%.3f" % times[i], str(draw_calls[i]), str(primitives[i]), "%.3f" % simulation_times[i]])
			if measure_render_times:
				row.append_array(["%.3f" % render_cpu_times[i], "%.3f" % render_gpu_times[i]])
				row.append_array(pipeline_samples[i])
			if measure_engine_times:
				var engine := engine_samples[i]
				row.append_array(["%.3f" % engine.x, "%.3f" % engine.y, "%.3f" % engine.z, "%.3f" % engine.w, "%.3f" % render_setup_samples[i], "%.3f" % prior_readback_samples[i], "%.3f" % preparation_samples[i], "%.3f" % frame_wait_samples[i]])
			var graphics := graphics_samples[i]
			row.append_array([str(focused_samples[i]), "%.3f" % graphics.x, "%.1f" % graphics.y, "%.1f" % graphics.z, "%.2f" % graphics.w, "%.4f" % darkness_samples[i], str(int(root.use_occlusion_culling)), str(int(depth_prepass_configured)), str(alert_samples[i] & 1), str((alert_samples[i] >> 1) & 1)])
			if scheduler: row.append_array(scheduler_rows[i])
			if update_scheduler: row.append_array(update_rows[i])
			for label in phase_names:
				row.append("%.3f" % phase_rows[i][label] if phase_rows[i].has(label) else "")
			for key in nested_names:
				row.append("%.3f" % phase_rows[i].get(key, 0.0))
			if display_route: row.append(str(display_masks[i]))
			csv.store_csv_line(row)
		csv.flush()
		if csv.get_error() != OK:
			printerr("Could not finish writing frame CSV: ", csv_path)
			quit(1)
			return
		print("Frame CSV: ", csv_path)
	if not image_path.is_empty():
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(image_path) != OK:
			printerr("Could not save final frame image")
			quit(1)
			return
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
	var unfocused_count := focused_samples.count(0)
	print("Unfocused frames: ", unfocused_count, "/", times.size())
	var effective_sun_shadow_range: float = game.city_sun.directional_shadow_max_distance if game.city_sun.shadow_enabled else 0.0
	print(route_name, " | ", RenderingServer.get_video_adapter_name(), " | ", root.size,
		" | ", "dry sunset" if sunset else "dry midnight with warning lights" if dry_night and warning_lights else "dry midnight" if dry_night else "dry dusk with warning lights" if dry_dusk and warning_lights else "dry dusk" if dry_dusk else "dry daylight" if daylight else "evening rain", " | camera range ", game.camera.far, " m | lamp beams ", lamp_beams, " | lamp shadows ", lamp_shadows, " | sun shadows ", game.city_sun.shadow_enabled,
		" | traffic beams ", traffic_beams, " (", traffic_beam_count, " lights) | sun shadow range ", effective_sun_shadow_range, " m | 3D scale ", root.scaling_3d_scale, " | 3D MSAA mode ", root.msaa_3d,
		" | sky reflections ", "128 px" if game.city_env.sky.radiance_size == Sky.RADIANCE_SIZE_128 else "256 px",
		" | traffic ", game.traffic_data.size(), " | moved ", moved_vehicles,
		" | models visible ", not hide_traffic_models, " | short cabin view ", short_cabin_view, " | parked vehicle limit ", parked_limit, " | short parking view ", short_parking_view, " | whole parking view ", whole_parking_view, " | earlier traffic LOD ", traffic_lod, " | batched traffic ", batch_traffic, " | rotating wheels ", rotating_wheels, " | frames ", times.size(),
		" | median %.2f ms | p95 %.2f ms | p99 %.2f ms | max %.2f ms" % [
			(times[median_low]+times[median_high])*.5, times[ceili(times.size() * .95) - 1],
			times[ceili(times.size() * .99) - 1], times[-1]])
	print("Viewport mesh LOD threshold: ", root.mesh_lod_threshold, " px")
	print("Player geometry instances excluded: ", hidden_player_parts)
	print("Parked geometry instances excluded: ", hidden_parked_parts)
	print("Parked geometry instances with shadows suppressed: ", parked_shadow_parts)
	print("Game parked shadow limit: ", game.limit_parked_vehicle_shadows)
	if limit_parked_shadows:
		print("Maximum parked vehicles beyond shadow range: ", suppressed_parked_max, " / ", parked_shadow_meshes.size())
	print("Building occluders: ", occluder_count, " | viewport enabled: ", root.use_occlusion_culling)
	if parked_limit:
		print("Parked vehicle visibility range: ", game.parked_vehicle_view_range, " m")
	print("Traffic positions checksum (start / finish): ", hash(PackedVector3Array(start_positions)), " / ", traffic_checksum)
	print("Traffic trajectory checksum: ", trajectory_checksum)
	if not pedal_poses.is_empty():
		print("Visible moving cyclist pedals: ", moving_pedals)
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
		print("Trees with adjusted detail distance: ", tree_cards_changed)
	print("Rain particles capacity: ", game.weather.rain_particles.amount, " | visible: ", game.weather.rain_particles.visible)
	print("Sky processing: ", sky.process_mode, " | changing reflection uniforms: ", sky_transition)
	if "--near-lamp-shadows" in options:
		print("Streetlamp shadow cutoff: 12 m")
	var rejected := false
	if forced_sun_range >= 0.0 and not is_equal_approx(effective_sun_shadow_range, forced_sun_range):
		printerr("Benchmark rejected: requested ", forced_sun_range,
			" m solar shadows, measured ", effective_sun_shadow_range, " m.")
		rejected = true
	if "--require-focus" in options and unfocused_count > 0:
		printerr("Benchmark rejected: ", unfocused_count, " sample(s) lost window focus.")
		rejected = true
	if times[-1] > max_frame_ms:
		printerr("Benchmark rejected: slowest frame %.3f ms exceeded %.3f ms." % [times[-1], max_frame_ms])
		rejected = true
	game._finish_quit(false, int(rejected))

func _update_parked_shadow_range(camera_position: Vector3, caster_meshes: Dictionary, in_range: Dictionary) -> int:
	var suppressed := 0
	for parked: Node3D in caster_meshes:
		var nearby := parked.global_position.distance_squared_to(camera_position) <= 24.0 * 24.0
		if not nearby:
			suppressed += 1
		if in_range[parked] == nearby:
			continue
		var setting := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if nearby else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for mesh: GeometryInstance3D in caster_meshes[parked]:
			mesh.cast_shadow = setting
		in_range[parked] = nearby
	return suppressed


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
		if part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON or part.visibility_range_begin > 0.0 or part.visibility_range_end > 0.0:
			continue
		if moving_roots.any(func(branch: Node) -> bool: return branch == part or branch.is_ancestor_of(part)):
			continue
		var transform := world_to_model * part.global_transform
		var indices := range(part.mesh.get_surface_count())
		if part.mesh is ArrayMesh and indices.any(func(index: int) -> bool:
				return part.mesh.surface_get_primitive_type(index) != Mesh.PRIMITIVE_TRIANGLES):
			continue
		# Preserve depth sorting and textures evaluated in each part's local space.
		if indices.any(func(index: int) -> bool:
				var material := part.get_active_material(index)
				if material is BaseMaterial3D:
					return material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
						or (material.uv1_triplanar and not material.uv1_world_triplanar) \
						or (material.uv2_triplanar and not material.uv2_world_triplanar)
				return material is ShaderMaterial):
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
	if surfaces.is_empty():
		return
	var merged: ArrayMesh
	if generate_lods:
		var imported := ImporterMesh.new()
		# Build the LOD source from CPU arrays without uploading a second
		# complete copy of the merged mesh to the renderer.
		for material in surfaces:
			var builder: SurfaceTool = surfaces[material]
			imported.add_surface(Mesh.PRIMITIVE_TRIANGLES, builder.commit_to_arrays(), [], {}, material)
		imported.generate_lods(60.0, 25.0, [])
		merged = imported.get_mesh()
	else:
		merged = ArrayMesh.new()
		for builder: SurfaceTool in surfaces.values():
			builder.commit(merged)
	var replica := MeshInstance3D.new()
	if generate_lods:
		replica.lod_bias = .25
	replica.mesh = merged
	model.add_child(replica)
	for part in originals:
		part.hide()


# This snapshot is only used on a route with no parked-vehicle interactions.


func _isolate_hidden_driver_poses(game) -> int:
	# Benchmark-only: leave the visibility-selector's named nodes in place, while
	# removing ancestor motion from unused pose geometry. Keep every cached pose
	# hidden in the same scene/world so this isolates propagation, not allocation.
	var cache := Node3D.new()
	cache.name = "Benchmark stationary hidden driver poses"
	game.add_child(cache)
	cache.hide()
	var count := 0
	for pose in game.road_driver.get_children():
		if not pose is Node3D or not "legs" in str(pose.name).to_lower() or pose.visible:
			continue
		var placeholder := Node3D.new()
		placeholder.name = pose.name
		placeholder.transform = pose.transform
		placeholder.hide()
		game.road_driver.remove_child(pose)
		game.road_driver.add_child(placeholder)
		cache.add_child(pose)
		count += 1
	return count

func _print_host_pressure(stage: String) -> void:
	preload("res://tools/host_pressure.gd").report(stage)

# Measure the visible and shadow contribution together. Removing geometry can
# expose other objects, so the resulting deltas are not additive.
func _repeat_minibus(layers: Dictionary) -> bool:
	paused = true
	var shown := await _cell_counts()
	var hidden := Vector2i.ZERO
	for cycle in 12:
		for visible_now in [false, true]:
			await RenderingServer.frame_post_draw
			var start := Time.get_ticks_usec()
			for part in layers:
				part.layers = layers[part] if visible_now else 0
			var write_us := Time.get_ticks_usec() - start
			var intervals := PackedInt64Array()
			for i in 6:
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec()
				intervals.append(now - start)
				start = now
				if not root.has_focus():
					return false
			var counts := Vector2i(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			if cycle == 0 and not visible_now:
				hidden = counts
			print("REPLAY ",cycle," ",int(visible_now)," ",write_us," ",counts.x," ",intervals)
			if counts != (shown if visible_now else hidden) or hidden.x >= shown.x:
				return false
	_print_host_pressure("after_replay")
	return true

func _display_breakdown(game: Node) -> bool:
	var baseline := await _cell_counts()
	if baseline.x <= 0 or game.parked_displays.size() != 3:
		return false
	var all_layers := {}
	for vehicle in game.parked_displays:
		if not game.culled_parked_layers.has(vehicle):
			printerr("Expected distant display at frame 45: ", vehicle.name)
			return false
		all_layers.merge(game.culled_parked_layers[vehicle])
	var original_counts := Vector2i.ZERO
	for vehicle in game.parked_displays + [null]:
		var layers: Dictionary = all_layers if vehicle == null else game.culled_parked_layers[vehicle]
		var label: String = "all" if vehicle == null else vehicle.name
		for part in layers:
			part.layers = layers[part]
		var original := await _cell_counts()
		if vehicle == null:
			original_counts = original
			root.get_texture().get_image().save_png("user://display-original.png")
		for part in layers:
			part.layers = 0
		var restored := await _cell_counts()
		print("DISPLAY ",label," limited ",baseline," original ",original," restored ",restored," delta ",original-baseline)
		if restored != baseline or original.x <= 0:
			return false
	root.get_texture().get_image().save_png("user://display-limited.png")
	if "--display-times" in OS.get_cmdline_user_args():
		return await _display_times(all_layers, baseline, original_counts)
	return true

func _display_times(layers: Dictionary, limited_counts: Vector2i, original_counts: Vector2i) -> bool:
	# Leave readbacks and visibility transitions outside each timed interval.
	for limited in [false, true, true, false, true, false, false, true]:
		for part in layers:
			part.layers = 0 if limited else layers[part]
		var expected := limited_counts if limited else original_counts
		if await _cell_counts() != expected:
			return false
		var samples := PackedInt64Array()
		var start := Time.get_ticks_usec()
		for i in 48:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			samples.append(now - start)
			start = now
			if not root.has_focus() or RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME) != expected.x:
				return false
		print("DISPLAY_TIMES ", int(limited), " ", samples)
	_print_host_pressure("after_display_times")
	return true

func _draw_breakdown(game: Node) -> bool:
	paused = true
	for i in 4:
		await process_frame
	if "--display-detail" in OS.get_cmdline_user_args():
		return await _display_breakdown(game)
	var owners := {game.ambulance: "player", game.tram: "tram"}
	for index in game.parked_cars.size():
		var car: Node = game.parked_cars[index]
		owners[car] = "parked/%d/%s" % [index, game.VEHICLE_NAMES_ALL[index]] if "--parked-detail" in OS.get_cmdline_user_args() else "parked"
	for vehicle in game.traffic_data:
		owners[vehicle.actor] = "traffic"
	for person in game.walker_data:
		owners[person.actor] = "people"
	var groups := {}
	var layers := {}
	var imports := "--import-detail" in OS.get_cmdline_user_args()
	var detail := "--draw-detail" in OS.get_cmdline_user_args()
	for part: GeometryInstance3D in game.find_children("*", "GeometryInstance3D", true, false):
		# Changing a CPU emitter's layer can discard its existing particles.
		# Leave these emitters untouched so restoration compares the same scene.
		if part is CPUParticles3D:
			continue
		if not part.is_visible_in_tree() or not part.layers:
			continue
		var owner: Node = part
		var category := "world"
		while owner != game and owner != null:
			if owners.has(owner):
				category = owners[owner]
				break
			if owner.scene_file_path.ends_with(".glb"):
				category = owner.scene_file_path if imports else "imported"
			owner = owner.get_parent()
		if part is Label3D:
			category = "labels"
		elif detail and category in ["world", "player"]:
			var kind := part.get_class()
			if part is MeshInstance3D and part.mesh:
				kind = part.mesh.get_class()
			category += "/" + kind
		if imports and not category.ends_with(".glb"):
			continue
		if not groups.has(category):
			groups[category] = []
		groups[category].append(part)
		layers[part] = part.layers
	if detail and "--box-inventory" in OS.get_cmdline_user_args():
		_print_box_inventory(game, groups.get("world/BoxMesh", []))
	var valid := not groups.is_empty()
	for category in groups:
		var counts: Array[Vector2i] = []
		for removed in [false, true, false]:
			for part: GeometryInstance3D in groups[category]:
				part.layers = 0 if removed else layers[part]
			# Occlusion results can still reflect the previous layer mask after four draws.
			var previous := Vector2i(-1, -1)
			var stable := 0
			for i in 12:
				await process_frame
				await RenderingServer.frame_post_draw
				valid = valid and root.has_focus()
				var current := Vector2i(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
				stable = stable + 1 if current == previous else 1
				previous = current
				if i >= 4 and stable >= 3 and (counts.size() < 2 or current == counts[0]):
					break
			valid = valid and stable >= 3
			counts.append(previous)
		print("DRAW_GROUP ", category, " before/hidden/restored ", counts, " delta ", counts[0] - counts[1])
		valid = valid and counts[0].x > 0 and counts[0] == counts[2]
	paused = false
	return valid

func _print_box_inventory(game: Node, parts: Array) -> void:
	var frustum: Array[Plane] = game.camera.get_frustum()
	var buckets := {}
	for part: MeshInstance3D in parts:
		var bounds := part.global_transform * part.get_aabb()
		if not game._traffic_in_view(frustum, bounds.get_center(), bounds.size.length() * 0.5):
			continue
		var cell := Vector3i((part.global_position / 24.0).floor())
		var key := [part.get_parent(), part.get_active_material(0), part.mesh.size,
			part.layers, part.cast_shadow, part.visibility_range_begin, part.visibility_range_end, cell]
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(part)
	var ranked := buckets.keys()
	ranked.sort_custom(func(a, b): return buckets[a].size() > buckets[b].size())
	for key in ranked.slice(0, 30):
		var first: MeshInstance3D = buckets[key][0]
		print("BOX_BUCKET ", buckets[key].size(), " ", game.get_path_to(first),
			" size ", key[2], " position ", first.global_position, " finish ",
			key[1].albedo_color if key[1] is StandardMaterial3D else "custom")

# Only change the representation of one car while the route clock is frozen.
func _parking_breakdown(game: Node, frame: int) -> bool:
	var records: Array = game.parked_geometry_lod.records
	if records.is_empty():
		printerr("Parking breakdown requires --experimental-parked-batching")
		return false
	paused = true
	var valid := true
	# Allow occlusion history and staggered updates to settle before the control.
	for i in 12:
		await process_frame
		await RenderingServer.frame_post_draw
		valid = valid and root.has_focus()
	var measured := 0
	for record: Dictionary in records:
		if not record.far or not record.batch.is_visible_in_tree() or record.batch.layers == 0:
			continue
		measured += 1
		var samples: Array[Vector2i] = []
		for grouped in [true, false, true]:
			record.batch.visible = grouped
			for part: MeshInstance3D in record.originals:
				part.visible = not grouped
			for i in 4:
				await process_frame
				await RenderingServer.frame_post_draw
				valid = valid and root.has_focus()
			samples.append(Vector2i(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)))
		var index: int = game.parked_cars.find(record.car)
		print("PARK_GROUP ", frame, " ", index, " ", game.VEHICLE_NAMES_ALL[index], " grouped/original/restored ", samples, " delta ", samples[0] - samples[1])
		valid = valid and samples[0].x > 0 and samples[0] == samples[2]
	paused = false
	return valid and measured > 0

# Change only the seven candidate meshes and their sources, never the rest of the city.
func _parking_controls(game: Node, frame: int) -> bool:
	var original := {}
	for record: Dictionary in game.parked_geometry_lod.records:
		for part: MeshInstance3D in record.originals + [record.batch]:
			original[part] = [part.ignore_occlusion_culling, part.lod_bias]
	var valid := true
	for mode in ["ignore_occlusion", "full_detail", "both", "restored"]:
		print("PARK_CONTROL ", mode)
		for part: MeshInstance3D in original:
			part.ignore_occlusion_culling = mode in ["ignore_occlusion", "both"] or original[part][0]
			part.lod_bias = 128.0 if mode in ["full_detail", "both"] else original[part][1]
		var settled := await _parking_breakdown(game, frame)
		valid = valid and settled
	return valid

func _cell_counts() -> Vector2i:
	for i in 6:
		await process_frame
		await RenderingServer.frame_post_draw
		if not root.has_focus():
			return Vector2i.ZERO
	return Vector2i(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))

func _pickup_cells(game: Node) -> bool:
	var car: Node3D = game.parked_cars[game.DAM_PICKUP]
	for record: Dictionary in game.parked_geometry_lod.records:
		if record.car != car or not record.batch.is_visible_in_tree() or record.batch.layers == 0:
			continue
		paused = true
		var grouped := await _cell_counts()
		record.batch.hide()
		for part: MeshInstance3D in record.originals:
			part.show()
		var control := await _cell_counts()
		var valid := grouped.x > 0 and control.x > 0
		var inverse := car.global_transform.affine_inverse()
		for width in [2.0, 1.0, .5]:
			var cells := {}
			for part: MeshInstance3D in record.originals:
				var center: Vector3 = inverse * (part.global_transform * part.get_aabb().get_center())
				var key := Vector3i((center / width).floor())
				if not cells.has(key):
					var members: Array[MeshInstance3D] = []
					cells[key] = members
				cells[key].append(part)
			var replicas: Array[Node] = []
			var count := Vector2i.ZERO
			for members in cells.values():
				var label := "Pickup cell %d" % replicas.size()
				var built := preload("res://scripts/parked_vehicle_batch.gd").build(car, "", [], false, false, members, label)
				if built.x > 0:
					count += built
					replicas.append(car.get_node(label))
			var sample := await _cell_counts()
			if width == .5 and "--pickup-open" in OS.get_cmdline_user_args():
				var ok := await _pickup_open(game.camera, car, record.originals, replicas)
				valid = valid and ok
				await _cell_counts()
			for replica in replicas:
				replica.free()
			for part: MeshInstance3D in record.originals:
				part.layers = 1
			var restored := await _cell_counts()
			print("PICKUP_CELLS ", width, " groups ", replicas.size(), " parts/surfaces ", count,
				" original/cells/restored ", [control, sample, restored], " delta ", sample - control)
			valid = valid and count.x > count.y and sample.x > 0 and restored == control
		for part: MeshInstance3D in record.originals:
			part.hide()
		record.batch.show()
		var final_count := await _cell_counts()
		paused = false
		return valid and final_count == grouped
	return false

func _pickup_open(camera: Camera3D, car: Node3D, originals: Array, replicas: Array[Node]) -> bool:
	var pose := camera.global_transform
	var sources: Array[MeshInstance3D] = []
	for part: MeshInstance3D in originals:
		if part.layers == 0:
			sources.append(part)
	var valid := not sources.is_empty()
	var offsets := [Vector3(26, 42, -20), Vector3(-42, 63, 31)]
	for view in offsets.size():
		camera.global_position = car.global_position + offsets[view]
		camera.look_at(car.global_position + Vector3.UP)
		# Let occlusion queries settle after teleporting the camera.
		for warmup in 16:
			var warm_counts := await _cell_counts()
			valid = valid and warm_counts.x > 0
		var controls: Array[Vector2i] = []
		for block in 4:
			var merged := block == 1 or block == 2
			for source in sources:
				source.layers = 0 if merged else 1
			for replica: Node3D in replicas:
				replica.visible = merged
			var counts := await _cell_counts()
			controls.append(counts)
			var times := PackedInt64Array()
			var last := Time.get_ticks_usec()
			for i in 32:
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec()
				times.append(now - last)
				last = now
				valid = valid and root.has_focus()
			times.sort()
			var path := "user://pickup-%d-%d.png" % [view, block]
			var saved := root.get_texture().get_image().save_png(path)
			valid = valid and saved == OK and counts.x > 0
			print("PICKUP_OPEN ", view, " block ", block, " counters ", counts, " median_us ", (times[15] + times[16]) * .5, " p95_us ", times[30])
		valid = valid and controls[0] == controls[3] and controls[1] == controls[2]
	camera.global_transform = pose
	return valid

func _install_lamp_lods(game: Node, edge_length: float) -> void:
	var shells := {}
	var count := 0
	for light in game.street_lights:
		var mast: Node = light.get_parent()
		if not mast.name.begins_with("Breakable street lamp"):
			continue
		for fixture in mast.get_children():
			if fixture is MeshInstance3D and fixture.mesh is SphereMesh:
				if not shells.has(fixture.mesh):
					shells[fixture.mesh] = _lamp_shell(fixture.mesh, edge_length)
				fixture.mesh = shells[fixture.mesh]
				count += 1
	print("Experimental road lamp LOD | parts ", count, " | shared meshes ", shells.size())

# Reuse the full sphere vertices for distant fixtures. Keep both equator
# rows and the UV seam, and skip the collapsed triangles at the poles.
func _lamp_shell(source: SphereMesh, edge_length: float) -> ArrayMesh:
	var stride := source.radial_segments + 1
	var last := source.rings + 1
	var rows := PackedInt32Array()
	for row in range(last + 1):
		if mini(row, last - row) % 2 == 0 or abs(2 * row - last) == 1:
			rows.append(row)
	var far := PackedInt32Array()
	for band in range(rows.size() - 1):
		for column in range(0, source.radial_segments, 2):
			var a := rows[band] * stride + column
			var b := rows[band + 1] * stride + column
			if band > 0:
				far.append_array(PackedInt32Array([a, a + 2, b]))
			if rows[band + 1] < last:
				far.append_array(PackedInt32Array([a + 2, b + 2, b]))
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, source.get_mesh_arrays(), [], {edge_length: far})
	mesh.surface_set_material(0, source.material)
	return mesh


func _track_shopfront(game: Node3D) -> void:
	var centre: Vector3 = game.shopping_center.global_position
	var eye := Vector3(game.ambulance.global_position.x, centre.y + 1.7, centre.z + 17.0)
	game.camera.look_at_from_position(eye, centre + Vector3(0, 2.4, 9.0))
