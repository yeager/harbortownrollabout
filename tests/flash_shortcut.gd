extends SceneTree
## Run --save, --reload and --reset in separate processes with one fresh test profile.

func _initialize() -> void:
	run.call_deferred()

func press(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var toggle := game.find_child("FlashF1", true, false) as CheckButton
	var args := OS.get_cmdline_user_args()
	var loaded := "--reload" in args
	assert(toggle.button_pressed == loaded)
	assert(game.flash_key == (KEY_F1 if loaded else KEY_L))
	if "--save" in args:
		toggle.button_pressed = true
		print("Saved F1")
		game._finish_quit(false)
		return
	await game._start_game()
	game.set_process(false)
	var labels := {"de":"Lichthupe","en":"Flash headlights","es":"Ráfagas de luces","fi":"Vilkuta kaukovaloja","fr":"Appel de phares","nb":"Lyshorn","sv":"Ljustuta"}
	for locale in labels:
		TranslationServer.set_locale(locale)
		await process_frame
		assert(game.flash_button.text == labels[locale] + (" · F1" if loaded else " · L"), locale)
		assert(toggle.button_pressed == loaded)
	var settings := game.get_node("GameSettings") as Window
	settings.popup_centered()
	await process_frame
	toggle.grab_focus()
	press(KEY_F1 if loaded else KEY_L)
	assert(not game.headlight_flash.lit(), "Settings focus must block the active flash key")
	settings.hide()
	root.gui_release_focus()
	press(KEY_L if loaded else KEY_F1)
	assert(not game.headlight_flash.lit())
	press(KEY_F1 if loaded else KEY_L)
	assert(game.headlight_flash.lit())
	if loaded:
		game.find_child("KeyboardReset", true, false).pressed.emit()
		assert(not toggle.button_pressed and game.flash_key == KEY_L)
		assert(game.flash_button.text == "Ljustuta · L")
	print("Flash shortcut passed across seven locales, loaded F1: ", loaded)
	game._finish_quit(false)
