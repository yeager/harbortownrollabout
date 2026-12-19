extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var sweeper = game.street_sweeper
	var origin := Vector3(50, 0, 60)
	game.ambulance.hide()
	game.walker.hide()
	for item in game.traffic_data:
		item.actor.hide()
	for entry in game.walker_data:
		entry.actor.hide()
	var people: Array[Node3D] = game._mission_pedestrians()
	for person in people:
		person.hide()
	people.append(game.wheelchair_rider)
	people.append(game.walker)
	var carts: Array[Node3D] = []
	for entry in game.walker_data:
		if entry.get("pushing", false):
			carts.append(entry.actor)
	assert(carts.size() == 2)
	people.append_array(carts)
	var failures := 0
	var checks := 0
	for person in people:
		for side in [-1, 1]:
			var edge := 1.24 if person == game.wheelchair_rider else .95
			if person in carts:
				edge = 1.5
			person.basis = Basis.looking_at(-Vector3.RIGHT * side)
			for state in ["blocked", "beside", "above", "hidden"]:
				person.visible = state != "hidden"
				person.global_position = origin + Vector3(side * edge, 0, 1.5)
				if state == "beside": person.position.x += side * 2
				if state == "above": person.position.y += 7
				var stopped: bool = sweeper._approach_blocked(origin, origin + Vector3.BACK * 3)
				if stopped != (state == "blocked"):
					failures += 1
				checks += 1
		person.hide()
	print("Sweeper pedestrian checks ", checks, " failures ", failures)
	game._finish_quit(false, int(failures != 0))
