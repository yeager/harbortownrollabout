extends RefCounted

const HDR10_DISPLAY := 2
const SECTION := "graphics"
const DEFAULT := -1
const SCALE := [[50, "50%"], [67, "67%"], [75, "75%"], [85, "85%"], [100, "100%"]]
const MSAA := [[0, "Off"], [1, "2×"], [2, "4×"], [3, "8×"]]
const POST_AA := [[0, "Off"], [1, "FXAA"], [2, "SMAA"], [3, "TAA"]]
const FILTERING := [[0, "Off"], [1, "2×"], [2, "4×"], [3, "8×"], [4, "16×"]]
const FRAME_LIMIT := [[0, "Unlimited"], [30, "30 FPS"], [45, "45 FPS"], [60, "60 FPS"], [120, "120 FPS"], [144, "144 FPS"], [165, "165 FPS"], [240, "240 FPS"], [360, "360 FPS"], [480, "480 FPS"]]
const TOGGLE := [[0, "Off"], [1, "On"]]
const SUN_SHADOWS_SHORT := 2
const SUN_SHADOWS := [[0, "Off"], [1, "On"], [SUN_SHADOWS_SHORT, "Short range"]]
const SHORT_SUN_SHADOW_RANGE := 24.0
const NEAR_SUN_SHADOW_RANGE := 12.0
const FULL_SUN_SHADOW_RANGE := 45.0
const MODEL_DETAIL_PERFORMANCE := 4
const TRAFFIC_HEADLIGHTS_SHORT := 1
const ADAPTIVE_VIEW_LIMITS := [160.0, 130.0, 100.0]
const ADAPTIVE_MIN_SCALE := .50
const ADAPTIVE_STEP := .10
const ADAPTIVE_LOW_WINDOWS := 3
const ADAPTIVE_FLOOR_WINDOWS := 12
const ADAPTIVE_SEVERE_FRACTION := .55
const ADAPTIVE_CRITICAL_FRACTION := .40
const ADAPTIVE_HIGH_WINDOWS := 12
const ADAPTIVE_TRIAL_WINDOWS := 6
const ADAPTIVE_MAX_RETRY_WINDOWS := 60
const OPTIONS := {
	"render_scale": ["3D resolution", SCALE],
	"view_range": ["View distance", [[100, "%d m"], [130, "%d m"], [160, "%d m"], [220, "%d m"]]],
	"adaptive_resolution": ["Adaptive graphics", TOGGLE],
	"msaa": ["Edge smoothing (MSAA)", MSAA],
	"post_aa": ["Post-process smoothing", POST_AA],
	"nvsharpen": ["NVIDIA Image Sharpening (SDR)", [[0, "Off"], [25, "25%"], [50, "50%"], [75, "75%"], [100, "100%"]]],
	"anisotropy": ["Texture filtering", FILTERING],
	"frame_limit": ["Frame rate limit", FRAME_LIMIT],
	"vsync": ["Vertical sync (V-Sync)", TOGGLE],
	"sun_shadows": ["Sun shadows", SUN_SHADOWS],
	"traffic_headlight_range": ["Traffic headlight range", [[TRAFFIC_HEADLIGHTS_SHORT, "Short range"]]],
	"building_occlusion": ["Hide objects behind buildings", TOGGLE],
	"model_detail": ["Model detail", [[MODEL_DETAIL_PERFORMANCE, "Low"], [1, "High"]]],
	"sky_reflections": ["Sky reflections", [[128, "Low"], [256, "High"]]],
	"haze": ["Atmospheric haze", TOGGLE],
	"sun_shafts": ["Volumetric sunlight", TOGGLE],
	"planar_water": ["Planar water reflections", TOGGLE],
	"portrait_focus": ["Portrait focus", TOGGLE],
	"glow": ["Light glow", TOGGLE],
	"ssao": ["Contact shadows (SSAO)", TOGGLE],
	"ssr": ["Screen-space reflections (SSR)", TOGGLE],
	"ssil": ["Screen-space indirect lighting (SSIL)", TOGGLE],
	"vrs": ["Variable rate shading (VRS)", [[0, "Off"], [1, "Balanced"], [2, "Performance"]]],
	"hdr_output": ["HDR output", [[0, "Off"], [1, "On"], [HDR10_DISPLAY, "HDR10 display"]]],
	"hdr_reference_white": ["HDR reference white", [[100, "%d nits"], [200, "%d nits"], [300, "%d nits"]]],
	"hdr_peak": ["HDR peak brightness", [[400, "%d nits"], [600, "%d nits"], [1000, "%d nits"], [1600, "%d nits"], [2000, "%d nits"]]],
}

