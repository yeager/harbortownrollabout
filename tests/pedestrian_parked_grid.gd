extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var checked := 0
	# Refresh after every changed pose, just as each pedestrian update does.
	for tilt in [0.0, .18]:
		var car: Node3D = game.parked_cars[0]
		car.rotation.x = tilt
		for shown in [true, false]:
			car.visible = shown
			var bounds: Array[Rect2] = game._walker_parked_bounds()
			var grid: Dictionary = game._walker_parked_grid(bounds)
			for index in game.parked_cars.size():
				var actor: Node3D = game.parked_cars[index]
				var footprint: Rect2 = game.parked_footprints[index]
				for margin in [.0, .22, .38, .4, .6]:
					for point in [footprint.position, footprint.end, footprint.get_center(),
						footprint.position - Vector2.ONE * margin,
						footprint.end + Vector2.ONE * margin, Vector2(30, 30)]:
						for height in [-2.0, 0.0, 3.0]:
							var world := actor.to_global(Vector3(point.x, height, point.y))
							var expected: bool = game._near_parked_vehicle(world, margin, bounds)
							assert(game._near_parked_vehicle(world, margin, bounds, grid) == expected,
								"Parked grid changed local collision at %s" % world)
							checked += 1
			# Cell boundaries and empty city locations, including negative coordinates.
			for x in range(-480, 481, 24):
				for z in range(-120, 121, 24):
					var point := Vector3(x, 0, z)
					assert(game._near_parked_vehicle(point, .4, bounds, grid) == game._near_parked_vehicle(point, .4, bounds))
					checked += 1
	print("Pedestrian parked grid matches full scan for ", checked, " queries, including tilted/hidden cars, height, margins and cell boundaries.")
	# Cache reuse must not alias caller-owned bounds or retain obsolete slots.
	var cache_bounds: Array[Rect2] = [Rect2(-7,-7,2,2)]
	var first_grid: Dictionary = game._walker_parked_grid(cache_bounds)
	assert(is_same(first_grid,game._walker_parked_grid(cache_bounds.duplicate())))
	cache_bounds[0] = Rect2(-6,-6,3,3)
	assert(is_same(first_grid, game._walker_parked_grid(cache_bounds)))
	cache_bounds[0] = Rect2(-6,-6,6,3)
	assert(not is_same(first_grid, game._walker_parked_grid(cache_bounds)))
	assert(game._walker_parked_grid(cache_bounds) == game._build_walker_parked_grid(cache_bounds))
	cache_bounds[0]=Rect2(35,35,3,3)
	var moved_grid: Dictionary=game._walker_parked_grid(cache_bounds)
	assert(not is_same(first_grid,moved_grid))
	assert(moved_grid==game._build_walker_parked_grid(cache_bounds))
	cache_bounds.append(Rect2())
	assert(game._walker_parked_grid(cache_bounds)["unbounded"]==[1])
	cache_bounds.remove_at(0)
	assert(game._walker_parked_grid(cache_bounds)["unbounded"]==[0])
	cache_bounds.clear()
	assert(game._walker_parked_grid(cache_bounds)=={"unbounded":[]})
	# Real parked-body edits: cached cells must follow moves, turns, footprint
	# resizing and tilted fallback; visibility must remain a live query input.
	var moving: Node3D=game.parked_cars[0]
	var saved_pose:=moving.transform
	var saved_footprint: Rect2=game.parked_footprints[0]
	var saved_visible:=moving.visible
	var dynamic_checks:=0
	for state in 6:
		moving.position=Vector3(-71+state*13,0,31-state*7)
		moving.rotation=Vector3(.2 if state==4 else 0.0,state*.47,0)
		moving.visible=state!=3
		game.parked_footprints[0]=saved_footprint.grow(.7 if state==2 else 0.0)
		var current_bounds: Array[Rect2]=game._walker_parked_bounds()
		var current_grid: Dictionary=game._walker_parked_grid(current_bounds)
		assert(current_grid==game._build_walker_parked_grid(current_bounds))
		for x in range(-5,6):
			for z in range(-7,8):
				for height in [-1.0,0.0,3.0]:
					var point:=moving.to_global(Vector3(x*.6,height,z*.6))
					assert(game._near_parked_vehicle(point,.4,current_bounds,current_grid)==game._near_parked_vehicle(point,.4,current_bounds))
					dynamic_checks+=1
	moving.transform=saved_pose
	moving.visible=saved_visible
	game.parked_footprints[0]=saved_footprint
	print("PARKED_GRID_DYNAMIC queries=",dynamic_checks," moved/rotated/resized/hidden/tilted")
	# Rebuild versus reuse within one process, fixed inputs and alternating order.
	var fixed_bounds: Array[Rect2]=game._walker_parked_bounds()
	for reuse in [false,true,true,false]:
		var begin:=Time.get_ticks_usec()
		for iteration in 1000:
			var grid: Dictionary=game._walker_parked_grid(fixed_bounds) if reuse else game._build_walker_parked_grid(fixed_bounds)
			if iteration==0:assert(grid==game._build_walker_parked_grid(fixed_bounds))
		print("PARKED_GRID_REUSE cached=",reuse," total_us=",Time.get_ticks_usec()-begin," iterations=1000")
	# Move one car in 5 cm increments across cell boundaries in both directions.
	var poses: Array[Array] = []
	for step in 1000:
		var pose := fixed_bounds.duplicate()
		pose[7] = Rect2(-20 + absf(step - 500) * .05, -2, 4, 5)
		assert(game._walker_parked_grid(pose) == game._build_walker_parked_grid(pose))
		poses.append(pose)
	for reuse in [false, true, true, false]:
		var begin := Time.get_ticks_usec()
		for pose in poses:
			if reuse:
				game._walker_parked_grid(pose)
			else:
				game._build_walker_parked_grid(pose)
		print("PARKED_GRID_MOVING cached=", reuse, " total_us=", Time.get_ticks_usec()-begin, " iterations=1000")
	var points: Array[Vector3] = []
	for item in game.walker_data:
		if not item.get("traffic_route", false):
			points.append(item.actor.position)
	var bounds: Array[Rect2] = game._walker_parked_bounds()
	for indexed in [false, true, true, false]:
		var started := Time.get_ticks_usec()
		var hits := 0
		for iteration in 200:
			var grid: Dictionary = game._walker_parked_grid(bounds) if indexed else {}
			for point in points:
				if game._near_parked_vehicle(point, .4, bounds, grid):
					hits += 1
		print("PARKED_QUERY_BATCH indexed=", indexed, " total_us=", Time.get_ticks_usec()-started,
			" iterations=200 points=", points.size(), " hits=", hits, " includes_grid_build=true")
	game._finish_quit(false)
