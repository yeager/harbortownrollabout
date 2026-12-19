extends SceneTree
## Drive through a wet lane with the normal traffic, motor, rain and radio mix.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(1) # Police car with a selectable cockpit.
	await game._start_game()
	game.set_process(false)
	var outside := game.weather.rain_audio.stream as AudioStreamWAV
	assert(outside.stereo and outside.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	assert(outside.loop_begin == 0 and outside.loop_end == outside.mix_rate * 12)
	game.weather.season_setting = 2
	game.weather.weather_setting = 2
	for second in 100:
		game.weather.tick(1.0)
	game.sound_on = true
	game.radio_enabled = true
	game._sync_radio()
	game._process(.016)
	var vehicle: Node3D = game.ambulance
	var water = game.street_puddles
	var target := Vector3.INF
	for pool: AABB in water.pools:
		var c := pool.get_center()
		if c.z > 1.5 and c.z < 3 and c.x > -45 and c.x < -10:
			target = c
			break
	if not target.is_finite():
		printerr("No test puddle on the west approach")
		game._finish_quit(false, 1)
		return
	vehicle.rotation.y = -PI/2
	var wheel: Node3D = game.player_wheels[0]
	vehicle.global_position += target - wheel.global_position - Vector3.RIGHT * 12
	vehicle.global_position.y = 0.0
	game._toggle_camera_view()
	assert(game.cockpit_view)
	game.speed = 16.0
	var before := AudioEffectCapture.new()
	var after := AudioEffectCapture.new()
	before.buffer_length = 8.0
	after.buffer_length = 8.0
	var last := AudioServer.get_bus_effect_count(0) + 1
	AudioServer.add_bus_effect(0, before, 0)
	AudioServer.add_bus_effect(0, after)
	var splash := false
	var motor := false
	var traffic := false
	var radio := false
	var rain := false
	var simultaneous := false
	var started := Time.get_ticks_usec()
	var previous := started
	while Time.get_ticks_usec() - started < 3500000:
		await process_frame
		var now := Time.get_ticks_usec()
		var delta := minf((now - previous) / 1000000.0, .05)
		previous = now
		game._process(delta)
		if water.player.playing:
			if not splash:
				print("First splash at ", vehicle.position, " speed ", game.speed, " gain ", water.player.volume_db)
			splash = true
			motor = vehicle.get_meta("motor_player").playing
			rain = game.weather.rain_audio.playing and game.weather.roof_audio.playing
			radio = game.radio.playing
			traffic = false
			for actor in game.traffic_data:
				if is_instance_valid(actor.get("motor_player")) and actor.motor_player.playing:
					traffic = true
			simultaneous = simultaneous or (motor and rain and radio and traffic)
	print("Captured ", before.get_frames_available(), " ", after.get_frames_available(), " discarded ", before.get_discarded_frames(), " ", after.get_discarded_frames())
	print("Motor ", motor, " traffic ", traffic, " rain ", rain, " radio ", radio, " splash ", splash)
	var valid := splash and simultaneous
	for capture: AudioEffectCapture in [before, after]:
		var frames := capture.get_buffer(capture.get_frames_available())
		var peak := 0.0
		var energy := 0.0
		for frame in frames:
			energy += frame.length_squared() * .5
			peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
		var rms := sqrt(energy / maxi(1, frames.size()))
		print("Before" if capture == before else "After", " limiter RMS %.2f dBFS peak %.2f dBFS" % [linear_to_db(rms), linear_to_db(peak)])
		valid = valid and rms > .001 and capture.get_discarded_frames() == 0
		if capture == after:
			valid = valid and peak < 1.0
			if "--save-preview" in OS.get_cmdline_user_args():
				valid = preload("res://tests/audio_preview.gd").save(frames, "user://rain-drive.wav") == OK and valid
	# Removing one effect can reset the other capture. Read both buffers first.
	AudioServer.remove_bus_effect(0, last)
	AudioServer.remove_bus_effect(0, 0)
	var roof: AudioStreamPlayer = game.weather.roof_audio
	assert(roof.playing and roof.stream.stereo)
	var cab_level: float = game.weather.rain_audio.volume_db
	game._toggle_camera_view()
	for frame in 40:
		game._process(1.0/60)
	assert(not roof.playing and game.weather.rain_audio.volume_db > cab_level)
	game._toggle_camera_view()
	game._process(.05)
	assert(roof.playing)
	game.paused = true
	assert(not roof.playing and not game.weather.rain_audio.playing)
	game.paused = false
	game.weather.intensity = Vector2.DOWN
	game.weather.update_rain_audio(1.0, true, false, true)
	assert(not roof.playing)
	game.weather.intensity = Vector2.RIGHT
	game.weather.update_rain_audio(1.0, true, true, true)
	assert(not roof.playing)
	await check_weather_mute(game)
	game._finish_quit(false, int(not valid))

func check_weather_mute(game) -> void:
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for source in game.find_children("*", kind, true, false):
			source.stop()
	game.weather.season = 4
	game.weather.wind_load = .9
	game.weather.intensity = Vector2.RIGHT
	game.weather.update_rain_audio(2.0, true, false, true)
	var sources := [game.weather.rain_audio, game.weather.roof_audio, game.weather.winter_wind]
	for source in sources:
		assert(source.playing and source.bus == &"Traffic and radio")
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 1.0
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, tap)
	var energies: Array[float] = []
	for volume in [100.0, 0.0, 100.0]:
		game._apply_channel_volume("Traffic and radio", volume)
		await create_timer(.15).timeout
		tap.clear_buffer()
		await create_timer(.25).timeout
		var energy := 0.0
		for sample in tap.get_buffer(tap.get_frames_available()):
			energy += sample.length_squared()
		energies.append(energy)
		assert(tap.get_discarded_frames() == 0)
	print("Weather audible/muted/restored energy ", energies)
	assert(energies[0] > .01 and energies[1] < .000001 and energies[2] > .01)
	AudioServer.remove_bus_effect(0, slot)
	game.mode = "menu"
	for source in sources:
		assert(not source.playing)
	game.mode = "playing"
	game._update_weather_audio(2.0, false, true)
	for source in sources:
		assert(source.playing)
