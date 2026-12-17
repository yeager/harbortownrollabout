extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.HOOKLIFT_TRUCK)
	await game._start_game()
	game.set_process(false)
	var job = game.hooklift_jobs
	var stop: Vector3 = job.destination()
	game.ambulance.global_transform = Transform3D(Basis.IDENTITY, stop)
	game.speed = 0.0
	var visitor := Node3D.new()
	game.add_child(visitor)
	var entry := {"actor": visitor, "pushing": false}
	game.walker_data.append(entry)
	visitor.position = stop + Vector3.BACK * 6
	job.action()
	if job.working or game.message != job.BLOCKED:
		printerr("The lift started with a pedestrian in the pickup bay")
		game._finish_quit(false, 1)
		return
	visitor.hide()
	job.action()
	job.advance(2.5)
	var valid: bool = job.working and job.elapsed == 2.5
	var pose: Transform3D = job.container.global_transform
	visitor.show()
	job.advance(.5)
	valid = valid and job.waiting_for_clearance and job.elapsed == 2.5 and job.container.global_transform == pose
	# The person stands behind the reserve but the buggy extends into it.
	visitor.position = stop + Vector3.BACK * 12
	entry.pushing = true
	job.advance(.5)
	valid = valid and job.waiting_for_clearance and job.elapsed == 2.5 and job.container.global_transform == pose
	entry.pushing = false
	var dog := preload("res://characters/shepherd.gd").new()
	game.add_child(dog)
	dog.position = stop + Vector3.BACK * 10
	entry.pet = dog
	job.advance(.5)
	valid = valid and job.waiting_for_clearance and job.elapsed == 2.5 and job.container.global_transform == pose
	entry.erase("pet")
	dog.free()
	var car := Node3D.new()
	game.add_child(car)
	car.position = stop + Vector3.BACK * 8
	game.tram.road_cars.append({"actor": car, "length": 2.2, "width": 1.0})
	job.advance(.5)
	valid = valid and job.waiting_for_clearance and job.elapsed == 2.5 and job.container.global_transform == pose
	game.tram.road_cars.pop_back()
	car.free()
	var parked: Node3D = game.parked_cars[game.TAXI]
	var original := parked.transform
	parked.transform = Transform3D(Basis.IDENTITY, stop + Vector3.BACK * 8)
	job.advance(.5)
	valid = valid and job.waiting_for_clearance and job.elapsed == 2.5 and job.container.global_transform == pose
	parked.transform = original
	job.advance(.25)
	valid = valid and not job.waiting_for_clearance and job.elapsed == 2.75
	game.walker_data.pop_back()
	visitor.free()
	job.advance(job.DURATION)
	valid = valid and job.stage == 1 and not job.working
	print("Pedestrian, hidden visitor, buggy, dog, road car, parked taxi, pause and pickup completion ", valid)
	game._finish_quit(false, 0 if valid else 1)
