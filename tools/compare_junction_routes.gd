extends SceneTree
## Run headless in a fresh profile with -- /absolute/path/to/trusted/street_signals.gd.
## Compare the active junction implementation with an isolated candidate on live routes.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].is_absolute_path() or not FileAccess.file_exists(args[0]):
		printerr("Supply one absolute path to the candidate street_signals.gd after --")
		quit(2)
		return
	var script := load(args[0]) as GDScript
	if not script or not script.can_instantiate() or script.resource_path == "res://scripts/street_signals.gd":
		printerr("Expected a separate candidate script")
		quit(2)
		return
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	game.traffic_colour_offset = 0
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	var reference = game.street_signals
	var candidate = script.new()
	for key in ["junction_boxes", "junction_approach_boxes", "junction_approach_grid", "junction_grid_size"]:
		var value = reference.get(key)
		candidate.set(key, value.duplicate(true) if value is Array or value is Dictionary else value)
	var routes := {}
	var queries := 0
	var hits := 0
	var checked := 0
	# Tram-side cars use straight approaches and only participate as obstacles here.
	var vehicles: Array = game.traffic_data
	for item: Dictionary in vehicles:
		var route: Curve3D = item.route
		var length := route.get_baked_length()
		routes[route] = true
		var snapshot: Array[AABB] = game._junction_vehicle_obstacles(item.actor, game._visible_parked_bounds())
		for metre in ceili(length):
			var distance := fposmod(metre + .375, length)
			var pos := route.sample_baked(distance)
			checked += 1
			if not reference.has_junction_approach(pos):
				continue
			var heading := pos.direction_to(route.sample_baked(fposmod(distance + .5, length)))
			var forced: Array[AABB] = []
			for step in [4, 12, 21, 33, 45, 54]:
				var p := route.sample_baked(fposmod(distance + step, length))
				forced.append(AABB(Vector3(p.x - 1, -1, p.z - 1), Vector3(2, 3, 2)))
			for obstacles in [snapshot, forced]:
				for emergency in [false, true]:
					var a: Array[AABB] = []
					var b: Array[AABB] = []
					var gap: float = reference.junction_queue_gap(pos, heading, item.length,
							2 * item.length, item.width, obstacles, route, distance, emergency, a)
					var trial: float = candidate.junction_queue_gap(pos, heading, item.length,
							2 * item.length, item.width, obstacles, route, distance, emergency, b)
					if gap != trial or a != b:
						printerr("Mismatch ", item.actor.name, " ", distance, " ", emergency, " ", gap, " ", trial, " ", a, " ", b)
						candidate.free()
						quit(1)
						return
					queries += 1
					if is_finite(gap):
						hits += 1
	if routes.is_empty() or hits == 0 or hits == queries:
		printerr("Expected routes with both blocked and open approaches")
		candidate.free()
		quit(1)
		return
	print("Vehicles ", vehicles.size(), " routes ", routes.size(), " points ", checked, " queries ", queries, " hits ", hits)
	candidate.free()
	game._finish_quit(false)
