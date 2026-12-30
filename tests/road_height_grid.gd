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
	var east: float = game.tram.curved_street_east
	assert(is_finite(east))
	for grid in [game.tram.curved_road_footprints, game.tram.curved_walk_footprints]:
		assert(not grid.is_empty())
		for cell: Vector2i in grid:
			assert((cell.x + 1) * game.tram.CURVED_STREET_CELL_SIZE <= east)
	var checks := 0
	var epsilon: float = game.SURFACE_SEAM_TOLERANCE
	for surface: AABB in game.driving_surfaces:
		var middle := surface.get_center()
		for x in [surface.position.x - epsilon, surface.position.x, middle.x, surface.end.x, surface.end.x + epsilon]:
			for z in [surface.position.z - epsilon, surface.position.z, middle.z, surface.end.z, surface.end.z + epsilon]:
				var indexed: float = game._surface_height(x, z)
				game.indexed_surface_count = -1
				game.tram.curved_street_east = INF
				var exhaustive: float = game._surface_height(x, z)
				game.indexed_surface_count = count
				game.tram.curved_street_east = east
				assert(indexed == exhaustive, "Height mismatch at (%s, %s)" % [x, z])
				checks += 1
	# The paving site keeps its array index even when its elevation changes.
	var original: Array = game.driving_surfaces.duplicate()
	var low := AABB(Vector3(29, 0, -1), Vector3(2, 1, 2))
	var high := AABB(low.position, Vector3(2, 2, 2))
	var adjacent := AABB(Vector3(31.5, 0, -1), Vector3(1, 4, 2))
	game.driving_surfaces.append_array([low, high, adjacent])
	assert(game._surface_height(30, 0) == 2.0, "Temporary surfaces require an exhaustive scan")
	game._rebuild_surface_grid()
	assert(game.driving_surfaces.slice(0, count) == original)
	assert(game.driving_surfaces[count] == low and game.driving_surfaces[count + 1] == high)
	assert(game._surface_height(30, 0) == 2.0, "Skip the taller neighbour outside the query")
	game.replace_driving_surface(count, AABB(low.position, Vector3(2, 3, 2)))
	assert(game._surface_height(30, 0) == 3.0, "A replacement can become the highest surface")
	game.driving_surfaces.resize(count)
	game._rebuild_surface_grid()
	print("Road height grid matched exhaustive search at ", checks, " samples")
	game._finish_quit(false)
