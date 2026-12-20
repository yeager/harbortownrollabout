extends Node
## Opt-in frame timing for a normal drive in an exported build.

const CSV_HEADER := "frame_ms,render_cpu_ms,render_gpu_ms,draw_calls,width,height,scale_3d,sun_shadow_range_m,pipelines_surface_total,pipelines_draw_total,pipelines_specialization_total,pipelines_canvas_total,pipelines_mesh_total,window_focused,vsync_mode,frame_limit_fps,camera_range_m,primitives,mesh_lod_threshold_px,occlusion_culling,adaptive_changes_total,game_update_ms,world_x,world_z,night_blend,rain_intensity,snow_intensity,player_warning_lights,short_traffic_headlights,camera_x,camera_y,camera_z,scale_3d_mode,sky_radiance_px,frame_setup_cpu_ms,physics_process_ms,engine_process_peak_ms,gameplay_segment,render_server_span_ms"
const CAPTURE_USEC := 30_000_000
const OUTPUT_PATH := "user://performance-capture.csv"

const IMAGE_LIMIT := 48
var capture_images := "--capture-images" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
var pending_image: Image
var images: Dictionary[int, Image] = {}

var draw_start_usec := -1
var draw_elapsed_usec := 0
var previous_tick := 0
var sampled_usec := 0
var focused_usec := 0
var over_budget_usec := 0
var over_budget_frames := 0
var rows := PackedStringArray()
var worst_frame_ms := 0.0
var worst_row := -1
var gameplay_segment := 1
var resumed_interval := false
var worst_after_pause := false
var slow_count := 0
var severe_count := 0
var slow_run_usec := 0
var slow_run_frames := 0
var longest_run_usec := 0
var longest_run_frames := 0
var longest_run_end := 0
var startup_frame_ms := 0.0
var focused_frame_times := PackedFloat64Array()
var render_samples := preload("res://scripts/render_time_samples.gd").new()
var initial_graphics := ""
var initial_graphics_memory := PackedInt64Array()
var display_backend := ""
var initial_refresh_rate := -1.0
var previous_viewport_size := Vector2i.ZERO
var previous_scale := 1.0
var previous_sun_shadow_range := 0.0
var previous_window_focused := false
var focus_lost_in_interval := false
var previous_vsync_mode := 0
var previous_frame_limit := 0
var previous_camera_range := 0.0
var previous_mesh_lod_threshold := 0.0
var previous_occlusion_culling := false
var previous_adaptive_changes := 0
var logged_adaptive_changes := -1
var adaptive_events := PackedStringArray()
var update_start_usec := 0
var game_update_usec := 0
var previous_game_update_usec := 0
var previous_actor_position := Vector3.ZERO
var previous_night_blend := 0.0
var previous_rain := 0.0
var previous_snow := 0.0
var previous_warning_lights := false
var previous_short_traffic_headlights := false
var previous_camera_position := Vector3.ZERO
var previous_scaling_mode := 0
var previous_sky_radiance_size := 0
var output_ready := false
var saved_ok := false
var saved_rows := 0
var save_error := ""


func _ready() -> void:
	var output := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if output == null:
		save_error = error_string(FileAccess.get_open_error())
		push_warning("Could not create performance capture: " + save_error)
		queue_free()
		return
	output.store_line("# Waiting for unpaused gameplay. The completed capture replaces this file.")
	output.store_line(CSV_HEADER)
	output.close()
	output_ready = true
	get_window().focus_exited.connect(func() -> void: focus_lost_in_interval = true)
	RenderingServer.frame_pre_draw.connect(_begin_draw)
	RenderingServer.frame_post_draw.connect(_end_draw)
	render_samples.begin(get_viewport().get_viewport_rid())


func _begin_draw() -> void:
	draw_start_usec = Time.get_ticks_usec()


