extends SceneTree
const Fleet := preload("res://environment/fleet_parking.gd")

func _initialize() -> void:
	create_timer(45).timeout.connect(func(): quit(1))
	check_parking.call_deferred()

func check_parking() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	var fleet: Node = game.find_child("Western fleet parking",true,false)
	assert(fleet != null)
	assert(fleet.find_children("Recessed storm drain throat","MeshInstance3D",true,false).size()==4)
	var pavement: MeshInstance3D = fleet.find_child("Fleet parking asphalt",true,false)
	var faces := pavement.mesh.get_faces()
	for at in Fleet.DRAINS:
		var origin := pavement.to_local(Vector3(at.x,1,at.y))
		for face in range(0,faces.size(),3):
			assert(Geometry3D.ray_intersects_triangle(origin,Vector3.DOWN,faces[face],faces[face+1],faces[face+2])==null,
				"Asphalt closes a drain opening")
		assert(is_equal_approx(game._surface_height(at.x,at.y),Fleet.TOP),"Grate is not driveable")
	# The rear path joins both outer walks without running through planting beds.
	for x in [-92.75,-87.5,-75.5,-61.5,-56.25]:
		var at := Vector3(x,0,Fleet.REAR_WALK.get_center().y)
		assert(is_equal_approx(game._surface_height(at.x,at.z),.065))
		at.y=game._foot_height(at.x,at.z)
		assert(game._on_foot_clear(at),"Rear pedestrian connection blocked")
	for x in [-59.9, -58.4, -57.0, -56.25]:
		var at := Vector3(x, game._foot_height(x, 41.2), 41.2)
		assert(is_equal_approx(game._surface_height(x, at.z), .065), "Gap in the avenue footpath connection")
		assert(game._on_foot_clear(at), "The avenue footpath connection is blocked")
	assert(fleet.find_children("Fleet parking tree bed*","Node3D",true,false).size()==3)
	var vehicles: Array[AABB] = []
	for index in [game.ICE_CREAM,game.TIPPER,game.REFUSE,game.FOOD_TRUCK,game.PUCH_DAKOTA,game.SHOPPER,game.TUK_TUK]:
		var car: Node3D = game.parked_cars[index]
		var bounds: AABB = car.global_transform * game._model_bounds(car,car)
		assert(Fleet.SITE.encloses(Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)))
		assert(not bounds.intersects(AABB(Vector3(Fleet.AISLE.position.x,-1,42),Vector3(Fleet.AISLE.size.x,8,35))))
		for other in vehicles:
			assert(not bounds.grow(.5).intersects(other))
		vehicles.append(bounds)
		var size: Vector2 = game.parked_sizes[index]
		var door: Vector3 = car.to_global(Vector3(-size.x-.65,0,game._parked_driver_door_z(index)))
		door.y = game._foot_height(door.x,door.z)
		assert(game._on_foot_clear(door),"Blocked driver access for " + str(index))
		game.walker.position = door
		assert(game._nearest_car()==index,"Wrong vehicle at driver door")
		var origin := Vector2(car.position.x,car.position.z)
		var forward := -car.global_basis.z
		var route: PackedVector2Array = game.navigator.path(origin,Vector2(-150,0),Vector2(forward.x,forward.z))
		assert(route.size()>2)
		assert(absf(route[0].x-Fleet.AISLE.get_center().x)<3)
		assert(route[1].y < route[0].y,"Departure must head to the avenue")
		for point in route:
			if point.y > 42 and point.y < 76:
				assert(Fleet.AISLE.has_point(point),"Route leaves the clear aisle")
	var harly: Node3D = game.parked_cars[game.HARLY]
	var harly_size: Vector2 = game.parked_sizes[game.HARLY]
	var harly_door := harly.to_global(Vector3(-harly_size.x-.65,0,game._parked_driver_door_z(game.HARLY)))
	harly_door.y = game._foot_height(harly_door.x,harly_door.z)
	assert(game._on_foot_clear(harly_door), "Blocked Harly driver access")
	game.walker.position = harly_door
	assert(game._nearest_car()==game.HARLY, "Wrong vehicle at Harly driver door")
	var static_models: Array[Node3D] = [game.find_child("KebabVan",true,false),game.find_child("Parked food kiosk",true,false)]
	for model in static_models:
		assert(model != null)
		var bounds: AABB = model.global_transform * game._model_bounds(model,model)
		for other in vehicles:assert(not bounds.grow(.5).intersects(other))
		assert(Fleet.SITE.encloses(Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)))
		vehicles.append(bounds)
	for z in [38.8,39.8,40.5,41.2,42.5,44.0,77.0]:
		var p := Vector3(Fleet.AISLE.get_center().x,0,z)
		assert(absf(game._surface_height(p.x,p.z)-Fleet.TOP)<.02,"Entrance has a raised step")
		p.y=game._foot_height(p.x,p.z)
		assert(game._on_foot_clear(p),"Blocked central aisle")
	game.crate_stage=game.CrateStage.AT_DEPOT
	game._sync_ice_crates()
	var crate: Vector3 = game.ice_crates.position
	assert(not game._near_parked_vehicle(crate,.2),"Ice crates are inside a van")
	for index in [game.ICE_CREAM,game.TIPPER,game.REFUSE,game.FOOD_TRUCK,game.PUCH_DAKOTA,game.SHOPPER,game.TUK_TUK]:
		var home: Transform3D = game.parked_cars[index].transform
		game.mode="menu"
		game.paused=false
		game._on_vehicle_selected(index)
		game._start_game()
		game.ambulance.transform=home
		game.allow_crashes=false
		game.release_pedal_keys=false
		game.speed=0
		Input.action_press("ui_up")
		for frame in 300:
			game._drive(1.0/60.0)
			if game.ambulance.position.distance_to(home.origin)>=8.0:break
		Input.action_release("ui_up")
		if game.ambulance.position.distance_to(home.origin)<8.0:
			printerr("Blocked departure ",index," start=",home.origin," end=",game.ambulance.position," speed=",game.speed,
				" signal=",game.street_signals.red_clearance(game.ambulance.position,-game.ambulance.basis.z,game.front_reach,false,false,false))
			quit(1)
			return

		game.ambulance.transform=home
		game.speed=0
	print("Fleet bays, half-metre clearances, driver access, aisle routes, flush entrance, rotated ice crates four open driveable drains and seven powered bay departures passed.")
	game._finish_quit(false)
