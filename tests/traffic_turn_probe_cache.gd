extends SceneTree
## Compare the complete turn search with the frozen pre-reuse implementation.
func _initialize() -> void:run.call_deferred()

func run() -> void:
	seed(74)
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.ambulance.hide()
	check_support_edges(game)
	var reference:=preload("res://tools/traffic_turn_uncached_reference.gd").new(game)
	var actor:=Node3D.new()
	var blocker:=Node3D.new()
	game.add_child(actor)
	game.add_child(blocker)
	var item: Dictionary={"actor":actor,"width":1.15,"length":4.0,"distance":0.0,"yield_offset":0.0}
	var other: Dictionary={"actor":blocker,"width":.95,"length":2.4}
	game.traffic_data.clear()
	game.traffic_data.append_array([item,other])
	var checks:=0
	var blocked:=0
	var empty: Array[AABB]=[]
	for clockwise in [true,false]:
		var route: Curve3D=game._traffic_circuit(Rect2(0,0,48,35),2.35,clockwise)
		item.route=route
		for fraction in [0.0,.03,.24,.49,.76,.999]:
			item.distance=route.get_baked_length()*fraction
			var position:=route.sample_baked(item.distance)
			var direction:=position.direction_to(route.sample_baked(fposmod(item.distance+.12,route.get_baked_length())))
			actor.transform=Transform3D(Basis(Vector3.UP,atan2(-direction.x,-direction.z)),position)
			for offset in [-1.0,0.0,1.3]:
				item.yield_offset=offset
				for side in [-6.0,-1.0,0.0,1.0,6.0]:
					blocker.position=position+Vector3(side,0,3.8)
					var box:=AABB(blocker.position-Vector3(.95,1,2.4),Vector3(1.9,3,4.8))
					for kind in 4:
						var parked: Array[AABB]=[]
						var supports: Array[AABB]=[]
						if kind==1:parked.append(box)
						if kind==2:supports.append(box)
						game.ambulance.visible=kind==3
						game.ambulance.transform=blocker.transform
						game.player_half_size=Vector2(.95,2.4)
						game.traffic_data.assign([item,other] if kind==0 else [item])
						for travel in [0.0,.0006,.001999,.002,.002001,.004,.15,.150001,.6,1.35]:
							var expected: float=reference._traffic_turn_safe_travel(item,travel,parked,supports)
							var actual: float=game._traffic_turn_safe_travel(item,travel,parked,supports)
							assert(actual==expected,"Turn-search reuse changed allowed travel")
							var shared: Array[Dictionary]=game._road_traffic_vehicles()
							assert(game._traffic_turn_safe_travel(item,travel,parked,supports,shared)==expected,
								"Shared traffic list changed allowed travel")
							if travel > 0.0:
								for forward in [true, false]:
									check_tick(game, item, shared, travel, parked, supports, expected, forward)
							blocked+=int(actual<travel)
							checks+=1
	# Real conflict with nine successive pose probes (coarse + binary search).
	item.route=game._traffic_circuit(Rect2(0,0,48,35),2.35,true)
	item.distance=.6
	item.yield_offset=0.0
	var position: Vector3=item.route.sample_baked(.6)
	var direction: Vector3=position.direction_to(item.route.sample_baked(.72))
	actor.transform=Transform3D(Basis(Vector3.UP,atan2(-direction.x,-direction.z)),position)
	blocker.position=position+Vector3(-4.9,0,3.8)
	game.ambulance.hide()
	game.traffic_data.assign([item,other])
	assert(game._traffic_turn_safe_travel(item,.15,empty)<.15)
	var shared: Array[Dictionary]=game._road_traffic_vehicles()
	assert(game._traffic_turn_safe_travel(item,.15,empty,empty,shared)<.15)
	blocker.position=Vector3(1000,0,1000)
	assert(game._traffic_turn_safe_travel(item,.15,empty,empty,shared)==.15)
	blocker.position=position+Vector3(-4.9,0,3.8)
	# Match a busy tick with many visible but distant road actors.
	for index in 24:
		var distant := Node3D.new()
		game.add_child(distant)
		distant.position=Vector3(200+index*10,0,200)
		game.traffic_data.append({"actor":distant,"width":1.0,"length":2.5})
	shared=game._road_traffic_vehicles()
	for reuse_list in [false,true,true,false]:
		var started:=Time.get_ticks_usec()
		var total:=0.0
		for iteration in 1024:
			total+=game._traffic_turn_safe_travel(item,.15,empty,empty,shared) if reuse_list else game._traffic_turn_safe_travel(item,.15,empty)
		assert(is_equal_approx(total,1024*game._traffic_turn_safe_travel(item,.15,empty)))
		print("TURN_SHARED_LIST_COST reuse=",reuse_list," total_us=",Time.get_ticks_usec()-started,
			" searches=1024 actors=",shared.size()," checksum=",total)
	game.traffic_data.assign([item,other])
	for conflict in [true,false]:
		blocker.position=position+Vector3(-4.9,0,3.8) if conflict else Vector3(1000,0,1000)
		var expected_sum: float=256*reference._traffic_turn_safe_travel(item,.15,empty)
		for cached in [false,true,true,false]:
			var started:=Time.get_ticks_usec()
			var total:=0.0
			for iteration in 256:
				total+=game._traffic_turn_safe_travel(item,.15,empty) if cached else reference._traffic_turn_safe_travel(item,.15,empty)
			var elapsed:=Time.get_ticks_usec()-started
			assert(is_equal_approx(total,expected_sum))
			print("TURN_SEARCH_COST conflict=",conflict," reused=",cached," total_us=",elapsed," searches=256 checksum=",total)
	assert(blocked>0 and blocked<checks)
	print("TURN_SEARCH_EQUIVALENCE cases=",checks," blocked=",blocked," clockwise/counterclockwise/wrap/yield/traffic/parked/support/player")
	game.traffic_data.clear()
	game._finish_quit(false)