var values: Dictionary[String, int] = {}
var optics := preload("res://scripts/city_optics.gd").new()
var startup := {}
var renderer := ""
var temporal_scaler := false
var dlss_scaler := false
var nvsharpen := preload("res://scripts/nvsharpen.gd").new()
var vrs := preload("res://scripts/graphics_vrs.gd").new()
var log_adaptive_graphics := "--log-adaptive-graphics" in OS.get_cmdline_user_args()
var adaptive_scale := 0.0
var adaptive_shadow_step := 0
var adaptive_view_step := 0
var adaptive_model_detail := false
var adaptive_change_count := 0
var frame_seconds := 0.0
var frame_count := 0
var longest_frame := 0.0
var second_longest_frame := 0.0
var low_windows := 0
var low_fps_floor := INF
var scale_reference_fps := 0.0
var critical_windows := 0
var detail_windows := 0
var floor_windows := 0
var high_windows := 0
var recovery_windows := ADAPTIVE_HIGH_WINDOWS
var trial_windows_left := 0
var trial_bad_windows := 0
var trial_scale := 0.0
var trial_view_step := 0
var trial_shadow_step := 0
var trial_model_detail := false
var last_frame_usec := -1
var previous_frame_slow := false
var recent_stall := false

func capture(window: Window, method: String) -> void:
	renderer = method
	temporal_scaler = window.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2 \
		or window.scaling_3d_mode == Viewport.SCALING_3D_MODE_METALFX_TEMPORAL
	dlss_scaler = false
	if ClassDB.class_has_integer_constant("Viewport", "SCALING_3D_MODE_DLSS"):
		dlss_scaler = window.scaling_3d_mode == ClassDB.class_get_integer_constant(
			"Viewport", "SCALING_3D_MODE_DLSS")
	temporal_scaler = temporal_scaler or dlss_scaler \
		or preload("res://scripts/graphics_scaling.gd").is_vendor_value(window.scaling_3d_mode)
	startup = {
		"vrs": vrs.capture(window),
		"hdr": preload("res://scripts/graphics_hdr.gd").capture(window),
		"scale_bounds": preload("res://scripts/graphics_scaling.gd").scale_bounds(window.scaling_3d_mode),
		"render_scale": window.scaling_3d_scale,
		"msaa": window.msaa_3d,
		"post_aa": window.screen_space_aa,
		"taa": window.use_taa,
		"anisotropy": window.anisotropic_filtering_level,
		"mesh_lod_threshold": window.mesh_lod_threshold,
		"frame_limit": Engine.max_fps,
		"vsync": DisplayServer.window_get_vsync_mode(),
	}

func load_preferences(config: ConfigFile, windows := OS.has_feature("windows")) -> void:
	# Seed only new profiles. Existing profiles may intentionally use Graphics default.
	var new_windows_profile := windows and not config.has_section(SECTION)
	for key: String in OPTIONS:
		var fallback := DEFAULT
		if new_windows_profile:
			if key == "view_range":
				fallback = 130
			elif key == "adaptive_resolution" and supports(key):
				fallback = 1
		select(key, config.get_value(SECTION, key, fallback))

func save_preferences(config: ConfigFile) -> void:
	for key: String in values:
		config.set_value(SECTION, key, values[key])

