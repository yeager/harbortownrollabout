extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.time_mode = 2
	game.day_phase = .18
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game._process(0.0)
	var lane_z: float = game.tram.SOUTH + game.tram.LANE_OFFSET
	game.ambulance.position = Vector3(-449.5, game._surface_height(-449.5, lane_z), lane_z)
	game.ambulance.rotation.y = -PI / 2.0
	game.speed = 7.0
	var fire: Dictionary
	for item: Dictionary in game.traffic_data:
		if item.model.scene_file_path == "res://vehicles/brandbil.glb":
			fire = item
			break
	assert(not fire.is_empty() and not game.tram.road_cars.is_empty())
	var start: Vector3 = fire.actor.position
	var travelled := 0.0
	for frame in 480:
		game.mouse_gas = true
		game.mouse_steering = .12 if frame < 29 else (-.12 if frame < 58 else 0.0)
		var before: Vector3 = fire.actor.position
		game._process(1.0 / 60.0)
		travelled += before.distance_to(fire.actor.position)
		for other: Dictionary in game.tram.road_cars:
			var depth: float = game._traffic_footprint_depth(fire.actor.transform, Vector2(fire.width, fire.length), other.actor.transform, Vector2(other.width, other.length))
			if depth > .002:
				printerr("Fire engine crossed independent avenue traffic at frame ",frame+1," depth ",depth," model ",other.model.scene_file_path)
				game._finish_quit(false, 1)
				return
		for fixture: Dictionary in game.street_signals.breakable_masts + game.street_signals.breakable_furniture:
			if fixture.get("broken", false): continue
			for support: AABB in fixture.get("supports", [fixture.bounds]):
				# Check the body's vertical span, not just its origin slightly below road level.
				if support.end.y < fire.actor.position.y or support.position.y > fire.actor.position.y + 3.8: continue
				var depth: float = game._traffic_footprint_depth(fire.actor.transform, Vector2(fire.width,fire.length), Transform3D(Basis.IDENTITY,support.get_center()), Vector2(support.size.x,support.size.z)*.5)
				if depth > .002:
					printerr("Fire engine crossed a standing street support at frame ",frame+1," depth ",depth," fixture ",fixture.mast.get_path())
					game._finish_quit(false, 1)
					return
	assert(travelled > 10.0, "A stationary fire engine is not a valid collision regression")
	print("Independent avenue traffic and standing supports stayed clear for 480 moving-route steps; metres: ",travelled)
	# Verify the complete revised route, including the rounded avenue corners.
	assert(fire.route.has_meta("tram_carriageway"))
	var direction: int = fire.route.get_meta("tram_direction")
	for step in ceili(fire.route.get_baked_length() / 2.0):
		var point: Vector3 = fire.route.sample_baked(step * 2.0)
		var offset: float = game.tram.street_axis.get_closest_offset(point)
		var centre: Vector3 = game.tram.street_axis.sample_baked(offset)
		var separation := Vector2(point.x-centre.x,point.z-centre.z)
		assert(absf(separation.length() - game.tram.LANE_OFFSET) < .25,
			"Traffic route entered the reserved rail median or left the avenue lane")
		assert(not game.tram.on_curved_walkway(Vector2(point.x,point.z)), "Avenue route entered a sidewalk")
	# The entire long-body footprint must clear standing posts, not only the lane centre.
	for step in ceili(fire.route.get_baked_length() / .5):
		var distance := step * .5
		var point: Vector3 = fire.route.sample_baked(distance)
		var ahead: Vector3 = fire.route.sample_baked(fposmod(distance + .12,fire.route.get_baked_length()))
		var heading := point.direction_to(ahead)
		point.y = game._surface_height(point.x,point.z)
		var pose := Transform3D(Basis(Vector3.UP,atan2(-heading.x,-heading.z)),point)
		var radius := Vector2(fire.width,fire.length).length()
		var area := AABB(point-Vector3(radius,.2,radius),Vector3(radius*2,4.2,radius*2))
		for support:AABB in game.street_signals.standing_supports_near(area):
			var depth: float = game._traffic_footprint_depth(pose,Vector2(fire.width,fire.length),
				Transform3D(Basis.IDENTITY,support.get_center()),Vector2(support.size.x,support.size.z)*.5)
			if depth > .002:
				for fixture:Dictionary in game.street_signals.breakable_masts+game.street_signals.breakable_furniture:
					if support in fixture.get("supports",[fixture.bounds]):
						print("Avenue post conflict | ",fixture.mast.get_path()," | position:",fixture.mast.global_position," | support:",support," | depth:",depth)
			assert(depth <= .002, "The full avenue circuit intersects a standing post: " + str(point))
	# Independently test collision response, rather than only avoiding the former crossing.
	var route := Curve3D.new()
	route.add_point(Vector3(-225,0,-100))
	route.add_point(Vector3(-175,0,-100))
	fire.route = route
	fire.distance = 9.0
	fire.speed = 6.0
	fire.cruise = 6.0
	game._place_traffic(fire)
	game.traffic_data.clear()
	game.traffic_data.append(fire)
	game.ambulance.hide()
	for car: Node3D in game.parked_cars: car.hide()
	var bmw: Dictionary = game.tram.road_cars[1]
	bmw.actor.transform = Transform3D(fire.actor.basis, Vector3(-203,fire.actor.position.y,-100))
	var before: Vector3 = fire.actor.position
	for step in 160:
		game._update_traffic(.05)
		assert(game._traffic_footprint_depth(fire.actor.transform, Vector2(fire.width,fire.length),
			bmw.actor.transform, Vector2(bmw.width,bmw.length)) <= .002, "Stopped independent BMW was driven through")
	assert(before.distance_to(fire.actor.position) > 1.0 and fire.speed < .1)
	bmw.actor.hide()
	var held: float = fire.distance
	for step in 40: game._update_traffic(.05)
	assert(fire.distance > held + .5, "Traffic did not resume after the independent BMW left")
	# A standing post in the commanded path must stop AI traffic too.
	fire.distance = 9.0
	fire.speed = 6.0
	game._place_traffic(fire)
	var post_at := Vector3(-205,game._surface_height(-205,-100),-100)
	var post: Node3D = game._signpost(post_at,0.0)
	var fixture: Dictionary = game.street_signals.breakable_furniture.back()
	assert(fixture.mast == post)
	var support: AABB = fixture.bounds
	before = fire.actor.position
	for step in 160:
		game._update_traffic(.05)
		assert(game._traffic_footprint_depth(fire.actor.transform,Vector2(fire.width,fire.length),
			Transform3D(Basis.IDENTITY,support.get_center()),Vector2(support.size.x,support.size.z)*.5) <= .002,
			"AI fire engine passed through a standing post")
	assert(before.distance_to(fire.actor.position) > 1.0 and fire.speed < .1)
	game.street_signals._topple_mast(fixture,Vector3.RIGHT,false)
	held = fire.distance
	for step in 40: game._update_traffic(.05)
	assert(fire.distance > held + .5, "Broken post continued blocking the road")
	print("Full avenue route, independent BMW braking/release and standing/broken post response verified")
	game._finish_quit(false)
