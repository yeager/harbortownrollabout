extends SceneTree

const LOCALES := ["en", "de", "es", "fi", "fr", "nb", "sv"]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if FileAccess.file_exists("user://preferences.cfg"):
		fail("Run this test with a fresh XDG_DATA_HOME")
		return
	var args := OS.get_cmdline_user_args()
	var startup_locale := args[0] if not args.is_empty() else "sv"
	if startup_locale not in LOCALES:
		fail("Unsupported startup locale: " + startup_locale)
		return
	var config := ConfigFile.new()
	var invalid_saved_language := "--invalid-saved-language" in args
	config.set_value("language", "locale", "zz_ZZ" if invalid_saved_language else startup_locale)
	config.set_value("audio", "volume", 0)
	if config.save("user://preferences.cfg") != OK:
		fail("Could not write startup preferences")
		return

	var music := root.get_node("ThemeMusic") as AudioStreamPlayer
	var splash: Node = load("res://branding/splash.tscn").instantiate()
	root.add_child(splash)
	if not playing_locale(music, startup_locale) or not AudioServer.is_bus_mute(0):
		fail("The splash did not apply the saved language and mute state")
		return
	var progress: ProgressBar = splash.progress_bar
	var status: Label = splash.status_label
	var logo: TextureRect = splash.get_node("Background/Logo")
	var stage := splash.tr("Loading game resources…")
	var estimating := splash.tr("Calculating time remaining…")
	var eta_pattern := splash.tr("About %d s remaining")
	if startup_locale != "en" and (stage == "Loading game resources…" or estimating == "Calculating time remaining…" or eta_pattern == "About %d s remaining"):
		fail("Missing startup translation for " + startup_locale)
		return
	if logo.texture.resource_path.get_file() != "rollabout-%s.png" % startup_locale or status.text != stage + " · " + estimating:
		fail("The splash did not show the localized logo, loading stage and initial ETA for " + startup_locale)
		return
	var steps: Array[float] = [progress.value]
	var render_state := {"building": false, "render_notice": false, "world_frame": false, "completed_early": false, "caption_at_completion": ""}
	var renders_frames := DisplayServer.get_name() != "headless"
	var render_caption := splash.tr("Rendering the first view…")
	var observe_draw := func():
		if not is_instance_valid(progress) or progress.value < 90.0 or progress.value >= 100.0:
			return
		if not status.text.begins_with(render_caption):
			return
		if root.disable_3d:
			var caption_bounds := status.get_global_rect()
			render_state.render_notice = (
				status.get_visible_line_count() == status.get_line_count()
				and caption_bounds.position.y >= logo.get_global_rect().end.y
				and caption_bounds.end.y <= progress.get_global_rect().position.y
			)
		else:
			render_state.world_frame = render_state.render_notice
	if renders_frames:
		RenderingServer.frame_post_draw.connect(observe_draw)
		splash.tree_exiting.connect(func(): RenderingServer.frame_post_draw.disconnect(observe_draw), CONNECT_ONE_SHOT)
	progress.value_changed.connect(func(value: float):
		steps.append(value)
		if value >= 22.0 and value < 100.0 and root.disable_3d:
			render_state.building = true
		if value == 100.0 and renders_frames and not render_state.world_frame:
			render_state.completed_early = true
	)
	# Force the ETA threshold without slowing down resource loading.
	splash.started_at -= 1000
	var eta_parts := eta_pattern.split("%d", true, 1)
	var saw_timed_stage := false
	var startup_playback := music.get_stream_playback()
	music.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	if not music.stream_paused or music.get_stream_playback() != startup_playback:
		fail("Suspending the application did not pause the splash theme in place")
		return
	music.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	if music.stream_paused or music.get_stream_playback() != startup_playback:
		fail("Returning to the application did not resume the splash theme in place")
		return
	var last_theme_position := music.get_playback_position()
	var deadline := Time.get_ticks_msec() + 30000
	while current_scene == null and Time.get_ticks_msec() < deadline:
		await process_frame
		var theme_position := music.get_playback_position()
		if theme_position < last_theme_position:
			fail("The theme playback position moved backward during startup")
			return
		last_theme_position = theme_position
		if is_instance_valid(progress) and progress.value == progress.max_value:
			render_state.caption_at_completion = status.text
		if is_instance_valid(status) and not saw_timed_stage:
			var eta := status.text.get_slice(" · ", 1)
			var seconds := eta.trim_prefix(eta_parts[0]).trim_suffix(eta_parts[1]).to_int()
			saw_timed_stage = seconds > 0 and eta == eta_pattern % seconds
	if current_scene == null:
		fail("The game did not reach the main menu")
		return
	if not render_state.building or render_state.completed_early:
		fail("The splash did not cover the build and remain until the first 3D frame")
		return
	if root.disable_3d:
		fail("The 3D viewport stayed disabled when the main menu opened")
		return
	if invalid_saved_language and (not current_scene.language_preference.is_empty()
			or TranslationServer.get_locale() != startup_locale or not AudioServer.is_bus_mute(0)):
		fail("An invalid saved locale should select system language and preserve the saved mute setting")
		return
	if steps.size() < 3 or steps.back() != 100.0 or not saw_timed_stage:
		fail("Startup did not report intermediate progress, a localized ETA and completion")
		return
	if is_instance_valid(splash) or current_scene.process_mode == Node.PROCESS_MODE_DISABLED or not current_scene.start_button.has_focus():
		fail("The loading screen or its input lock remained when the main menu opened")
		return
	if renders_frames and render_state.caption_at_completion != current_scene.tr("Preparing the main menu…"):
		fail("The completed loading screen still showed a time estimate")
		return
	for index in range(1, steps.size()):
		if steps[index] < steps[index - 1]:
			fail("The startup progress bar moved backward")
			return
	if not music.playing or music.get_stream_playback() != startup_playback or last_theme_position <= 0.0:
		fail("The theme did not advance continuously into the main menu")
		return
	var settings := current_scene.get_node("GameSettings")
	var radio_volume := settings.find_child("RadioVolume", true, false) as HSlider
	var engine_volume := settings.find_child("EnginesVolume", true, false) as HSlider
	if radio_volume == null or engine_volume == null or AudioServer.get_bus_index(music.bus) != 0:
		fail("The theme must route through the master bus independently of radio and engines")
		return
	current_scene.game_volume_slider.value = 50.0
	radio_volume.value = 0.0
	engine_volume.value = 20.0
	if AudioServer.is_bus_mute(0) or not is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(.5)) \
			or not AudioServer.is_bus_mute(AudioServer.get_bus_index("Radio")) \
			or not is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Engines")), linear_to_db(.2)) \
			or music.get_stream_playback() != startup_playback:
		fail("Master, radio and engine controls did not preserve the menu theme independently")
		return

	startup_playback = null
	music.seek(music.stream.get_length() - .15)
	var end_deadline := Time.get_ticks_msec() + 2000
	while music.playing and Time.get_ticks_msec() < end_deadline:
		await process_frame
	if music.playing or current_scene.mode != "menu":
		fail("The original theme must finish naturally while the main menu stays open")
		return
	var next_locale: String = "de" if startup_locale == "en" else "en"
	var language_change_time := Time.get_ticks_msec()
	TranslationServer.set_locale(next_locale)
	await process_frame
	var elapsed_since_change := (Time.get_ticks_msec() - language_change_time) / 1000.0
	if not playing_locale(music, next_locale) or music.get_playback_position() > elapsed_since_change + .1:
		fail("Changing menu language after the theme ends must start the new theme from the beginning")
		return

	for locale in LOCALES:
		TranslationServer.set_locale(locale)
		await process_frame
		if not playing_locale(music, locale):
			fail("Missing or invalid theme playback for " + locale)
			return

	music.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	TranslationServer.set_locale("de")
	await process_frame
	if music.playing or music.stream == null or music.stream.resource_path != "res://audio/theme/de.mp3":
		fail("Changing language in the background should queue the new theme silently")
		return
	music.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	if not playing_locale(music, "de") or music.stream_paused:
		fail("Returning to the menu did not start the queued theme")
		return

	for delay in [.10, .45, .10]:
		current_scene.start_button.pressed.emit()
		await create_timer(delay).timeout
		current_scene.mode = "menu"
		current_scene._refresh_ui()
		var menu_playback := music.get_stream_playback()
		current_scene._refresh_ui()
		await create_timer(.45).timeout
		if not playing_locale(music, "de") or music.get_stream_playback() != menu_playback \
				or not is_equal_approx(music.volume_db, -12.0):
			fail("Repeated menu refresh restarted the theme or an old fade stopped the new playback")
			return
	current_scene.game_volume_slider.value = 0.0
	current_scene.start_button.pressed.emit()
	if not music.playing or not is_equal_approx(music.volume_db, -12.0):
		fail("The theme cut out instead of starting its fade")
		return
	await create_timer(.15).timeout
	if not music.playing or music.volume_db >= -12.0:
		fail("The theme volume did not decrease during the handoff")
		return
	await create_timer(.30).timeout
	if music.playing or music.stream != null:
		fail("The theme did not stop at the end of the fade")
		return
	var initial_position: Vector3 = current_scene.ambulance.global_position
	Input.action_press("ui_up")
	for frame in 60:
		current_scene._process(1.0 / 60.0)
	Input.action_release("ui_up")
	if not AudioServer.is_bus_mute(0) or current_scene.mode != "playing" \
			or current_scene.ambulance.global_position.distance_to(initial_position) < .5 \
			or current_scene.speedometer_kmh <= 0:
		fail("Muted drive failed: mode=%s, mute=%s, motion=%s, km/h=%s" % [current_scene.mode, AudioServer.is_bus_mute(0), current_scene.ambulance.global_position.distance_to(initial_position), current_scene.speedometer_kmh])
		return
	print("Startup progress, ETA and theme verified for %s through the main menu and start of gameplay." % startup_locale)
	current_scene._finish_quit(false)

func playing_locale(music: AudioStreamPlayer, locale: String) -> bool:
	return (
		music.playing and music.stream != null
		and music.stream.resource_path == "res://audio/theme/%s.mp3" % locale
		and music.stream.get_length() > 0 and music.stream.get_length() <= 60
	)

func fail(message: String) -> void:
	printerr(message)
	quit(1)