func _end_draw() -> void:
	if draw_start_usec >= 0:
		draw_elapsed_usec += Time.get_ticks_usec() - draw_start_usec
		draw_start_usec = -1
	if capture_images and previous_tick != 0 and not is_queued_for_deletion() and get_window().has_focus():
		var frame := get_viewport().get_texture().get_image()
		if frame != null and not frame.is_empty():
			frame.convert(Image.FORMAT_RGB8)
			frame.resize(480, 300, Image.INTERPOLATE_BILINEAR)
			pending_image = frame


func interrupt_interval() -> void:
	pending_image = null
	previous_tick = 0
	update_start_usec = 0
	draw_elapsed_usec = 0
	resumed_interval = true


func _process(_delta: float) -> void:
	# Consume completed draws once, even across a pause or skipped draw.
	var draw_span_ms := draw_elapsed_usec / 1000.0
	draw_elapsed_usec = 0
	var game := get_parent()
	if game.mode != "playing" or game.paused:
		interrupt_interval()
		return

	var sun_shadow_range: float = game.city_sun.directional_shadow_max_distance if game.city_sun.shadow_enabled else 0.0
	if initial_graphics.is_empty():
		initial_graphics_memory = _graphics_memory_snapshot()
		display_backend = DisplayServer.get_name()
		initial_refresh_rate = DisplayServer.screen_get_refresh_rate(get_window().current_screen)
		initial_graphics = "Camera range: %.0f m | Sun shadows: %s | Sun shadow range: %.0f m | Sky radiance size: %d px | Parked vehicle limit: %s | Parked shadow limit: %s | Adaptive graphics: %s" % [
			game.camera.far,
			game.city_sun.shadow_enabled,
			sun_shadow_range,
			128 if game.city_env.sky.radiance_size == Sky.RADIANCE_SIZE_128 else 256,
			game.limit_parked_vehicle_view,
			game.limit_parked_vehicle_shadows,
			game.graphics_quality.adaptive_enabled(),
		]
	# This child runs after the main update. A child-to-child interval would
	# include the NEXT update while the CSV describes the previous draw.
	var now := update_start_usec
	update_start_usec = 0
	if not now:
		interrupt_interval()
		return
	var viewport := get_viewport()
	var window := get_window()
	var window_focused := window.has_focus()
	if previous_tick != 0:
		var elapsed := now - previous_tick
		var frame_ms := elapsed / 1000.0
		var focused := previous_window_focused and window_focused and not focus_lost_in_interval
		render_samples.sample()
		if resumed_interval and not rows.is_empty():
			gameplay_segment += 1
		rows.append("%.3f,{timers},%d,%d,%d,%.2f,%.0f,%d,%d,%d,%d,%d,%d,%d,%d,%.0f,%d,%.2f,%d,%d,%.3f,%.2f,%.2f,%.3f,%.3f,%.3f,%d,%d,%.2f,%.2f,%.2f,%d,%d,%.3f,%.3f,%.3f,%d,%.3f" % [
			frame_ms,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			previous_viewport_size.x, previous_viewport_size.y, previous_scale, previous_sun_shadow_range,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH),
			int(focused),
			previous_vsync_mode, previous_frame_limit, previous_camera_range,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			previous_mesh_lod_threshold, int(previous_occlusion_culling), previous_adaptive_changes,
			previous_game_update_usec / 1000.0,
			previous_actor_position.x, previous_actor_position.z,
			previous_night_blend, previous_rain, previous_snow, int(previous_warning_lights),
			int(previous_short_traffic_headlights),
			previous_camera_position.x, previous_camera_position.y, previous_camera_position.z,
			previous_scaling_mode, previous_sky_radiance_size,
			RenderingServer.get_frame_setup_time_cpu(),
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			gameplay_segment, draw_span_ms,
		])
		if pending_image != null:
			if focused:
				if images.size() == IMAGE_LIMIT:
					images.erase(images.keys()[0])
				images[rows.size()] = pending_image
			pending_image = null
		_record_interval(elapsed, focused)
		resumed_interval = false
		if sampled_usec >= CAPTURE_USEC:
			queue_free()
	previous_tick = now
	# The parent may have adapted the next frame before this callback.
	previous_viewport_size = window.size
	previous_window_focused = window_focused
	focus_lost_in_interval = false
	previous_vsync_mode = DisplayServer.window_get_vsync_mode()
	previous_frame_limit = Engine.max_fps
	previous_camera_range = game.camera.far
	previous_mesh_lod_threshold = viewport.mesh_lod_threshold
	previous_occlusion_culling = viewport.use_occlusion_culling
	previous_adaptive_changes = game.graphics_quality.adaptive_change_count
	previous_game_update_usec = game_update_usec
	previous_scale = viewport.scaling_3d_scale
	previous_sun_shadow_range = sun_shadow_range
	previous_actor_position = game._player_actor().global_position
	previous_night_blend = game.last_night
	previous_rain = game.weather.intensity.x
	previous_snow = game.weather.intensity.y
	previous_warning_lights = game.police_boat_lights_on if game.boating else game.lights_on
	previous_short_traffic_headlights = game.graphics_quality.short_traffic_headlights()
	previous_camera_position = game.camera.global_position
	previous_scaling_mode = viewport.scaling_3d_mode
	previous_sky_radiance_size = 128 if game.city_env.sky.radiance_size == Sky.RADIANCE_SIZE_128 else 256


