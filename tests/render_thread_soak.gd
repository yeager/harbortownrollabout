extends SceneTree
## Graphical stress test. Use a disposable XDG_DATA_HOME and -- --expect-separate
## when the engine is launched with --render-thread separate.

const Locales = preload("res://l10n/localization.gd")
var renderer_id := 0
var focus_losses := 0

func _initialize() -> void:
	run.call_deferred()

func observe_thread() -> void:
	renderer_id = OS.get_thread_caller_id()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("A graphical renderer is required.")
		quit(2)
		return
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(960, 600)
	root.focus_exited.connect(func(): focus_losses += 1)
	RenderingServer.call_on_render_thread(observe_thread)
	for frame in 4:
		await process_frame
	var separate := renderer_id != OS.get_main_thread_id()
	if renderer_id == 0 or separate != OS.get_cmdline_user_args().has("--expect-separate"):
		printerr("Unexpected rendering thread.")
		quit(2)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var settings: AcceptDialog = game.get_node("GameSettings")
	var tabs: TabContainer = settings.get_node("SettingsTabs")
	var languages := Locales.locales()
	var count: int = game.parked_cars.size()
	if count < 2 or languages.is_empty():
		printerr("No vehicles or languages available for the test.")
		quit(1)
		return
	var first_frame := Engine.get_frames_drawn()
	print("Soak start | separate ", separate, " vehicles ", count, " locales ", languages)
	for step in count * 2:
		var index := (step + 1) % count
		game._toggle_pause()
		if not game.paused:
			printerr("Could not pause at step ", step)
			quit(1)
			return
		game._on_vehicle_selected(index)
		var locale := languages[step % languages.size()]
		TranslationServer.set_locale(locale)
		settings.popup_centered()
		tabs.current_tab = step % tabs.get_tab_count()
		for frame in 4:
			await process_frame
		if not settings.visible or settings.title != game.tr("Settings") or settings.ok_button_text != game.tr("Close settings"):
			printerr("Missing or stale settings at step ", step, " in ", locale)
			quit(1)
			return
		settings.hide()
		# A native dialog can release focus several frames after hide().
		# Keep the game paused until the window manager has settled.
		var focused_frames := 0
		for attempt in 240:
			await process_frame
			focused_frames = focused_frames + 1 if root.has_focus() else 0
			if focused_frames >= 3:
				break
		if focused_frames < 3:
			printerr("Game window did not regain focus at step ", step)
			quit(2)
			return
		game._toggle_pause()
		for frame in 20:
			await process_frame
		if game.paused or game.vehicle_index != index or not is_instance_valid(game.vehicle_model) or not game.vehicle_model.is_visible_in_tree():
			printerr("Resume failure at step ", step, " expected ", index, " got ", game.vehicle_index,
				" paused ", game.paused, " focused ", root.has_focus(), " focus losses ", focus_losses,
				" model visible ", is_instance_valid(game.vehicle_model) and game.vehicle_model.is_visible_in_tree())
			quit(1)
			return
		if step % 10 == 0:
			print("Soak step ", step, " frames ", Engine.get_frames_drawn() - first_frame, " nodes ", get_node_count())
	var drawn := Engine.get_frames_drawn() - first_frame
	if drawn < count * 2 * 24:
		printerr("Too few rendered frames ", drawn)
		quit(1)
		return
	print("Soak complete | transitions ", count * 2, " frames ", drawn, " focus losses ", focus_losses)
	game._finish_quit(false)
