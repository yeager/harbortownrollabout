extends AcceptDialog

const Locales := preload("res://l10n/localization.gd")
const GAME_STORY := "Explore Harbor Town with Axel and Alma. Walk along the canal, take the tram or drive a tow truck to help a neighbour. You choose where to go next."
const FAMILY_STORY := "My name is Daniel Nylander. I made this game for my children, who have autism and a language disorder. I wanted them to have a town they could explore at their own pace. That is why you can choose a vehicle by its picture and read what people say in speech bubbles."
const AUTHOR_STORY := "I live in Hammarby Sjöstad in Stockholm and work in IT security. In my spare time, I translate free software and documentation into Swedish. Since the early 2000s, I have contributed to projects such as GNU, GNOME, Debian and Ubuntu."
var logo := TextureRect.new()
var version := Label.new()
var reading := ScrollContainer.new()

func _ready() -> void:
	name = "AboutGame"
	get_label().hide()
	get_ok_button().theme_type_variation = "PrimaryAction"
	var body := VBoxContainer.new()
	body.name = "AboutContent"
	body.custom_minimum_size = Vector2(600, 440)
	body.add_theme_constant_override("separation", 20)
	add_child(body)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 20)
	body.add_child(header)
	logo.custom_minimum_size = Vector2(144, 82)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(logo)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(identity)
	var heading := _label("Harbor Town Rollabout", "MenuTitle")
	heading.custom_minimum_size.x = 320
	identity.add_child(heading)
	var byline := _label("Created by Daniel Nylander", "MutedText")
	byline.custom_minimum_size.x = 320
	identity.add_child(byline)
	body.add_child(HSeparator.new())
	reading.name = "AboutReading"
	reading.custom_minimum_size.y = 270
	reading.size_flags_vertical = Control.SIZE_EXPAND_FILL
	reading.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	reading.follow_focus = true
	reading.get_v_scroll_bar().focus_mode = Control.FOCUS_ALL
	reading.get_v_scroll_bar().gui_input.connect(_scroll_reading)
	body.add_child(reading)
	var story := VBoxContainer.new()
	story.name = "AboutStory"
	story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story.add_theme_constant_override("separation", 12)
	reading.add_child(story)
	for section in [["A town to explore at your own pace", GAME_STORY], ["Behind the game", FAMILY_STORY], ["About Daniel", AUTHOR_STORY]]:
		story.add_child(_label(section[0], "SectionTitle"))
		var paragraph := _label(section[1])
		paragraph.accessibility_name = tr(section[1])
		story.add_child(paragraph)
	var footer := HBoxContainer.new()
	body.add_child(footer)
	var website := LinkButton.new()
	website.text = "www.danielnylander.se"
	website.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	website.add_theme_color_override("font_color", preload("res://scripts/ui_style.gd").ACCENT)
	website.pressed.connect(func(): OS.shell_open("https://www.danielnylander.se/"))
	footer.add_child(website)
	footer.add_spacer(false)
	version.theme_type_variation = "MutedText"
	footer.add_child(version)
	about_to_popup.connect(_refresh)
	_refresh()

func _label(key: String, variation := "") -> Label:
	var label := Label.new()
	label.text = key
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label

func _scroll_reading(event: InputEvent) -> void:
	var step := 32.0
	var bar := reading.get_v_scroll_bar()
	if event.is_action_pressed("ui_down", true):
		bar.value += step
	elif event.is_action_pressed("ui_up", true):
		bar.value -= step
	elif event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_PAGEDOWN: bar.value += bar.page * .85
			KEY_PAGEUP: bar.value -= bar.page * .85
			KEY_HOME: bar.value = 0
			KEY_END: bar.value = bar.max_value
			_: return
	else:
		return
	bar.accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()

func _refresh() -> void:
	title = tr("About the game")
	ok_button_text = tr("Close")
	logo.texture = Locales.logo(TranslationServer.get_locale())
	logo.accessibility_name = tr("Harbor Town Rollabout")
	version.text = tr("Version %s") % ProjectSettings.get_setting("application/config/version")
	reading.get_v_scroll_bar().accessibility_name = tr("About the game")
	for paragraph: Label in reading.find_children("*", "Label", true, false):
		paragraph.accessibility_name = tr(paragraph.text)
	reading.scroll_vertical = 0

func show_about() -> void:
	popup_centered_clamped(Vector2i(700, 620), .88)
	get_ok_button().grab_focus.call_deferred()
