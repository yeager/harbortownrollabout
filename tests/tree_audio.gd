extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game._change_seat()
	game.last_night = 0
	game.weather.season = 2
	game.weather.intensity.x = 0
	game.walker.position = game.bird_perches[0] - Vector3.UP * 3
	game.weather.wind_load = .45
	game._update_tree_audio(4, false)
	var leaves: AudioStreamPlayer = game.leaf_rustle
	assert(leaves.playing and leaves.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	var breeze := leaves.volume_db
	game.weather.wind_load = .96
	game._update_leaf_audio(1, false)
	assert(leaves.volume_db > breeze)
	var strong := leaves.volume_db
	game.walker.position += Vector3.UP * 14
	game._update_leaf_audio(1, false)
	assert(leaves.playing and leaves.volume_db < strong)
	game.walker.position -= Vector3.UP * 14
	game.weather.wind_load = .06
	game._update_leaf_audio(1, false)
	assert(not leaves.playing)
	game.weather.wind_load = .8
	game._update_leaf_audio(1, false)
	assert(leaves.playing)
	game.paused = true
	game._update_leaf_audio(.01, false)
	assert(not leaves.playing)
	game.paused = false
	game._update_tree_audio(16, false)
	var bird: AudioStreamPlayer3D = game.songbird
	var valid: bool = bird.playing and bird.global_position in game.bird_perches
	var first := bird.stream
	game._update_tree_audio(1, false)
	valid = valid and first == bird.stream
	game._update_tree_audio(16, false)
	valid = valid and first != bird.stream and bird.stream in game.BIRD_CALLS
	for state in ["night", "winter", "rain", "shelter", "far"]:
		game.last_night = 0
		game.weather.season = 3
		game.weather.intensity.x = 0
		game._update_tree_audio(31, false)
		valid = valid and bird.playing and game.bird_delay >= 12
		game.last_night = 1 if state == "night" else 0
		game.weather.season = 4 if state == "winter" else 3 if state == "night" else 2
		game.weather.intensity.x = 1 if state == "rain" else 0
		if state == "far":
			game.walker.position = Vector3(900, 0, 900)
		game._update_tree_audio(30, state == "shelter")
		valid = valid and not bird.playing
		assert(leaves.playing == (state in ["night", "rain"]))
	game.walker.position = game.bird_perches[0] - Vector3.UP * 3
	game.weather.season = 2
	game.last_night = 1
	for state in ["rain", "shelter", "pause", "winter", "day"]:
		game._update_tree_audio(16, false)
		assert(bird.playing and bird.stream == game.CRICKET_CALL)
		var point := bird.global_position
		assert(is_equal_approx(point.y, game._surface_height(point.x, point.z) + .18))
		assert(game.bird_delay >= 5 and game.bird_delay <= 12)
		game.weather.intensity.x = .2 if state == "rain" else 0
		game.paused = state == "pause"
		game.weather.season = 4 if state == "winter" else 2
		game.last_night = 0 if state == "day" else 1
		game._update_tree_audio(.1, state == "shelter")
		assert(not bird.playing)
		game.weather.intensity.x = 0
		game.paused = false
		game.weather.season = 2
	game._update_tree_audio(16, false)
	assert(bird.playing and bird.stream in game.BIRD_CALLS)
	game.walker.hide()
	game.ambulance.show()
	game.cockpit_view = true
	game.ambulance.position = game.bird_perches[0] - Vector3.UP * 3
	game.vehicle_index = game.POLICE_MOTORCYCLE
	game._update_tree_audio(31, false)
	var bike_bird := bird.volume_db
	var bike_leaves := leaves.volume_db
	var phrase := bird.stream
	var perch := bird.global_position
	game.vehicle_index = 0
	game._update_tree_audio(.05, false)
	assert(bird.volume_db < bike_bird and bird.volume_db > bike_bird - 10.0)
	game._update_tree_audio(.25, false)
	assert(bird.playing and bird.stream == phrase and bird.global_position == perch)
	assert(is_equal_approx(bike_bird - bird.volume_db, 10.0))
	assert(is_equal_approx(bike_leaves - leaves.volume_db, 11.0))
	game.weather.intensity.x = .25
	game._update_tree_audio(.1, false)
	assert(is_equal_approx(bike_bird - bird.volume_db, 13.0))
	game.weather.intensity.x = 0
	game.last_night = 1
	game._update_tree_audio(16, false)
	assert(bird.stream == game.CRICKET_CALL)
	var cabin_cricket := bird.volume_db
	game.vehicle_index = game.POLICE_MOTORCYCLE
	game._update_tree_audio(.25, false)
	assert(bird.playing and is_equal_approx(bird.volume_db - cabin_cricket, 10.0))
	game.vehicle_index = 0
	game.last_night = 0
	game.weather.season = 4
	game.weather.wind_load = .55
	game.weather.update_rain_audio(1, true, false)
	game._update_leaf_audio(1, false)
	var gust: AudioStreamPlayer = game.weather.winter_wind
	assert(gust.playing and gust.stream.loop and not leaves.playing)
	var mild := gust.volume_db
	var pitch := gust.pitch_scale
	game.weather.wind_load = .94
	game.weather.update_rain_audio(1, true, false)
	assert(gust.volume_db > mild and gust.pitch_scale > pitch)
	var outdoor := gust.volume_db
	game.weather.update_rain_audio(1, true, true)
	assert(is_equal_approx(gust.volume_db, outdoor - 15.0))
	game.weather.update_rain_audio(1, true, false, true)
	assert(is_equal_approx(gust.volume_db, outdoor - 15.0))
	game.paused = true
	assert(not gust.playing)
	game.paused = false
	game.weather.update_rain_audio(1, true, false)
	assert(gust.playing)
	game.weather.wind_load = .1
	game.weather.update_rain_audio(1, true, false)
	assert(not gust.playing)
	game.weather.wind_load = .94
	game.weather.update_rain_audio(1, true, false)
	game.weather.season = 1
	game.weather.update_rain_audio(1, true, false)
	assert(not gust.playing)
	print("Tree audio ", valid, " perches ", game.bird_perches.size())
	game._finish_quit(false, int(not valid))
