extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func press_key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run() -> void:
	var district = load("res://environment/sickla_udde.tscn").instantiate()
	root.add_child(district)
	await physics_frame
	assert(not district.is_physics_processing())
	district.show_on_foot()
	await physics_frame
	await physics_frame
	assert(district.is_physics_processing())
	var start: Vector2 = district.walker.position
	var direction := start.direction_to(Vector2(10.12, 5.78))
	for key in [KEY_W, KEY_UP, KEY_S, KEY_DOWN, KEY_A, KEY_D]:
		press_key(key, true)
		for frame in 4:
			await physics_frame
		press_key(key, false)
		var offset: Vector2 = district.walker.position - start
		var expected := direction
		if key in [KEY_S, KEY_DOWN]:
			expected = -direction
		if key in [KEY_A, KEY_D]:
			expected = direction.orthogonal() * (1 if key == KEY_A else -1)
		print(OS.get_keycode_string(key), " displacement ", offset.dot(expected))
		assert(offset.dot(expected) > .05)
		district.show_on_foot()
	for i in 100:
		district._walk(direction * 6.4)
	var travelled := start.distance_to(district.walker.position)
	print("Wall stop at ", district.walker.position, " after ", travelled)
	assert(travelled > 5 and travelled < 5.6)
	var walks := [
		[Vector2(-80.97, -122.54), Vector2(-110.285, -137.136)],
		[Vector2(33.08, 142.79), Vector2(77.12, 77.51)],
		[Vector2(56.61, 158.49), Vector2(100.1, 92.9)],
		[Vector2(-105.93, 40.79), Vector2(-58.84, -7.49)],
	]
	for route in walks:
		for side in 2:
			var a: Vector2 = route[side]
			var b: Vector2 = route[1-side]
			var along := a.direction_to(b)
			district.walker.position = a
			for i in ceili(a.distance_to(b) * Engine.physics_ticks_per_second / 6.4):
				district._walk(along * 6.4)
			print("Crossing ", a, " to ", b, " reached ", district.walker.position)
			assert(district.walker.position.distance_to(b) < .15)
	district.walker.position = Vector2(-82.385, 16.65)
	for i in 50:
		district._walk(Vector2(1,1).normalized() * 6.4)
	assert(district.walker.position.distance_to(Vector2(-82.385, 16.65)) < 1.5)
	district.show_overview()
	assert(not district.is_physics_processing())
	district.show_on_foot()
	assert(district.walker.position == start)
	district.show_entrance()
	assert(not district.is_physics_processing())
	print("Sickla Udde street and bridge checks passed.")
	quit()
