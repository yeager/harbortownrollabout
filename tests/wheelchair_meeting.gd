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
	var rail: Array[AABB] = game.tram.rail_bounds()
	var start := actor.position
	var failures := 0
	for alma in [false, true]:
		game._select_player_profile(alma, false)
		game.ambulance.hide()
		game.walker.show()
		for direction in [-1, 1]:
			rider.direction = direction
			actor.position = start
			actor.rotation.y = -direction * PI / 2
			game.walker.position = start + Vector3.RIGHT * direction * 2
			var footplate := actor.to_global(Vector3(0,0,-.52))
			if game._on_foot_clear(footplate):
				failures += 1
			for i in 45:
				game._update_pedestrians(.05,rail)
			var gap: float = direction * (game.walker.position.x - actor.position.x)
			print("Alma ", alma, " direction ", direction, " gap ", gap)
			var held := actor.transform
			var wheel: Basis = rider.chair.wheels[0].basis
			game._update_pedestrians(.5, rail)
			if gap < .77 or gap > .9 or held != actor.transform or wheel != rider.chair.wheels[0].basis:
				failures += 1
			game.walker.position.z += .85
			for i in 25:
				game._update_pedestrians(.05,rail)
			if direction * (actor.position.x - game.walker.position.x) < .45:
				failures += 1
	game._finish_quit(false, 1 if failures else 0)
