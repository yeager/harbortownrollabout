extends SceneTree

class ClockGame extends "res://scripts/main.gd":
	var clock_override: Dictionary = {}
	var clock_samples := 0
	func _local_clock_time() -> Dictionary:
		clock_samples += 1
		return clock_override if not clock_override.is_empty() else super._local_clock_time()

func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		root.gui_embed_subwindows = true
	verify.call_deferred()

func verify() -> void:
	assert(not FileAccess.file_exists(preload("res://l10n/localization.gd").SETTINGS_PATH), "Use fresh user data")
	var game := ClockGame.new()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	assert(game.time_mode == game.SYSTEM_TIME)
	game.system_clock_sample_msec = -1000
	game._update_daylight(0)
	var clock := Time.get_time_dict_from_system(false)
	var seconds: float = clock.hour * 3600.0 + clock.minute * 60.0 + clock.second
	var expected := fposmod(seconds / 86400.0 - .5, 1.0)
	assert(absf(wrapf(game.day_phase - expected, -.5, .5)) <= 2.0 / 86400.0, "Default must match local wall time")
	for hour in [12, 0, 6, 18, 3, 23]:
		game.clock_override = {"hour": hour, "minute": 15, "second": 30}
		game.system_clock_sample_msec = -1000
		game._update_daylight(3600)
		var phase := fposmod((hour + 15.0 / 60.0 + 30.0 / 3600.0) / 24.0 - .5, 1.0)
		assert(is_equal_approx(game.day_phase, phase), "Current time must not accelerate with simulation delta")
		assert(is_equal_approx(game.last_night, smoothstep(-.4, .4, -cos(phase * TAU))))
		assert(is_equal_approx(fposmod(game.displayed_school_hour, 24), hour + 15.0 / 60.0 + 30.0 / 3600.0))
	var samples := game.clock_samples
	for frame in 20:
		game._update_daylight(0)
	assert(game.clock_samples == samples, "Do not query the OS clock every rendered frame")
	var choices: HFlowContainer = game.get_node("GameSettings").find_child("TimeChoices", true, false)
	assert(choices.get_child_count() == 4)
	for selected in [0, 1, 2, game.SYSTEM_TIME]:
		var button := choices.get_child(selected) as Button
		button.button_pressed = true
		button.pressed.emit()
		assert(game.time_mode == selected)
		if selected < 2:
			game._update_daylight(4000)
			assert(is_equal_approx(game.last_night, float(selected)))
		var config := ConfigFile.new()
		assert(config.load(game.SETTINGS_PATH) == OK)
		assert(config.get_value("world", "daylight") == selected)
		game.time_mode = -1
		game._load_preferences()
		assert(game.time_mode == selected, "Keep the user's saved manual choice")
	game.clock_override.clear()
	game.system_clock_sample_msec = -1000
	game._update_daylight(0)
	for locale in game.L10n.locales():
		TranslationServer.set_locale(locale)
		await process_frame
		assert(choices.get_child(3).tr(choices.get_child(3).text) == game.tr("Time · Current time"))
		if locale != "en":
			assert(choices.get_child(3).tr(choices.get_child(3).text) != choices.get_child(3).text)
	print("System time: local clock, noon/midnight/dawn/dusk, throttled sampling, all manual choices and saved preferences passed")
	if DisplayServer.get_name() != "headless":
		TranslationServer.set_locale("sv")
		var settings := game.get_node("GameSettings") as AcceptDialog
		var tabs := settings.get_node("SettingsTabs") as TabContainer
		tabs.current_tab = 3
		settings.popup_centered(Vector2i(850, 700))
		for frame in 12: await process_frame
		await RenderingServer.frame_post_draw
		for argument in OS.get_cmdline_user_args():
			if argument.begins_with("--image="):
				assert(root.get_texture().get_image().save_png(argument.trim_prefix("--image=")) == OK)
	game._finish_quit(false)
