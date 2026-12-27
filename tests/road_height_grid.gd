extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var count: int = game.driving_surfaces.size()
	assert(count > 0 and game.indexed_surface_count == count)
	var checks := 0
	var epsilon: float = game.SURFACE_SEAM_TOLERANCE
	for surface: AABB in game.driving_surfaces:
		var middle := surface.get_center()
		for x in [surface.position.x - epsilon, surface.position.x, middle.x, surface.end.x, surface.end.x + epsilon]:
			for z in [surface.position.z - epsilon, surface.position.z, middle.z, surface.end.z, surface.end.z + epsilon]:
				var indexed: float = game._surface_height(x, z)
				game.indexed_surface_count = -1
				var exhaustive: float = game._surface_height(x, z)
				game.indexed_surface_count = count
				assert(indexed == exhaustive, "Height mismatch at (%s, %s)" % [x, z])
				checks += 1
	print("Road height grid matched exhaustive search at ", checks, " samples")
	game._finish_quit(false)
