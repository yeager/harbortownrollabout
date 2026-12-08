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
	var frames: OptionButton = grid.get_node("frame_limit")
	frames.select(frames.get_item_index(45))
	var selected := frames.get_selected_id()
	for locale in Locales.locales():
		TranslationServer.set_locale(locale)
		await process_frame
		assert(settings.title == game.tr("Settings"))
		assert(settings.ok_button_text == game.tr("Close settings"))
		assert(tabs.get_tab_count() == game.SETTINGS_TABS.size())
		for index in tabs.get_tab_count():
			assert(tabs.get_tab_title(index) == game.tr(game.SETTINGS_TABS[index]))
		assert(frames.get_selected_id() == selected)
		assert(frames.get_item_text(frames.selected) == game.tr("%d FPS") % selected)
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