func _record_interval(elapsed: int, focused: bool) -> void:
	# Use the completed interval, not settings already applied to the next draw.
	if logged_adaptive_changes >= 0 and previous_adaptive_changes > logged_adaptive_changes:
		adaptive_events.append("Adaptive graphics at data row %d | Count %d -> %d | Scale %.2f | View %.0f m | Sun shadows %.0f m | Mesh LOD %.2f px" % [
			rows.size(), logged_adaptive_changes, previous_adaptive_changes, previous_scale,
			previous_camera_range, previous_sun_shadow_range, previous_mesh_lod_threshold])
	logged_adaptive_changes = previous_adaptive_changes
	var frame_ms := elapsed / 1000.0
	if rows.size() == 1:
		startup_frame_ms = frame_ms
		return
	sampled_usec += elapsed
	# Keep gaps in gameplay from joining separate stretches of slow frames.
	if resumed_interval or not focused or elapsed * 30 <= 1_000_000:
		slow_run_usec = 0
		slow_run_frames = 0
	if not focused:
		return
	focused_usec += elapsed
	if elapsed * 30 > 1_000_000:
		over_budget_usec += elapsed
		over_budget_frames += 1
		slow_run_usec += elapsed
		slow_run_frames += 1
		if slow_run_usec > longest_run_usec:
			longest_run_usec = slow_run_usec
			longest_run_frames = slow_run_frames
			longest_run_end = rows.size()
	if worst_row < 0 or frame_ms > worst_frame_ms:
		worst_row = rows.size() - 1
		worst_after_pause = resumed_interval
		worst_frame_ms = frame_ms
	slow_count += int(elapsed >= 50_000)
	severe_count += int(elapsed >= 100_000)
	focused_frame_times.append(frame_ms)


func _budget_summary() -> String:
	if focused_usec == 0:
		return "Focused frame budget: no focused gameplay intervals"
	# Aggregate before rounding so 30 FPS retains the fractional millisecond.
	var excess_ms := (over_budget_usec * 30 - over_budget_frames * 1_000_000) / 30000.0
	return ("Focused frame budget: %.3f s of %.3f s | Average %.2f FPS" +
		" | Below 30 FPS %d/%d intervals (%.2f%% of focused time) | Excess %.3f ms") % [
		focused_usec / 1e6, sampled_usec / 1e6, focused_frame_times.size() * 1e6 / focused_usec,
		over_budget_frames, focused_frame_times.size(), 100.0 * over_budget_usec / focused_usec, excess_ms]


func _slow_run_summary() -> String:
	if focused_frame_times.is_empty():
		return "Longest run below 30 FPS: no focused gameplay intervals"
	if longest_run_frames == 0:
		return "Longest run below 30 FPS: none"
	return "Longest run below 30 FPS: %.3f ms | Frames %d | Data rows %d-%d" % [
		longest_run_usec / 1000.0, longest_run_frames,
		longest_run_end - longest_run_frames + 1, longest_run_end]


