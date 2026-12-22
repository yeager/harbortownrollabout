extends SceneTree

const Locales = preload("res://l10n/localization.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var settings: AcceptDialog = game.get_node("GameSettings")
	var tabs: TabContainer = settings.get_node("SettingsTabs")
	var grid: GridContainer = settings.find_child("GraphicsQuality", true, false)
	var capture_button := settings.find_child("RecordPerformanceLog", true, false) as Button
	assert(capture_button != null)
	var frames: OptionButton = grid.get_node("frame_limit")
	var adaptive: OptionButton = grid.get_node("adaptive_resolution")
	var scale: OptionButton = grid.get_node("render_scale")
	var reflections: OptionButton = grid.get_node("sky_reflections")
	reflections.select(reflections.get_item_index(128))
	var sun_shadows: OptionButton = grid.get_node("sun_shadows")
	var short_shadows: int = game.graphics_quality.SUN_SHADOWS_SHORT
	sun_shadows.select(sun_shadows.get_item_index(short_shadows))
	frames.select(frames.get_item_index(45))
	adaptive.select(adaptive.get_item_index(1))
	scale.select(scale.get_item_index(75))
	var dlss: OptionButton = settings.find_child("DLSSQuality", true, false)
	assert(dlss != null)
	var preferences := ConfigFile.new()
	preferences.set_value("other", "keep", "untouched")
	assert(preferences.save("user://graphics.cfg") == OK)
	dlss.select(2)
	dlss.item_selected.emit(2)
	assert(preferences.load("user://graphics.cfg") == OK)
	assert(preferences.get_value("harbortown", "dlss_quality") == "performance")
	assert(preferences.get_value("other", "keep") == "untouched")
	assert(not preferences.has_section_key("harbortown", "upscaler"))
	var selected := frames.get_selected_id()
	for locale in Locales.locales():
		TranslationServer.set_locale(locale)
		await process_frame
		assert(dlss.selected == 2)
		for index in preload("res://scripts/graphics_dlss.gd").QUALITY_CAPTIONS.size():
			assert(dlss.get_item_text(index) == game.tr(preload("res://scripts/graphics_dlss.gd").QUALITY_CAPTIONS[index]))
		assert(settings.title == game.tr("Settings"))
		assert(settings.ok_button_text == game.tr("Close settings"))
		assert(capture_button.text == game.tr("Record 30-second performance log"))
		var folder_button := settings.find_child("OpenPerformanceLogFolder", true, false) as Button
		assert(folder_button != null and folder_button.text == game.tr("Open log folder"))
		assert(folder_button.tooltip_text == ProjectSettings.globalize_path("user://"))
		var capture_path := settings.find_child("PerformanceLogPath", true, false) as Label
		assert(capture_path.text == game.tr("Log will be saved here: %s") % ProjectSettings.globalize_path("user://performance-capture.csv"))
		game._set_performance_log_status(capture_path, "folder_failed")
		assert(capture_path.text == game.tr("Could not open log folder. Path: %s") % ProjectSettings.globalize_path("user://performance-capture.csv"))
		game._set_performance_log_status(capture_path, "ready")
		assert(tabs.get_tab_count() == game.SETTINGS_TABS.size())
		for index in tabs.get_tab_count():
			assert(tabs.get_tab_title(index) == game.tr(game.SETTINGS_TABS[index]))
			assert((tabs.get_tab_control(index) as ScrollContainer).horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED)
		assert(frames.get_selected_id() == selected)
		assert(frames.get_item_text(frames.selected) == game.tr("%d FPS") % selected)
		assert(adaptive.get_selected_id() == 1 and adaptive.get_item_text(adaptive.selected) == game.tr("On"))
		assert(adaptive.get_item_text(adaptive.get_item_index(0)) == game.tr("Off"))
		assert(scale.get_selected_id() == 75 and scale.get_item_text(scale.selected) == game.tr("%d%%") % 75)
		assert(reflections.get_selected_id() == 128)
		assert(reflections.get_item_text(reflections.selected) == game.tr("Low"))
		assert(reflections.get_item_text(reflections.get_item_index(256)) == game.tr("High"))
		assert(sun_shadows.get_selected_id() == short_shadows)
		assert(sun_shadows.get_item_text(sun_shadows.selected) == game.tr("Short range"))
		for control: Control in settings.find_children("*", "Control", true, false):
			if control.has_meta("settings_accessibility_key"):
				assert(control.accessibility_name == game.tr(control.get_meta("settings_accessibility_key")))
			if control.has_meta("settings_tooltip"):
				assert(control.tooltip_text == game.tr(control.get_meta("settings_tooltip")))
				assert(control.accessibility_description == control.tooltip_text)
			if control.has_meta("settings_percentage_slider"):
				var slider: HSlider = control.get_node(control.get_meta("settings_percentage_slider"))
				assert(control.text == game.tr("%d%%") % int(slider.value))
		print("Settings language verified: ", locale)
	game._finish_quit(false)