func select(key: String, value: Variant) -> void:
	if key in ["render_scale", "adaptive_resolution", "sun_shadows", "view_range"]:
		adaptive_view_step = 0
		if key != "view_range":
			adaptive_shadow_step = 0
	# A new FPS target invalidates samples and trials, but keep the current
	# quality levels when changing only the cap or display synchronization.
	if key in ["render_scale", "adaptive_resolution", "sun_shadows", "view_range", "frame_limit", "vsync"]:
		last_frame_usec = -1
		recovery_windows = ADAPTIVE_HIGH_WINDOWS
		trial_windows_left = 0
		_reset_frame_sample()
	if key in ["render_scale", "adaptive_resolution"]:
		adaptive_scale = 0.0
	if key == "model_detail" and trial_windows_left > 0:
		if trial_model_detail != adaptive_model_detail:
			trial_windows_left = 0
			recovery_windows = ADAPTIVE_HIGH_WINDOWS
		else:
			# An unrelated trial may still roll back, but its snapshot
			# must no longer override the newly selected model detail.
			trial_model_detail = false
	if key in ["adaptive_resolution", "model_detail"]:
		adaptive_model_detail = false
		detail_windows = 0
		floor_windows = 0
	values[key] = DEFAULT
	for entry: Array in OPTIONS[key][1]:
		if value is int and value == entry[0]:
			values[key] = value
			return

func supports(key: String) -> bool:
	match key:
		"vrs": return vrs.can_choose(renderer)
		"hdr_reference_white": return preload("res://scripts/graphics_hdr.gd").manual_white() and supports("hdr_output")
		"hdr_peak": return preload("res://scripts/graphics_hdr.gd").manual_peak() and supports("hdr_output")
		"hdr_output": return preload("res://scripts/graphics_hdr.gd").can_choose(renderer)
		"adaptive_resolution", "render_scale": return not dlss_scaler
		"ssao", "ssr", "ssil", "sun_shafts", "portrait_focus": return renderer == "forward_plus"
		"post_aa": return renderer != "gl_compatibility" and not dlss_scaler
		"msaa": return not temporal_scaler
	return true

func choices(key: String) -> Array:
	var choices: Array = [[DEFAULT, "Graphics default"]]
	for entry: Array in OPTIONS[key][1]:
		if key == "post_aa" and entry[0] == 3 and (renderer != "forward_plus" or temporal_scaler):
			continue
		choices.append(entry)
	return choices

func _base_render_scale() -> float:
	if dlss_scaler: return constrain_render_scale(startup.render_scale)
	var scale: int = values.get("render_scale", DEFAULT)
	return constrain_render_scale(startup.render_scale if scale == DEFAULT else float(scale) / 100.0)

func constrain_render_scale(scale: float) -> float:
	var bounds: Vector2 = startup.get("scale_bounds", Vector2(.01, 2.0))
	return clampf(scale, bounds.x, bounds.y)

func short_traffic_headlights() -> bool:
	return values.get("traffic_headlight_range", DEFAULT) == TRAFFIC_HEADLIGHTS_SHORT

func adaptive_enabled() -> bool:
	return supports("adaptive_resolution") and values.get("adaptive_resolution", DEFAULT) == 1

func _clear_frame_window() -> void:
	frame_seconds = 0.0
	frame_count = 0
	longest_frame = 0.0
	second_longest_frame = 0.0

func _reset_frame_sample() -> void:
	_clear_frame_window()
	low_windows = 0
	low_fps_floor = INF
	scale_reference_fps = 0.0
	critical_windows = 0
	detail_windows = 0
	floor_windows = 0
	high_windows = 0
	trial_bad_windows = 0
	previous_frame_slow = false
	recent_stall = false

func sample_adaptive_frame(window: Window, active: bool, now_usec: int, view_range := 0.0, night := 0.0) -> void:
	var previous_usec := last_frame_usec
	last_frame_usec = now_usec if active else -1
	if not active or previous_usec < 0:
		_reset_frame_sample()
		return
	update_adaptive_resolution(window, (now_usec - previous_usec) / 1000000.0, true, view_range, night)

