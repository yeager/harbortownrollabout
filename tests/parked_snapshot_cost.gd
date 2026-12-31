extends SceneTree

class Probe extends "res://scripts/main.gd":
	var uncached := false

	func _visible_parked_bounds(include_ground_container := true) -> Array[AABB]:
		if not uncached:
			return super._visible_parked_bounds(include_ground_container)
		# Preserve the preallocated loop from 6e9471ab for paired driving runs.
		var bounds: Array[AABB] = []
		bounds.resize(parked_cars.size())
		var count := 0
		var slot := -1
		for car in parked_cars:
			slot += 1
			if car.visible:
				bounds[count] = car.transform * parked_local_bounds[slot]
				count += 1
		bounds.resize(count)
		if include_ground_container and container_jobs.on_ground():
			bounds.append(container_jobs.ground_bounds())
		return bounds

	func measure_drive(flip: bool) -> void:
		set_physics_process(false)
		time_mode = 0
		_update_daylight(0.0)
		ui.hide()
		process_mode = Node.PROCESS_MODE_DISABLED
		mouse_gas = true
		var samples := [[], []]
		var calls := 0
		for step in 1210:
			uncached = ([true,false,false,true,false,true,true,false][posmod(step-10,8)] != flip)
			var start := Time.get_ticks_usec()
			_process(1.0/60)
			var elapsed := Time.get_ticks_usec() - start
			if step >= 10:
				samples[0 if uncached else 1].append(elapsed)
			if step % 60 == 0:
				assert(reference() == super._visible_parked_bounds())
				calls += 1
		print("Drive checks ", calls, " flipped ", flip)
		for index in 2:
			var times: Array = samples[index]
			times.sort()
			assert(times.size() == 600)
			print(["Uncached", "Cached"][index], " median/p95/total us ",
					[(times[299] + times[300]) * .5, times[569], times.reduce(func(a,b): return a+b)])

	func reference(include_ground_container := true) -> Array[AABB]:
		var bounds: Array[AABB] = []
		for i in parked_cars.size():
			var car := parked_cars[i]
			if car.visible:
				bounds.append(car.transform * parked_local_bounds[i])
		if include_ground_container and container_jobs.on_ground():
			bounds.append(container_jobs.ground_bounds())
		return bounds

	func measure() -> void:
		assert(not parked_cars.is_empty())
		var earlier := _visible_parked_bounds()
		var original := earlier.duplicate()
		for car in parked_cars:
			var start := car.transform
			var shown := car.visible
			car.visible = true
			car.rotate_y(.43)
			car.position.x += 8
			assert(reference() == _visible_parked_bounds())
			car.hide()
			assert(reference() == _visible_parked_bounds())
			car.transform = start
			car.visible = shown
		assert(earlier == original and earlier == _visible_parked_bounds())
		# Consecutive reads in one tick must include every relocation and equipment change.
		var index := 0
		while not parked_cars[index].visible:
			index += 1
		var body := parked_cars[index]
		var pose := body.transform
		var local := parked_local_bounds[index]
		body.position.x += 8.0
		assert(_visible_parked_bounds() == reference() and _visible_parked_bounds() != original)
		body.rotate_y(.4)
		assert(_visible_parked_bounds() == reference())
		body.transform = pose
		assert(_visible_parked_bounds() == original)
		_set_parked_footprint(index, local.grow(.5))
		assert(_visible_parked_bounds() == reference() and _visible_parked_bounds() != original)
		_set_parked_footprint(index, local)
		var scratch := _visible_parked_bounds()
		scratch[0] = AABB()
		scratch.append(AABB())
		assert(_visible_parked_bounds() == original and earlier == original)
		var visibility: Array[bool] = []
		for car in parked_cars:
			visibility.append(car.visible)
			car.hide()
		assert(_visible_parked_bounds(false).is_empty())
		for i in parked_cars.size():
			parked_cars[i].visible = i % 2 == 0
		assert(reference(false) == _visible_parked_bounds(false))
		for car in parked_cars:
			car.show()
		assert(_visible_parked_bounds(false).size() == parked_cars.size())
		assert(reference(false) == _visible_parked_bounds(false))
		for i in parked_cars.size():
			parked_cars[i].visible = visibility[i]
		assert(earlier == original and earlier == _visible_parked_bounds())
		container_jobs.restore_checkpoint(self, "done")
		assert(container_jobs.on_ground())
		for x in [-200.0, 18.5]:
			container_jobs.cargo.position = Vector3(x, 0, 2.35)
			assert(reference() == _visible_parked_bounds())
			assert(_visible_parked_bounds(false) == original)
		container_jobs.reset()
		assert(_visible_parked_bounds() == original)
		var samples := [[], []]
		for mode in [0,1,1,0,1,0,0,1]:
			var start := Time.get_ticks_usec()
			for i in 2000:
				if mode:
					_visible_parked_bounds()
				else:
					reference()
			samples[mode].append((Time.get_ticks_usec() - start) / 2000.0)
		print("Fleet ", parked_cars.size(), " reference and revised us ", samples)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var drive := "--drive" in OS.get_cmdline_user_args()
	if drive:
		seed(74)
	var game := Probe.new()
	if drive:
		game.name = "AxelsUtryckning"
		game.traffic_occupant_random.seed = 74
		game.traffic_colour_offset = 0
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	if drive:
		game.measure_drive("--flip" in OS.get_cmdline_user_args())
	else:
		game.measure()
	game._finish_quit(false)