func _stall_summary() -> String:
	if worst_row < 1:
		return "Focused stalls: no focused gameplay intervals"
	# Resolve just the peak pair after capture, once GPU samples are available.
	var names := CSV_HEADER.split(",")
	var peak := rows[worst_row].split(",")
	var prior := rows[worst_row - 1].split(",")
	var compiled := 0
	for i in names.size():
		if names[i].begins_with("pipelines_"):
			var change := peak[i].to_int() - prior[i].to_int()
			if change < 0:
				compiled = -1
				break
			compiled += change
	return ("Focused stalls: >=50 ms %d | >=100 ms %d | Worst %.3f ms at data row %d" +
		" | Game update %s ms | Draw span %s ms | Pipeline counter increase %s") % [
		slow_count, severe_count, worst_frame_ms, worst_row + 1,
		peak[names.find("game_update_ms")], peak[names.find("render_server_span_ms")],
		str(compiled) if compiled >= 0 and not worst_after_pause else "unknown"]


func _exit_tree() -> void:
	if not output_ready:
		return
	var timers_complete := render_samples.finish(rows.size())
	if not timers_complete:
		push_warning("Incomplete viewport timer samples; missing values will be zero in the saved capture")
		while render_samples.cpu.size() < rows.size():
			render_samples.cpu.append(0.0)
		while render_samples.gpu.size() < rows.size():
			render_samples.gpu.append(0.0)
	for i in rows.size():
		rows[i] = rows[i].replace("{timers}", "%.3f,%.3f" % [render_samples.cpu[i], render_samples.gpu[i]])
	if rows.is_empty():
		saved_ok = true
		return
	var output := FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if output == null:
		save_error = error_string(FileAccess.get_open_error())
		push_warning("Could not write performance capture: " + save_error)
		return
	if not timers_complete:
		output.store_line("# Some viewport timer samples were unavailable and are recorded as zero.")
	output.store_line("# Game version: %s | Godot: %s" % [
		ProjectSettings.get_setting("application/config/version", ""), Engine.get_version_info().string,
	])
	# CLI capture is created before the splash hands control to the game.
	var launch: String = get_parent().launch_timing
	if not launch.is_empty():
		output.store_line("# Launch timing: " + launch)
	var cpu := OS.get_processor_name().replace("\n", " ").replace("\r", " ")
	output.store_line("# Processor: %s | Logical processors: %d" % [cpu if not cpu.is_empty() else "Unknown", OS.get_processor_count()])
	output.store_line("# System: %s %s | Architecture: %s | Physical memory MiB: %d" % [
		OS.get_name(), OS.get_version(), Engine.get_architecture_name(),
		int(OS.get_memory_info().get("physical", 0)) / (1024 * 1024),
	])
	output.store_line("# Engine build: %s | Editor: %s | Debug: %s" % [
		Engine.get_version_info().get("hash", "Unknown"), OS.has_feature("editor"), OS.is_debug_build(),
	])
	output.store_line("# Renderer: %s | Driver: %s | GPU: %s" % [
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(),
		RenderingServer.get_video_adapter_name(),
	])
	var shutdown_memory := _graphics_memory_snapshot()
	output.store_line("# Graphics memory: starting bytes textures=%d buffers=%d video=%d | shutdown bytes textures=%d buffers=%d video=%d" % [
		initial_graphics_memory[0], initial_graphics_memory[1], initial_graphics_memory[2],
		shutdown_memory[0], shutdown_memory[1], shutdown_memory[2],
	])
	output.store_line("# Graphics memory values are engine accounting estimates, not driver residency, eviction or peak usage.")
	output.store_line("# Display: %s | Starting refresh rate: %.2f Hz" % [display_backend, initial_refresh_rate])
	output.store_line("# Starting graphics | " + initial_graphics)
	output.store_line("# The first gameplay interval can include rendering work on entry. It does not count toward the capture duration.")
	var summary := _capture_summary()
	output.store_line("# " + summary)
	output.store_line("# " + _stall_summary())
	output.store_line("# " + _slow_run_summary())
	output.store_line("# " + _budget_summary())
	output.store_line("# Pipeline columns are cumulative engine counters. Compare adjacent rows within one gameplay_segment for new compilations. A new segment follows a gameplay interruption.")
	output.store_line("# Adaptive changes are cumulative since startup and apply from the first row showing the new count.")
	for event in adaptive_events:
		output.store_line("# " + event)
	output.store_line("# frame_ms spans consecutive main update starts. Each row describes the update and draw following the first start.")
	output.store_line("# Game update time covers the main scene's frame callback, before rendering and child callbacks.")
	output.store_line("# Scene columns show the player location, night blend, precipitation and player warning-light switch state.")
	output.store_line("# Short traffic headlights is 1 when the shorter road traffic headlight fade is selected.")
	output.store_line("# Camera coordinates are in world metres. Scaling mode is the Godot Viewport enum value.")
	output.store_line("# Frame setup CPU time is global across viewports. physics_process_ms and engine_process_peak_ms are the latest engine-reported peaks from an approximately one-second window, not this interval's timings. They may be delayed or unavailable; zero alone does not rule out a cost. Do not sum overlapping timers with interval wall time.")
	output.store_line("# Engine process peak covers main-loop process, navigation, render sync and submission; it is wall time, not CPU utilization, and overlaps game/render timings.")
	if capture_images:
		output.store_line("# Image capture active. GPU readback affects frame times.")
	output.store_line(CSV_HEADER)
	output.store_string("\n".join(rows) + "\n")
	output.flush()
	var write_error := output.get_error()
	output.close()
	if write_error != OK:
		save_error = error_string(write_error)
		push_warning("Could not finish performance capture: " + save_error)
		return
	saved_ok = true
	saved_rows = rows.size()
	if not images.is_empty():
		_save_images()
	print(summary + " " + ProjectSettings.globalize_path(OUTPUT_PATH))