func update_adaptive_resolution(window: Window, delta: float, active: bool, view_range := 0.0, night := 0.0) -> void:
	if not active or delta <= 0.0:
		_reset_frame_sample()
		return
	if delta >= 1.0 and not previous_frame_slow and not recent_stall:
		# Ignore an isolated interruption. Alternating slow frames and stalls are sustained load.
		_reset_frame_sample()
		previous_frame_slow = true
		recent_stall = true
		return
	previous_frame_slow = delta >= .25
	# Keep the two longest intervals without allocating or sorting samples.
	if delta >= longest_frame:
		second_longest_frame = longest_frame
		longest_frame = delta
	elif delta > second_longest_frame:
		second_longest_frame = delta
	frame_seconds += delta
	frame_count += 1
	var elapsed_usec := roundi(frame_seconds * 1e6)
	if elapsed_usec < 1000000:
		return
	var fps := frame_count * 1e6 / elapsed_usec
	var second_peak := second_longest_frame
	_clear_frame_window()
	var target := 60.0
	if Engine.max_fps > 0:
		target = minf(target, Engine.max_fps)
	if DisplayServer.get_name() != "headless" and DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED:
		var refresh := DisplayServer.screen_get_refresh_rate(window.current_screen)
		if refresh > 0.0:
			target = minf(target, refresh)
	critical_windows = mini(critical_windows + 1, ADAPTIVE_LOW_WINDOWS) if fps < target * ADAPTIVE_CRITICAL_FRACTION else 0
	low_windows = mini(low_windows + 1, ADAPTIVE_LOW_WINDOWS) if fps < target * .90 else 0
	# Compare three slow windows on either side of one resolution cut.
	# Any clear gain, interruption or on-target window ends the comparison.
	low_fps_floor = minf(low_fps_floor, fps) if low_windows else INF
	if not low_windows or fps >= scale_reference_fps * 1.03:
		scale_reference_fps = 0.0
	# Only a full window back above the low-FPS threshold separates stalls.
	# Otherwise repeated interruptions can erase every pending reduction.
	recent_stall = delta >= 1.0 or (recent_stall and low_windows > 0)
	# Repeated hitches can veto an upgrade even with a fast average.
	# Outside a trial, only sustained low FPS can reduce quality.
	var uneven := second_peak >= 3.0 / target
	var stable := fps >= target * .98 and not uneven
	var can_rollback := trial_windows_left > 0 and (view_range > 0.0 or trial_view_step == adaptive_view_step)
	if can_rollback and (uneven or low_windows > 0):
		trial_bad_windows += 1
	else:
		trial_bad_windows = 0
	high_windows = mini(high_windows + 1, ADAPTIVE_MAX_RETRY_WINDOWS) if stable else 0
	var base := _base_render_scale()
	var current := adaptive_scale if adaptive_scale > 0.0 else base
	# At the scale floor a 30 FPS cap would leave 17–23 FPS unaddressed.
	# Count qualifying windows separately so one dip cannot trigger a detail cut.
	var severe := fps < target * ADAPTIVE_SEVERE_FRACTION
	var lower_scale := maxf(minf(constrain_render_scale(ADAPTIVE_MIN_SCALE), base), current - ADAPTIVE_STEP)
	var at_floor := is_equal_approx(lower_scale, current)
	var detail_limited := severe or (at_floor and fps < 24.0)
	detail_windows = mini(detail_windows + 1, ADAPTIVE_LOW_WINDOWS) if detail_limited else 0
	# At minimum scale, tolerate moderate dips longer than severe ones.
	# Require a sustained miss of both the active target and the 30 FPS budget.
	var slow_at_floor := at_floor and low_windows > 0 and fps < 30.0 * .90
	floor_windows = mini(floor_windows + 1, ADAPTIVE_FLOOR_WINDOWS) if slow_at_floor else 0
	var confirmed_load := detail_windows >= ADAPTIVE_LOW_WINDOWS or floor_windows >= ADAPTIVE_FLOOR_WINDOWS
	var next := current
	var shadow_step := adaptive_shadow_step
	var view_step := adaptive_view_step
	var lower_detail := adaptive_model_detail
	if low_windows >= ADAPTIVE_LOW_WINDOWS or trial_bad_windows >= ADAPTIVE_LOW_WINDOWS:
		var configured_range := _configured_sun_shadow_range()
		var maximum_shadow_step := 0 if configured_range == 0.0 else (1 if configured_range == SHORT_SUN_SHADOW_RANGE else 2)
		# At night the default shadow range may already be at its minimum.
		# Spend the first slow window on a setting that can still change.
		if _night_shadow_mix(night) >= 1.0:
			maximum_shadow_step = 0
		var current_range := _reduced_view_range(view_range, view_step)
		var next_range := _reduced_view_range(view_range, view_step + 1)
		var can_shorten_view := next_range < current_range
		# Severe lag can come from submitting geometry. Reduce shadows and
		# distant geometry before sacrificing image sharpness.
		# Undo the specific recovery attempt before reducing another setting.
		if can_rollback:
			next = trial_scale
			view_step = trial_view_step
			shadow_step = trial_shadow_step
			lower_detail = trial_model_detail
		elif shadow_step < maximum_shadow_step and (severe or at_floor):
			# At sustained very low FPS avoid waiting through both shadow
			# adjustments before reducing distant geometry. Recover separately.
			if critical_windows == ADAPTIVE_LOW_WINDOWS and can_shorten_view and shadow_step == 0 and view_step == 0:
				view_step += 1
			shadow_step += 1
		# A single severe dip must not bypass confirmation for the final 100 m step.
		elif severe and can_shorten_view and (next_range >= 130.0 or detail_windows >= ADAPTIVE_LOW_WINDOWS):
			view_step += 1
		# At short managed ranges preserve resolution after an ineffective cut.
		# Only automatic detail may change. Leave extended views alone.
		elif ((confirmed_load
				or (scale_reference_fps > 0 and current_range > 0 and current_range <= 130.0))
				and not lower_detail and values.get("model_detail", DEFAULT) == DEFAULT
				and _configured_model_detail() < MODEL_DETAIL_PERFORMANCE):
			lower_detail = true
		elif scale_reference_fps > 0 and can_shorten_view and next_range >= 130.0:
			# Preserve sharpness when reducing pixel count did not help.
			# Reserve the final 100 m limit for sustained severe load.
			view_step += 1
		elif lower_scale < current:
			next = lower_scale
		# At minimum scale a 30 FPS target can miss the severe threshold
		# even below 24 FPS. Keep the final 100 m step for sustained load.
		elif can_shorten_view and (next_range >= 130.0 or (at_floor and confirmed_load)):
			view_step += 1
	elif shadow_step > 0 and _night_shadow_mix(night) >= 1.0 and not lower_detail \
			and (view_step == 0 or view_range <= 0.0) and is_equal_approx(current, base):
		# Only daytime shadows remain. Night samples cannot establish that
		# the longer range is affordable or validate a recovery trial.
		high_windows = 0
	elif high_windows >= recovery_windows:
		# Daytime shadow reductions have no visible effect at full night.
		# Restore sharpness before trying to relax the daytime limit.
		var shadows_at_floor := shadow_step > 0 and _night_shadow_mix(night) >= 1.0
		if (lower_detail or shadows_at_floor) and current < base and not is_equal_approx(current, base):
			next = minf(base, current + ADAPTIVE_STEP)
		elif lower_detail:
			lower_detail = false
		elif view_step > 0 and view_range > 0.0:
			view_step -= 1
		elif shadow_step > 0:
			shadow_step -= 1
		else:
			next = minf(base, current + ADAPTIVE_STEP)
	if not is_equal_approx(next, current) or shadow_step != adaptive_shadow_step or view_step != adaptive_view_step \
			or lower_detail != adaptive_model_detail:
		if next > current or shadow_step < adaptive_shadow_step or view_step < adaptive_view_step \
				or (adaptive_model_detail and not lower_detail):
			trial_scale = current
			trial_view_step = adaptive_view_step
			trial_shadow_step = adaptive_shadow_step
			trial_model_detail = adaptive_model_detail
			trial_windows_left = ADAPTIVE_TRIAL_WINDOWS
		elif trial_windows_left > 0:
			# Raising quality just brought back the slowdown. Wait longer before retrying.
			recovery_windows = mini(recovery_windows * 2, ADAPTIVE_MAX_RETRY_WINDOWS)
			trial_windows_left = 0
		if log_adaptive_graphics:
			print("Adaptive graphics | %.1f FPS of %.1f | 3D scale %.0f%% -> %.0f%% | view %.0f m -> %.0f m (0 = unmanaged) | sun shadow step %d -> %d | lower model detail %s -> %s" % [
				fps, target, current * 100.0, next * 100.0,
				_reduced_view_range(view_range, adaptive_view_step), _reduced_view_range(view_range, view_step),
				adaptive_shadow_step, shadow_step, adaptive_model_detail, lower_detail])
		var reference := low_fps_floor if next < current and not can_rollback and not severe else 0.0
		_reset_frame_sample()
		scale_reference_fps = reference
		adaptive_change_count += 1
		adaptive_scale = next
		adaptive_shadow_step = shadow_step
		adaptive_view_step = view_step
		if not is_equal_approx(next, current):
			window.scaling_3d_scale = next
		if lower_detail != adaptive_model_detail:
			adaptive_model_detail = lower_detail
			window.mesh_lod_threshold = _effective_model_detail()
	elif trial_windows_left > 0:
		# Let a slowdown that began during the trial finish its confirmation
		# before discarding the rollback settings. A good window ends it.
		if trial_windows_left == 1 and 0 < trial_bad_windows and trial_bad_windows < ADAPTIVE_LOW_WINDOWS:
			return
		trial_windows_left -= 1
		if trial_windows_left == 0:
			recovery_windows = ADAPTIVE_HIGH_WINDOWS

