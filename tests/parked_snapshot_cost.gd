extends SceneTree

class Probe extends "res://scripts/main.gd":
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
	var game := Probe.new()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.measure()
	game._finish_quit(false)
