extends RefCounted

const SECTION := "graphics"
const DEFAULT := -1
const SCALE := [[50, "50%"], [67, "67%"], [75, "75%"], [85, "85%"], [100, "100%"]]
const MSAA := [[0, "Off"], [1, "2×"], [2, "4×"]]
const POST_AA := [[0, "Off"], [1, "FXAA"], [2, "SMAA"], [3, "TAA"]]
const FILTERING := [[0, "Off"], [1, "2×"], [2, "4×"], [3, "8×"], [4, "16×"]]
const FRAME_LIMIT := [[0, "Unlimited"], [30, "30 FPS"], [45, "45 FPS"], [60, "60 FPS"], [120, "120 FPS"]]
const TOGGLE := [[0, "Off"], [1, "On"]]
const OPTIONS := {
	"render_scale": ["3D resolution", SCALE],
	"msaa": ["Edge smoothing (MSAA)", MSAA],
	"post_aa": ["Post-process smoothing", POST_AA],
	"anisotropy": ["Texture filtering", FILTERING],
	"frame_limit": ["Frame rate limit", FRAME_LIMIT],
	"vsync": ["Vertical sync (V-Sync)", TOGGLE],
	"sun_shadows": ["Sun shadows", TOGGLE],
	"glow": ["Light glow", TOGGLE],
	"ssao": ["Contact shadows (SSAO)", TOGGLE],
}

var values: Dictionary[String, int] = {}
var startup := {}
var renderer := ""
var temporal_scaler := false

func capture(window: Window, method: String) -> void:
	renderer = method
	temporal_scaler = window.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2 \
		or window.scaling_3d_mode == Viewport.SCALING_3D_MODE_METALFX_TEMPORAL
	if ClassDB.class_has_integer_constant("Viewport", "SCALING_3D_MODE_DLSS"):
		temporal_scaler = temporal_scaler or window.scaling_3d_mode == ClassDB.class_get_integer_constant(
			"Viewport", "SCALING_3D_MODE_DLSS")
	startup = {
		"render_scale": window.scaling_3d_scale,
		"msaa": window.msaa_3d,
		"post_aa": window.screen_space_aa,
		"taa": window.use_taa,
		"anisotropy": window.anisotropic_filtering_level,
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
	values[key] = DEFAULT
	for entry: Array in OPTIONS[key][1]:
		if value is int and value == entry[0]:
			values[key] = value
			return

func supports(key: String) -> bool:
	match key:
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

func apply_viewport(window: Window) -> void:
	var scale: int = values.get("render_scale", DEFAULT)
	window.scaling_3d_scale = startup.render_scale if scale == DEFAULT else float(scale) / 100.0
	var msaa: int = values.get("msaa", DEFAULT)
	window.msaa_3d = startup.msaa if msaa == DEFAULT or not supports("msaa") else msaa
	var post: int = values.get("post_aa", DEFAULT)
	if supports("post_aa"):
		window.screen_space_aa = startup.post_aa if post == DEFAULT else (post if post in [1, 2] else 0)
		window.use_taa = startup.taa if post == DEFAULT else post == 3 and renderer == "forward_plus" and not temporal_scaler
	var anisotropy: int = values.get("anisotropy", DEFAULT)
	window.anisotropic_filtering_level = startup.anisotropy if anisotropy == DEFAULT else anisotropy
	var cap: int = values.get("frame_limit", DEFAULT)
	Engine.max_fps = startup.frame_limit if cap == DEFAULT else cap
	if DisplayServer.get_name() != "headless":
		var sync: int = values.get("vsync", DEFAULT)
		var mode: int = startup.vsync if sync == DEFAULT else sync
		if mode != DisplayServer.window_get_vsync_mode():
			DisplayServer.window_set_vsync_mode(mode)

func apply_lighting(sun: DirectionalLight3D, environment: Environment) -> void:
	if is_instance_valid(sun):
		sun.shadow_enabled = values.get("sun_shadows", DEFAULT) != 0
	if is_instance_valid(environment):
		environment.glow_enabled = values.get("glow", DEFAULT) != 0
		environment.ssao_enabled = supports("ssao") and values.get("ssao", DEFAULT) == 1