# Exercise the tick's indexed snapshot, including a driver after other actors.
func check_tick(game, item: Dictionary, vehicles: Array[Dictionary], travel: float,
		parked: Array[AABB], supports: Array[AABB], expected: float, forward: bool) -> void:
	var poses: Array[Transform3D] = []
	var sizes := PackedVector2Array()
	var driver := -1
	var largest_vehicle := 0.0
	for index in vehicles.size():
		var vehicle := vehicles[index] if forward else vehicles[-1 - index]
		largest_vehicle = maxf(largest_vehicle, 2.0 * float(vehicle.length) + float(vehicle.width))
		if vehicle.actor == item.actor:
			driver = index
		poses.append(vehicle.actor.transform)
		sizes.append(Vector2(vehicle.width, vehicle.length))
	assert(driver >= 0)
	var route: Curve3D = item.route
	var length := route.get_baked_length()
	var distance := fposmod(float(item.distance) + travel, length)
	var point := route.sample_baked(distance)
	var direction := point.direction_to(route.sample_baked(fposmod(distance + .12, length)))
	var snapshot: Array[AABB] = game.parked_traffic.refresh(parked)
	assert(game._traffic_turn_limit(item, travel, snapshot, supports, poses, sizes, driver,
			length, point, direction, largest_vehicle) == expected, "Tick snapshot changed allowed travel")


func check_support_edges(game: Node3D) -> void:
	var item := {"width": 1.0, "length": 2.0}
	var parked: Array[AABB] = []
	var poses: Array[Transform3D] = []
	var center := Vector3(-206, 0, 64)
	var before := Transform3D(Basis.IDENTITY, center + Vector3.RIGHT * 10)
	for heading: Vector3 in [Vector3.FORWARD, Vector3.RIGHT]:
		for side: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
			var span := 2.0 if absf(heading.dot(side)) > .5 else 1.0
			for gap: float in [-.002, -.0005, 0.0, .0005, .002, 12.0]:
				var post := center + side * (span + .125 + gap)
				var supports: Array[AABB] = [
					AABB(center + Vector3(15, 0, 15), Vector3.ONE),
					AABB(post - Vector3(.125, 1, .125), Vector3(.25, 4, .25)),
				]
				var clear: bool = game._traffic_turn_sample_clear(item, center, heading,
					parked, supports, before, poses, PackedVector2Array(), -1)
				assert(clear == (gap >= 0.0), str(heading, side, gap))
	# A long bus can overlap the turning car even when its centre is far away.
	var no_supports: Array[AABB] = []
	var sizes := PackedVector2Array([Vector2(1.0, 2.0), Vector2(1.25, 9.0)])
	for gap: float in [-.002, -.0005, 0.0, .0005, .002, 12.0]:
		poses.assign([before, Transform3D(Basis.IDENTITY, center + Vector3.FORWARD * (11.0 + gap))])
		for bound: float in [INF, 19.25]:
			var allowed: bool = game._traffic_turn_sample_clear(item, center, Vector3.FORWARD,
					parked, no_supports, before, poses, sizes, 0, bound)
			assert(allowed == (gap >= 0.0), str(gap, bound))
