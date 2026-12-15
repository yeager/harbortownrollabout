extends CanvasLayer

const Languages := preload("res://l10n/localization.gd")
const GAME := "res://main.tscn"
const RESOURCE_PROGRESS := 20.0
const RESOURCE_STAGE := "Loading game resources…"

var game: Node
var started_at := 0
var restore_3d_rendering := false

@onready var progress_bar: ProgressBar = $Background/Progress
@onready var status_label: Label = $Background/Status

func _trace_time(stage: String) -> void:
	if "--log-city-startup" in OS.get_cmdline_user_args():
		print("Splash timing | %s | %.2f ms since engine start" % [stage, Time.get_ticks_usec() / 1000.0])

func _ready() -> void:
	_trace_time("splash ready")
	Languages.load_catalogs()
	var config := ConfigFile.new()
	config.load(Languages.SETTINGS_PATH)
	var stored = config.get_value("language", "locale", "")
	Languages.apply_language(stored if stored is String else "")
	$Background/Logo.texture = Languages.logo(TranslationServer.get_locale())
	$Background/Logo.accessibility_name = tr("Harbor Town Rollabout")
	get_window().title = tr("Harbor Town Rollabout")
	var volume = config.get_value("audio", "volume", 100)
	if volume is float or volume is int:
		AudioServer.set_bus_mute(0, volume <= 0)
		if volume > 0:
			AudioServer.set_bus_volume_db(0, linear_to_db(minf(volume, 100.0) / 100.0))
	ThemeMusic.show_menu(TranslationServer.get_locale())
	started_at = Time.get_ticks_msec()
	_set_progress(0.0, RESOURCE_STAGE)
	if ResourceLoader.load_threaded_request(GAME, "PackedScene") != OK:
		_show_loading_error()
		return
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(GAME, progress)
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		if not progress.is_empty():
			_set_progress(float(progress[0]) * RESOURCE_PROGRESS, RESOURCE_STAGE)
		await get_tree().process_frame
		status = ResourceLoader.load_threaded_get_status(GAME, progress)
	if status != ResourceLoader.THREAD_LOAD_LOADED:
		_show_loading_error()
		return
	_set_progress(RESOURCE_PROGRESS, "Building streets and neighborhoods…")
	await get_tree().process_frame
	var scene := ResourceLoader.load_threaded_get(GAME) as PackedScene
	if scene == null:
		_show_loading_error()
		return
	_trace_time("resources loaded")
	game = scene.instantiate()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.startup_progress = _show_world_progress
	# The opaque splash covers the 3D view while the town is being assembled.
	var viewport := get_viewport()
	restore_3d_rendering = not viewport.disable_3d
	viewport.disable_3d = true
	get_tree().root.add_child(game)


func _show_world_progress(value: float, stage: String) -> void:
	if value < progress_bar.max_value:
		_set_progress(value, stage)
		return
	_finish_loading.call_deferred(stage)


func _set_progress(value: float, stage: String) -> void:
	progress_bar.value = maxf(progress_bar.value, value)
	var displayed_progress := progress_bar.value
	var elapsed := (Time.get_ticks_msec() - started_at) / 1000.0
	var caption := tr(stage)
	if displayed_progress < progress_bar.max_value:
		var estimate := tr("Calculating time remaining…")
		if displayed_progress >= RESOURCE_PROGRESS and elapsed >= .75:
			var remaining := maxi(1, ceili(elapsed * (progress_bar.max_value - displayed_progress) / displayed_progress))
			estimate = tr("About %d s remaining") % remaining
		caption += " · " + estimate
	if status_label.text != caption:
		status_label.text = caption


func _show_loading_error() -> void:
	status_label.text = tr("Could not load the game.")
	push_error("Could not load the game scene.")


func _finish_loading(stage: String) -> void:
	var renders_frames := DisplayServer.get_name() != "headless"
	if renders_frames:
		_set_progress(progress_bar.value, "Rendering the first view…")
		await _wait_for_visible_frame()
	_trace_time("before 3D")
	if restore_3d_rendering:
		get_viewport().disable_3d = false
	if renders_frames:
		await _wait_for_visible_frame()
	_trace_time("first view drawn")
	_set_progress(progress_bar.max_value, stage)
	if renders_frames:
		await _wait_for_visible_frame()
	_trace_time("menu handoff")
	game.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().current_scene = game
	queue_free()

func _wait_for_visible_frame() -> void:
	# Minimized windows may stop drawing until the user restores them.
	var frame := {"drawn": false}
	var mark_drawn := func(): frame.drawn = true
	RenderingServer.frame_post_draw.connect(mark_drawn, CONNECT_ONE_SHOT)
	while not frame.drawn and get_window().mode != Window.MODE_MINIMIZED:
		await get_tree().process_frame
	if RenderingServer.frame_post_draw.is_connected(mark_drawn):
		RenderingServer.frame_post_draw.disconnect(mark_drawn)
