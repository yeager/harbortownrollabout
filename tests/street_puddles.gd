extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	check_wheel_sweep()
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.weather.season_setting = 2
	game.weather.weather_setting = 2
	for second in 100:
		game.weather.tick(1.0)
	game._process(.016)
	var original: Transform3D = game.ambulance.global_transform
	for crossing: Vector3 in game.tram.crossing_centers():
		var axis := Vector3.RIGHT if is_zero_approx(crossing.z) else Vector3.BACK
		for direction in [1, -1]:
			var hits := 0
			for i in 121:
				var previous: Transform3D = game.ambulance.global_transform
				game.ambulance.global_transform = Transform3D(Basis.looking_at(axis), crossing + axis * ((i-60)*.15*direction))
				if i > 0 and game.vehicle_audio.cross_rails(game, previous, .025):
					hits += 1
			print("Rail impacts ", crossing, " direction ", direction, " count ", hits)
			if hits != 8 or not game.vehicle_audio.rail_contact.playing:
				game._finish_quit(false, 1)
				return
			assert(not game.vehicle_audio.cross_rails(game, game.ambulance.global_transform, .1))
	if "--save-preview" in OS.get_cmdline_user_args():
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 5.0
		var slot := AudioServer.get_bus_effect_count(0)
		AudioServer.add_bus_effect(0, capture)
		var center: Vector3 = game.tram.crossing_centers()[0]
		for i in 121:
			var before: Transform3D = game.ambulance.global_transform
			game.ambulance.global_transform = Transform3D(Basis.looking_at(Vector3.RIGHT), center + Vector3.RIGHT*((i-60)*.15))
			if i > 0:
				game.vehicle_audio.cross_rails(game, before, .025)
			await create_timer(.025).timeout
		var frames := capture.get_buffer(capture.get_frames_available())
		var saved := preload("res://tests/audio_preview.gd").save(frames, "user://rail-pass.wav")
		assert(saved == OK and capture.get_discarded_frames() == 0)
		AudioServer.remove_bus_effect(0, slot)
	game.ambulance.global_transform = original
	var water = game.street_puddles
	print("Puddles ", water.pools.size(), " fill ", water.fill, " wheels ", game.player_wheels.size())
	var valid: bool = water.visible and not game.player_wheels.is_empty() and not water.pools.is_empty()
	if valid:
		var center: Vector3 = water.pools[0].get_center()
		for pool: AABB in water.pools:
			var c := pool.get_center()
			if absf(c.z) < 4 and c.x > -45 and c.x < -10:
				center = c
				break
		print("Testing ", center)
		check_passing_car(game, center, game.tram.road_cars[0])
		check_passing_car(game, center, game.traffic_data[0])
		var checked := {}
		for item in game.traffic_data:
			var kind := "scooter" if item.has("scooter") else "bike" if item.get("pedals") != null else ""
			if kind != "" and not checked.has(kind):
				check_passing_car(game, center, item)
				checked[kind] = true
		assert(checked.size() == 2)
		var wheel: Node3D = game.player_wheels[0]
		var wheels: Array[Node3D] = [wheel]
		var vehicle: Node3D = game.ambulance
		vehicle.global_position += center - wheel.global_position
		vehicle.global_position.y = 0
		var pose := vehicle.global_transform
		var start := pose.translated(Vector3.LEFT * 3)
		valid = water.drive(start, pose, wheels, .2) and water.player.playing
		valid = valid and not water.drive(pose, pose, wheels, .4)
		valid = valid and not water.drive(pose.translated(Vector3.RIGHT * .1), pose, wheels, .01)
		var fast: float = water.player.volume_db
		valid = valid and water.drive(pose.translated(Vector3.RIGHT * 3), pose, wheels, 1.0)
		valid = valid and water.player.volume_db < fast
		var rail: AudioStreamPlayer = game.vehicle_audio.rail_contact
		rail.play()
		assert(water.player.playing and rail.playing)
		game._toggle_pause()
		assert(game.paused and not water.player.playing and not rail.playing)
		assert(water.cooldown == 0.0 and game.vehicle_audio.rail_cooldown == 0.0)
		game._toggle_pause()
		assert(not game.paused and not water.player.playing and not rail.playing)
		vehicle.global_position += Vector3.LEFT * 8
		if DisplayServer.get_name() != "headless":
			game.camera.global_position = center + Vector3(3, 3, 5)
			game.camera.look_at(center)
			for i in 4:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://puddles.png")
		vehicle.global_transform = pose
		assert(water.drive(start, pose, wheels, .2))
		game._change_seat()
		game.vehicle_audio.update(game, .016)
		assert(game.walker.visible and not water.player.playing)
		var damp := center + Vector3.RIGHT * 3.0
		assert(not water.underfoot(damp))
		game._play_footstep(false, .7, false, damp)
		assert(game.footstep.stream in game.WET_STEPS)
		var first: AudioStream = game.footstep.stream
		game._play_footstep(false, 1.0, true, damp)
		assert(game.footstep.stream in game.WET_STEPS and game.footstep.stream != first)
		game._play_footstep(true, .7, false, damp)
		assert(game.footstep.stream in game.SNOW_STEPS)
		game.walker.position = center
		for alma in [false, true]:
			game.play_as_alma = alma
			game._apply_player_appearance()
			var contacts := 0
			for frame in 120:
				var previous: AudioStream = game.footstep.stream
				game._animate_steps(game.walker, 1.5 / 60.0, 1.0 / 60.0)
				if previous != game.footstep.stream:
					contacts += 1
					valid = valid and game.footstep.stream in game.PUDDLE_STEPS
			print("Puddle contacts ", contacts, " Alma ", alma)
			valid = valid and contacts >= 3
		valid = valid and not water.underfoot(center + Vector3.UP)
		for state in [Vector3(1,1,0), Vector3.ZERO]:
			water.update_weather(state.x, state.y, state.z)
			game._play_footstep(false, .7, false, center)
			valid = valid and game.footstep.stream in game.DRY_STEPS
			valid = valid and not water.visible and not water.drive(start, pose, wheels, .5)
	print("Puddle checks ", valid)
	game._finish_quit(false, int(not valid))