func effective_view_range(configured_range: float) -> float:
	return _reduced_view_range(configured_range, adaptive_view_step) if adaptive_enabled() else configured_range

func _reduced_view_range(configured_range: float, step: int) -> float:
	var range_limit := configured_range
	for reduced_range in ADAPTIVE_VIEW_LIMITS:
		if step == 0:
			break
		if reduced_range < range_limit:
			range_limit = reduced_range
			step -= 1
	return range_limit

func _configured_model_detail() -> float:
	var model_detail: int = values.get("model_detail", DEFAULT)
	return startup.mesh_lod_threshold if model_detail == DEFAULT else float(model_detail)

func _effective_model_detail() -> float:
	return float(MODEL_DETAIL_PERFORMANCE) if adaptive_enabled() and adaptive_model_detail else _configured_model_detail()

func hdr_requested() -> bool:
	var mode: int = values.get("hdr_output", DEFAULT)
	return startup.hdr.requested if mode == DEFAULT else mode in [1, HDR10_DISPLAY]

# The compositor owns signal encoding. Keep peak tracking automatic as the
# window moves between displays, unless the player calibrated it manually.
func hdr_reference() -> float:
	var white: int = values.get("hdr_reference_white", DEFAULT)
	if white != DEFAULT:
		return float(white)
	return 203.0 if values.get("hdr_output") == HDR10_DISPLAY else startup.hdr.reference

