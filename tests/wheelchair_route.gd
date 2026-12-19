extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var rider: Dictionary = game.walker_data.filter(func(item): return item.has("chair")).front()
	var actor: Node3D = rider.actor
	var audio = game.vehicle_audio
	audio.wheelchair_travel(rider, 0, .1, .05)
	audio._update_walking_aids(actor.global_position, true)
	var sound: AudioStreamPlayer3D = rider.roll_audio
	assert(sound.playing and sound.stream == audio.loop("res://audio/wheelchair_roll.wav"))
	assert(is_equal_approx(rider.chair.wheels[2].position.x * 2.0, .544))
	audio.wheelchair_travel(rider, 0, 0, .05)
	audio._update_walking_aids(actor.global_position, true)
	assert(not sound.playing)
	var rail: Array[AABB] = game.tram.rail_bounds()
	var hits := {}
	var turns := 0
	var direction: float = rider.direction
	var unsupported := 0
	var fixed: Array[AABB] = game._road_obstacles(game._visible_parked_bounds(), actor)
	var people: Array[AABB] = []
	game._append_pedestrian_obstacles(people,actor)
	for person in people:
		fixed.erase(person)
	fixed.append_array(game.trunk_bounds)
	var area := Rect2(rider.stretch.x - 1, actor.position.z - 1, rider.stretch.y - rider.stretch.x + 2, 2)
	var local: Array[AABB] = []
	for box in fixed:
		if area.intersects(Rect2(box.position.x, box.position.z, box.size.x, box.size.z)):
			local.append(box)
	for frame in 2000:
		game._update_pedestrians(.05,rail)
		if frame == 10:
			audio._update_walking_aids(actor.global_position, true)
			assert(sound.playing and absf(sound.pitch_scale - 1.0) < .001)
			game._toggle_pause()
			assert(not sound.playing)
			game._toggle_pause()
			print("Wheelchair pivot, stop, cruising and pause passed")
		var bounds: AABB = actor.global_transform * rider.chair.BODY_BOUNDS
		bounds.size.y = 1.85
		if direction != rider.direction:
			direction = rider.direction
			turns += 1
		for wheel: Node3D in rider.chair.wheels:
			var p := wheel.global_position
			if absf(game._foot_height(p.x,p.z) - actor.position.y) > .005:
				unsupported += 1
		var obstacles: Array[AABB] = local.duplicate()
		game._append_pedestrian_obstacles(obstacles,actor)
		for obstacle in obstacles:
			if bounds.intersects(obstacle):
				var key := str(obstacle.size)
				hits[key] = hits.get(key,0)+1
	print("Overlaps ", hits, " unsupported ",unsupported," turns ",turns)
	game._finish_quit(false, 0 if hits.is_empty() and unsupported == 0 and turns >= 4 else 1)
