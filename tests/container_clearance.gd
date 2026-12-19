extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.CONTAINER_TRUCK)
	await game._start_game()
	game.set_process(false)
	game.sound_on = true
	var job = game.container_jobs
	job.use(game)
	var visitor := Node3D.new()
	game.add_child(visitor)
	game.walker_data.append({"actor": visitor})
	var car := Node3D.new()
	game.add_child(car)
	game.traffic_data.append({"actor": car, "length": 2.2, "width": 1.0})
	var balance: int = game.wallet
	for stage in [job.Stage.PICKUP, job.Stage.DELIVERY]:
		game.ambulance.transform = Transform3D(Basis.IDENTITY, job.target() + Vector3.RIGHT)
		game.speed = 0.0
		car.hide()
		visitor.hide()
		var parked: Node3D = game.parked_cars[game.TAXI]
		var original := parked.transform
		var was_visible := parked.visible
		parked.transform = Transform3D(Basis.IDENTITY, job.target() + Vector3.BACK * 8)
		parked.show()
		job.use(game)
		if job.stage != stage or game.message != game.HookliftJobs.BLOCKED:
			printerr("Parked taxi failed to block loading at stage ", stage)
			game._finish_quit(false, 1)
			return
		parked.hide()
		visitor.show()
		visitor.position = job.target() + Vector3.BACK * 5.5
		job.use(game)
		if job.stage != stage or game.message != game.HookliftJobs.BLOCKED:
			printerr("Container movement started with an occupied bay at stage ",stage)
			game._finish_quit(false, 1)
			return
		# Both endpoints clear the pedestrian but the truck turns through them.
		game.ambulance.transform = Transform3D(Basis(Vector3.UP, PI/2), job.target())
		visitor.position = job.target() + Vector3(3, 0, 3)
		job.use(game)
		if job.stage != stage:
			printerr("Automatic alignment ignored a pedestrian inside the turn")
			game._finish_quit(false, 1)
			return
		visitor.position.x += 5.0
		# A post inside the turn and a wall behind the rollers must each block start.
		for obstacles in [game.roadside_solids, game.building_bounds]:
			var offset := Vector3(3, 0, 3) if is_same(obstacles, game.roadside_solids) else Vector3(0, 0, 11)
			obstacles.append(AABB(job.target() + offset, Vector3(.2, 2, .2)))
			job.use(game)
			obstacles.pop_back()
			if job.stage != stage or game.message != job.BLOCKED:
				printerr("Fixed obstacle ignored at ", offset)
				game._finish_quit(false, 1)
				return
		job.use(game)
		job.advance(game, 2.4)
		game.vehicle_audio._update_hooklift(game, true, .1)
		assert(game.vehicle_audio.hook_arm.playing)
		game.vehicle_audio.hook_contact.stop()
		var pose: Transform3D = job.cargo.global_transform
		var clock: float = job.elapsed
		car.position = job.target() + Vector3.BACK * 11.5
		car.show()
		job.advance(game, job.TOTAL_TIME)
		game.vehicle_audio._update_hooklift(game, true, .1)
		assert(not game.vehicle_audio.hook_arm.playing and not game.vehicle_audio.hook_contact.playing)
		if not job.moving() or clock != 2.4 or job.elapsed != clock or job.cargo.global_transform != pose or game.wallet != balance or job.instruction() != game.HookliftJobs.BLOCKED:
			printerr("Occupied rear rollers must pause the lift without paying out")
			game._finish_quit(false, 1)
			return
		car.position.x += 5.0
		parked.show()
		job.advance(game, .5)
		if job.elapsed != clock or job.cargo.global_transform != pose or job.instruction() != game.HookliftJobs.BLOCKED:
			printerr("Lift moved through parked taxi")
			game._finish_quit(false, 1)
			return
		parked.transform = original
		parked.visible = was_visible
		job.advance(game, job.TOTAL_TIME)
		print("Cleared stage ",stage," now ",job.stage)
	game.traffic_data.pop_back()
	game.walker_data.pop_back()
	car.free()
	visitor.free()
	game._finish_quit(false, 0 if job.stage == job.Stage.DONE and game.wallet == balance + 15 else 1)