func hdr_peak() -> float:
	var peak: int = values.get("hdr_peak", DEFAULT)
	if peak != DEFAULT:
		return float(peak)
	return -1.0 if values.get("hdr_output") == HDR10_DISPLAY else startup.hdr.peak

func apply_viewport(window: Window) -> void:
	vrs.apply(window, values.get("vrs", DEFAULT), startup.vrs, supports("vrs"))
	var hdr = preload("res://scripts/graphics_hdr.gd")
	hdr.apply(window, renderer, hdr_requested(), hdr_reference(), hdr_peak())
	nvsharpen.apply(values.get("nvsharpen", DEFAULT), window.use_hdr_2d or window.hdr_output_requested)
	window.scaling_3d_scale = constrain_render_scale(adaptive_scale if adaptive_enabled() and adaptive_scale > 0.0 else _base_render_scale())
	var msaa: int = values.get("msaa", DEFAULT)
	window.msaa_3d = startup.msaa if msaa == DEFAULT or not supports("msaa") else msaa
	var post: int = values.get("post_aa", DEFAULT)
	if dlss_scaler:
		window.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		window.use_taa = false
	elif supports("post_aa"):
		window.screen_space_aa = startup.post_aa if post == DEFAULT else (post if post in [1, 2] else 0)
		window.use_taa = startup.taa if post == DEFAULT else post == 3 and renderer == "forward_plus" and not temporal_scaler
	var anisotropy: int = values.get("anisotropy", DEFAULT)
	window.anisotropic_filtering_level = startup.anisotropy if anisotropy == DEFAULT else anisotropy
	window.mesh_lod_threshold = _effective_model_detail()
	var cap: int = values.get("frame_limit", DEFAULT)
	Engine.max_fps = startup.frame_limit if cap == DEFAULT else cap
	if DisplayServer.get_name() != "headless":
		var sync: int = values.get("vsync", DEFAULT)
		var mode: int = startup.vsync if sync == DEFAULT else sync
		if mode != DisplayServer.window_get_vsync_mode():
			DisplayServer.window_set_vsync_mode(mode)