func check_passing_car(game, center: Vector3, car: Dictionary) -> void:
	var water = game.street_puddles
	var actor: Node3D = car.actor
	var saved := actor.global_transform
	var shown := actor.visible
	actor.show()
	actor.global_transform = Transform3D(Basis.looking_at(Vector3.RIGHT), center)
	actor.global_position += center - car.wheels[0].global_position
	actor.global_position.y = 0.0
	var end := actor.global_transform
	for distance in [100.0, 0.0]:
		var listener: Vector3 = center + Vector3.RIGHT * distance
		actor.global_transform = end.translated(Vector3.LEFT * 3)
		water.traffic(game, listener, false, .2)
		water.traffic(game, listener, true, .2)
		actor.global_transform = end
		water.traffic(game, listener, true, .2)
		if distance > 0:
			for source in water.passing_sounds:
				assert(not source.playing)
	assert(water.passing_sounds.size() == 1)
	var sound: AudioStreamPlayer3D = water.passing_sounds[0]
	assert(sound.playing and sound.global_position.distance_to(center) < 2.0)
	assert(water.cooldown == 0.0 and not water.player.playing)
	assert(water.drive(end.translated(Vector3.LEFT * 3), end, car.wheels, .2))
	assert(water.player.playing and sound.playing)
	if car.has("scooter") or car.get("pedals") != null:
		assert(is_equal_approx(sound.pitch_scale, water.player.pitch_scale * 1.32))
		assert(is_equal_approx(sound.volume_db, water.player.volume_db - 14.0))
	var outside_db := sound.volume_db
	var own_db: float = water.player.volume_db
	water.traffic(game, center, true, .1, 12.0)
	assert(is_equal_approx(sound.volume_db, outside_db - 12.0))
	assert(water.player.volume_db == own_db)
	water.traffic(game, center, true, .1)
	assert(is_equal_approx(sound.volume_db, outside_db))
	water.player.stop()
	water.cooldown = 0.0
	water.traffic(game, center, false, .2)
	assert(not sound.playing and water.previous_traffic.is_empty())
	water.update_weather(0, 0, 0)
	water.traffic(game, center, true, .2)
	assert(water.previous_traffic.is_empty())
	water.update_weather(1, 0, 1)
	actor.global_transform = saved
	actor.visible = shown

# At 24 m/s a slow frame can span the whole puddle. The shallow chord
# lies between the old point samples, across the boundary of two grid cells.
func check_wheel_sweep() -> void:
	var water := preload("res://scripts/street_puddles.gd").new()
	root.add_child(water)
	water.update_weather(1, 0, 1)
	var pool := AABB(Vector3(2.75, 0, 7.38), Vector3(2.5, 0, 1.24))
	water.cells[Vector2i(0, 0)] = [pool]
	water.cells[Vector2i(0, 1)] = [pool]
	var wheel := Node3D.new()
	root.add_child(wheel)
	var wheels: Array[Node3D] = [wheel]
	for direction: int in [-1, 1]:
		for offset: float in [1.0, 1.1, -1.3, 1.3]:
			var center := pool.get_center() + Vector3.RIGHT * offset
			var step := Vector3.BACK * direction * 2.4
			wheel.position = center + step
			var start := Transform3D(Basis.IDENTITY, center - step)
			water.cooldown = 0.0
			water.player.stop()
			var hit := water.drive(start, wheel.global_transform, wheels, .2)
			assert(hit == (offset == 1.0) and water.player.playing == hit)
	wheel.free()
	water.free()