func _graphics_memory_snapshot() -> PackedInt64Array:
	return PackedInt64Array([
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
	])


func _capture_summary() -> String:
	var summary := "Performance capture: %d intervals | First gameplay interval: %.2f ms | Focused gameplay: %d/%d intervals" % [
		rows.size(), startup_frame_ms, focused_frame_times.size(), rows.size() - 1,
	]
	if focused_frame_times.is_empty():
		return summary
	focused_frame_times.sort()
	return summary + " | Median: %.2f ms | p95: %.2f ms | p99: %.2f ms" % [
		_median(), _percentile(.95), _percentile(.99),
	]


func _median() -> float:
	# _capture_summary() sorts first. Average the two central samples so the
	# CSV header agrees with statistics.median in the offline analysis tool.
	var middle: int = focused_frame_times.size() / 2
	return focused_frame_times[middle] if focused_frame_times.size() % 2 else 		(focused_frame_times[middle - 1] + focused_frame_times[middle]) * .5


func _percentile(fraction: float) -> float:
	var index := clampi(ceili(focused_frame_times.size() * fraction) - 1, 0, focused_frame_times.size() - 1)
	return focused_frame_times[index]

func _save_images() -> void:
	var folder := "user://drive-%d-%d" % [int(Time.get_unix_time_from_system()), Time.get_ticks_usec()]
	var directory := DirAccess.open("user://")
	if directory.make_dir(folder) != OK or directory.copy(OUTPUT_PATH, folder.path_join("performance-capture.csv")) != OK:
		push_warning("Cannot save image capture in " + folder)
		return
	for row in images:
		if images[row].save_png(folder.path_join("row-%06d.png" % row)) != OK:
			push_warning("Cannot save image for data row %d" % row)
			return
	print("Gameplay images saved in ", ProjectSettings.globalize_path(folder))
