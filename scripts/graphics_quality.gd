extends RefCounted

const SECTION := "graphics"
const DEFAULT := -1
const SCALE := [[50, "50%"], [67, "67%"], [75, "75%"], [85, "85%"], [100, "100%"]]
const MSAA := [[0, "Off"], [1, "2×"], [2, "4×"]]
const POST_AA := [[0, "Off"], [1, "FXAA"], [2, "SMAA"], [3, "TAA"]]
const FILTERING := [[0, "Off"], [1, "2×"], [2, "4×"], [3, "8×"], [4, "16×"]]
const FRAME_LIMIT := [[0, "Unlimited"], [30, "30 FPS"], [45, "45 FPS"], [60, "60 FPS"], [120, "120 FPS"]]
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
const ADAPTIVE_SEVERE_FRACTION := .55
const ADAPTIVE_HIGH_WINDOWS := 12
const ADAPTIVE_TRIAL_WINDOWS := 6
const ADAPTIVE_MAX_RETRY_WINDOWS := 60
const OPTIONS := {
	"render_scale": ["3D resolution", SCALE],
	"view_range": ["View distance", [[100, "%d m"], [130, "%d m"], [160, "%d m"], [220, "%d m"]]],
	"adaptive_resolution": ["Adaptive graphics", TOGGLE],
	"msaa": ["Edge smoothing (MSAA)", MSAA],
	"post_aa": ["Post-process smoothing", POST_AA],
	"anisotropy": ["Texture filtering", FILTERING],
	"frame_limit": ["Frame rate limit", FRAME_LIMIT],
	"vsync": ["Vertical sync (V-Sync)", TOGGLE],
	"sun_shadows": ["Sun shadows", SUN_SHADOWS],
	"traffic_headlight_range": ["Traffic headlight range", [[TRAFFIC_HEADLIGHTS_SHORT, "Short range"]]],
	"building_occlusion": ["Hide objects behind buildings", TOGGLE],
	"model_detail": ["Model detail", [[MODEL_DETAIL_PERFORMANCE, "Low"], [1, "High"]]],
	"sky_reflections": ["Sky reflections", [[128, "Low"], [256, "High"]]],
	"glow": ["Light glow", TOGGLE],
	"ssao": ["Contact shadows (SSAO)", TOGGLE],
}

var values: Dictionary[String, int] = {}
var startup := {}
var renderer := ""
var temporal_scaler := false
var dlss_scaler := false
var log_adaptive_graphics := "--log-adaptive-graphics" in OS.get_cmdline_user_args()
var adaptive_scale := 0.0
var adaptive_shadow_step := 0
var adaptive_view_step := 0
var adaptive_model_detail := false
var adaptive_change_count := 0
var frame_seconds := 0.0
var frame_count := 0
var low_windows := 0
var high_windows := 0
var recovery_windows := ADAPTIVE_HIGH_WINDOWS
var trial_windows_left := 0
var last_frame_usec := -1
var previous_frame_slow := false

func capture(window: Window, method: String) -> void:
	renderer = method
	temporal_scaler = window.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2 \
		or window.scaling_3d_mode == Viewport.SCALING_3D_MODE_METALFX_TEMPORAL
	if ClassDB.class_has_integer_constant("Viewport", "SCALING_3D_MODE_DLSS"):
		dlss_scaler = window.scaling_3d_mode == ClassDB.class_get_integer_constant(
			"Viewport", "SCALING_3D_MODE_DLSS")
	temporal_scaler = temporal_scaler or dlss_scaler
	startup = {
		"render_scale": window.scaling_3d_scale,
		"msaa": window.msaa_3d,
		"post_aa": window.screen_space_aa,
		"taa": window.use_taa,
		"anisotropy": window.anisotropic_filtering_level,
		"mesh_lod_threshold": window.mesh_lod_threshold,
		"frame_limit": Engine.max_fps,
		"vsync": DisplayServer.window_get_vsync_mode(),
	}

func load_preferences(config: ConfigFile) -> void:
	for key: String in OPTIONS:
		select(key, config.get_value(SECTION, key, DEFAULT))

func save_preferences(config: ConfigFile) -> void:
	for key: String in values:
		config.set_value(SECTION, key, values[key])

func select(key: String, value: Variant) -> void:
	if key in ["render_scale", "adaptive_resolution", "sun_shadows", "view_range"]:
		adaptive_view_step = 0
		if key != "view_range":
			adaptive_shadow_step = 0
		last_frame_usec = -1
		recovery_windows = ADAPTIVE_HIGH_WINDOWS
		trial_windows_left = 0
		_reset_frame_sample()
	if key in ["render_scale", "adaptive_resolution"]:
		adaptive_scale = 0.0
	if key in ["adaptive_resolution", "model_detail"]:
		adaptive_model_detail = false
	values[key] = DEFAULT
	for entry: Array in OPTIONS[key][1]:
		if value is int and value == entry[0]:
			values[key] = value
			return

