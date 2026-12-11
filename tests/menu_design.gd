extends SceneTree

const Locales := preload("res://l10n/localization.gd")
const About := preload("res://scripts/about_game.gd")
const Style := preload("res://scripts/ui_style.gd")

func _initialize() -> void:
	verify.call_deferred()

func luminance(color: Color) -> float:
	var linear := color.srgb_to_linear()
	return linear.r * .2126 + linear.g * .7152 + linear.b * .0722

func verify() -> void:
	root.size = Vector2i(1280, 800)
	Locales.load_catalogs()
	var theme := Style.create()
	root.theme = theme
	for type in ["Button", "PrimaryAction", "DangerAction", "OptionButton"]:
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			var foreground := theme.get_color("font_color" if state == "normal" else "font_%s_color" % state, type)
			var background := (theme.get_stylebox(state, type) as StyleBoxFlat).bg_color
			var lighter := maxf(luminance(foreground), luminance(background))
			var darker := minf(luminance(foreground), luminance(background))
			assert((lighter + .05) / (darker + .05) >= 4.5, "Menu text needs at least 4.5:1 contrast in every enabled state")
	var about := About.new()
	about.theme = theme
	root.add_child(about)
	var credits := about.add_button("Audio credits", true, "credits")
	for locale in Locales.locales():
		TranslationServer.set_locale(locale)
		about.show_about()
		for frame in 6:
			await process_frame
		assert(about.title == about.tr("About the game"))
		assert(about.ok_button_text == about.tr("Close"))
		assert(about.logo.texture != null)
		assert(about.size.x <= 800 and about.size.y <= 704, "About must fit the 1280x800 menu viewport")
		assert(about.get_ok_button().get_combined_minimum_size().y >= 48)
		for paragraph: Label in about.reading.find_children("*", "Label", true, false):
			assert(paragraph.accessibility_name == about.tr(paragraph.text))
			if locale != "en":
				assert(paragraph.tr(paragraph.text) != paragraph.text, "Every story section must be translated")
		var scroll := about.reading.get_v_scroll_bar()
		assert(scroll.max_value > scroll.page, "Long biography must scroll within the dialog")
		scroll.grab_focus()
		var down := InputEventKey.new()
		down.keycode = KEY_DOWN
		down.pressed = true
		about.push_input(down)
		await process_frame
		assert(about.reading.scroll_vertical > 0, "Biography must scroll with the keyboard")
		for key in [KEY_UP, KEY_END, KEY_HOME, KEY_PAGEDOWN, KEY_PAGEUP]:
			var event := InputEventKey.new()
			event.keycode = key
			event.pressed = true
			about.push_input(event)
			await process_frame
			if key in [KEY_END, KEY_PAGEDOWN]:
				assert(about.reading.scroll_vertical > 0, "End and Page Down must move down the biography")
			else:
				assert(about.reading.scroll_vertical <= 1, "Up, Home and Page Up must restore the top after matching downward movement")
		about.hide()
		about.show_about()
		await process_frame
		assert(about.reading.scroll_vertical == 0, "Reopening About should start at its heading")
		about.hide()
		credits.text = about.tr("Audio credits")
		print("About layout, keyboard scrolling and translation verified: ", locale)
	about.free()
	quit()
