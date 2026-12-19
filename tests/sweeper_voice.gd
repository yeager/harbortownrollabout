extends SceneTree

func _initialize() -> void:
	create_timer(80).timeout.connect(func(): quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.SWEEPER)
	await game._start_game()
	game.set_process(false)
	var phone = game.phone
	phone.handset.show()
	for locale in ["sv", "fr", "en"]:
		TranslationServer.set_locale(locale)
		game._update_mission_marker()
		game._refresh_dispatch()
		var marker = game.mission_marker.get_node("MissionLabel")
		assert(marker.text == tr("Sweep the leaves"))
		if locale == "sv":
			assert(marker.text == "Sopa upp löven")
		assert(phone.current_job == "Sweep the leaves")
		assert(phone.repeat_job.visible)
		phone.repeat_job.pressed.emit()
		assert(phone.job_voice.playing)
		assert(phone.job_voice.stream.get_list_stream(0).resource_path.ends_with(
			locale + "_" + phone.current_job.md5_text() + ".ogg"))
		phone.job_voice.stop()
	print("Sweeper marker, phone and playback passed in Swedish, French and English")
	game._finish_quit(false)