func supports(key: String) -> bool:
	match key:
		"adaptive_resolution": return not dlss_scaler
		"ssao": return renderer == "forward_plus"
		"post_aa": return renderer != "gl_compatibility"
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
	var scale: int = values.get("render_scale", DEFAULT)
	return startup.render_scale if scale == DEFAULT else float(scale) / 100.0

func short_traffic_headlights() -> bool:
	return values.get("traffic_headlight_range", DEFAULT) == TRAFFIC_HEADLIGHTS_SHORT

func adaptive_enabled() -> bool:
	return supports("adaptive_resolution") and values.get("adaptive_resolution", DEFAULT) == 1

func _reset_frame_sample() -> void:
	frame_seconds = 0.0
	frame_count = 0
	low_windows = 0
	high_windows = 0
	previous_frame_slow = false

func sample_adaptive_frame(window: Window, active: bool, now_usec: int, view_range := 0.0) -> void:
	var previous_usec := last_frame_usec
	last_frame_usec = now_usec if active else -1
	if not active or previous_usec < 0:
		_reset_frame_sample()
		return
	update_adaptive_resolution(window, (now_usec - previous_usec) / 1000000.0, true, view_range)

func update_adaptive_resolution(window: Window, delta: float, active: bool, view_range := 0.0) -> void:
	if not active or delta <= 0.0:
		_reset_frame_sample()
		return
	if delta >= 1.0 and not previous_frame_slow:
		# Ignore an isolated interruption. Alternating slow frames and stalls are sustained load.
		_reset_frame_sample()
		previous_frame_slow = true
		return
	previous_frame_slow = delta >= .25
	frame_seconds += delta
	frame_count += 1
	if frame_seconds < 1.0:
		return
	var fps := frame_count / frame_seconds
	frame_seconds = 0.0
	frame_count = 0
	var target := 60.0
	if Engine.max_fps > 0:
		target = minf(target, Engine.max_fps)
	if DisplayServer.get_name() != "headless" and DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED:
		var refresh := DisplayServer.screen_get_refresh_rate(window.current_screen)
		if refresh > 0.0:
			target = minf(target, refresh)
	low_windows = mini(low_windows + 1, ADAPTIVE_LOW_WINDOWS) if fps < target * .90 else 0
	high_windows = mini(high_windows + 1, ADAPTIVE_MAX_RETRY_WINDOWS) if fps >= target * .98 else 0
	var base := _base_render_scale()
	var current := adaptive_scale if adaptive_scale > 0.0 else base
	var next := current
	var shadow_step := adaptive_shadow_step
	var view_step := adaptive_view_step
	var lower_detail := adaptive_model_detail
	if low_windows >= ADAPTIVE_LOW_WINDOWS:
		var configured_range := _configured_sun_shadow_range()
		var maximum_shadow_step := 0 if configured_range == 0.0 else (1 if configured_range == SHORT_SUN_SHADOW_RANGE else 2)
		var lower_scale := maxf(minf(ADAPTIVE_MIN_SCALE, base), current - ADAPTIVE_STEP)
		var severe := fps < target * ADAPTIVE_SEVERE_FRACTION
		var current_range := _reduced_view_range(view_range, view_step)
		var next_range := _reduced_view_range(view_range, view_step + 1)
		var can_shorten_view := next_range < current_range
		# Severe lag can come from submitting geometry. Reduce shadows and
		# distant geometry before sacrificing image sharpness.
		if shadow_step < maximum_shadow_step and (severe or is_equal_approx(lower_scale, current)):
			shadow_step += 1
		elif severe and can_shorten_view and next_range >= 130.0:
			view_step += 1
		elif lower_scale < current:
			next = lower_scale
		elif can_shorten_view and (next_range >= 130.0 or severe):
			view_step += 1
		elif (severe and not lower_detail and values.get("model_detail", DEFAULT) == DEFAULT
				and _configured_model_detail() < MODEL_DETAIL_PERFORMANCE):
			lower_detail = true
	elif high_windows >= recovery_windows:
		if lower_detail:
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
		_reset_frame_sample()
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

func apply_viewport(window: Window) -> void:
	window.scaling_3d_scale = adaptive_scale if adaptive_enabled() and adaptive_scale > 0.0 else _base_render_scale()
	var msaa: int = values.get("msaa", DEFAULT)
	window.msaa_3d = startup.msaa if msaa == DEFAULT or not supports("msaa") else msaa
	var post: int = values.get("post_aa", DEFAULT)
	if supports("post_aa"):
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

func apply_sun_shadows(sun: DirectionalLight3D) -> void:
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

func apply_lighting(sun: DirectionalLight3D, environment: Environment) -> void:
	apply_sun_shadows(sun)
	if is_instance_valid(environment):
		if environment.sky:
			var size := Sky.RADIANCE_SIZE_128 if values.get("sky_reflections", DEFAULT) == 128 else Sky.RADIANCE_SIZE_256
			if environment.sky.radiance_size != size:
				environment.sky.radiance_size = size
		environment.glow_enabled = values.get("glow", DEFAULT) != 0
		environment.ssao_enabled = supports("ssao") and values.get("ssao", DEFAULT) == 1