func _configured_sun_shadow_range() -> float:
	var shadows: int = values.get("sun_shadows", DEFAULT)
	if shadows == 0:
		return 0.0
	var short_range := shadows == SUN_SHADOWS_SHORT or OS.get_environment("SteamDeck") == "1"
	short_range = short_range or (shadows == DEFAULT and OS.has_feature("windows"))
	return SHORT_SUN_SHADOW_RANGE if short_range else FULL_SUN_SHADOW_RANGE

func _night_shadow_mix(night: float) -> float:
	if renderer == "gl_compatibility" and values.get("sun_shadows", DEFAULT) == DEFAULT:
		return smoothstep(.35, .7, night)
	return 0.0

func apply_sun_shadows(sun: DirectionalLight3D, night := 0.0) -> void:
	if not is_instance_valid(sun):
		return
	var range_before_adaptation := _configured_sun_shadow_range()
	var step := adaptive_shadow_step if adaptive_enabled() else 0
	var last_step := step >= (1 if range_before_adaptation == SHORT_SUN_SHADOW_RANGE else 2)
	var use_near_shadows := last_step and renderer == "gl_compatibility"
	sun.shadow_enabled = range_before_adaptation > 0.0 and (not last_step or use_near_shadows)
	var short_range := range_before_adaptation == SHORT_SUN_SHADOW_RANGE or step > 0
	# Keep the ordinary full distance when the player explicitly switches shadows off.
	if range_before_adaptation == 0.0:
		short_range = OS.get_environment("SteamDeck") == "1"
	if use_near_shadows:
		# Disabling shadows during a drive can stall the Compatibility renderer.
		sun.directional_shadow_max_distance = NEAR_SUN_SHADOW_RANGE
	else:
		sun.directional_shadow_max_distance = SHORT_SUN_SHADOW_RANGE if short_range else FULL_SUN_SHADOW_RANGE
	# The default Compatibility profile keeps nearby moonlit shadows without
	# spending the full daytime shadow range on a dark scene. Explicit choices win.
	var night_mix := _night_shadow_mix(night)
	if sun.shadow_enabled and night_mix > 0.0:
		sun.directional_shadow_max_distance = lerpf(sun.directional_shadow_max_distance,
			minf(sun.directional_shadow_max_distance, NEAR_SUN_SHADOW_RANGE), night_mix)

func apply_lighting(sun: DirectionalLight3D, environment: Environment, night := 0.0) -> void:
	apply_sun_shadows(sun, night)
	if is_instance_valid(environment):
		preload("res://scripts/graphics_hdr.gd").prepare_environment(environment,
			hdr_requested() and supports("hdr_output"), values.get("hdr_output") == HDR10_DISPLAY)
		if environment.sky:
			var size := Sky.RADIANCE_SIZE_128 if values.get("sky_reflections", DEFAULT) == 128 else Sky.RADIANCE_SIZE_256
			if environment.sky.radiance_size != size:
				environment.sky.radiance_size = size
		optics.apply_air(environment, sun, self, clampf(night, 0.0, 1.0))
		environment.glow_enabled = values.get("glow", DEFAULT) != 0
		environment.ssao_enabled = supports("ssao") and values.get("ssao", DEFAULT) == 1
		environment.ssr_enabled = supports("ssr") and values.get("ssr", DEFAULT) == 1
		environment.ssil_enabled = supports("ssil") and values.get("ssil", DEFAULT) == 1
