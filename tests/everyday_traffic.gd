extends SceneTree
## Exercise the same full traffic, pedestrian, tram and signal loop as gameplay.
func check_footwell_shadows(model: Node3D, everyday: bool) -> void:
	var crew := model.get_node("TrafficOccupants")
	for person in crew.get_children():
		var shoes := 0
		var knees := 0
		for part: MeshInstance3D in person.find_children("*", "MeshInstance3D", true, false):
			if not part.get_parent().name.ends_with(" legs"):
				continue
			assert(part.visible and part.layers and part.visibility_range_end == (18.0 if everyday else 65.0))
			if part.name in [&"Left boot", &"Right boot"]:
				assert(part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
				shoes += 1
			else:
				assert(part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
				knees += 1
		assert(shoes == 2 and knees == 2, model.scene_file_path)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(634)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 634
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.HARLY)
	game._start_game()
	var items: Array = game.traffic_data + game.tram.road_cars
	var metres := {}
	var turns := {}
	var coats := {}
	var worst := 0.0
	var elapsed := []
	var contacts := 0
	var parked_depth := 0.0
	var moving_depth := 0.0
	var first_overlap := ""
	var checked_cabs := {}
	for car in items:
		var id: int = game.VEHICLE_SCENES_ALL.find(car.model.scene_file_path)
		if id in [0, 1, 2, 12, 18, 19] or id in game.EVERYDAY:
			check_footwell_shadows(car.model, id in game.EVERYDAY)
			checked_cabs[id] = true
		if id not in game.EVERYDAY: continue
		metres[id] = 0.0
		car.review_id = id
		car.previous = car.actor.position
		var seat: Node3D = car.model.find_child("Operator seat",true,false)
		var driver := car.model.get_node("TrafficOccupants/Driver") as Node3D
		var distances := {18: 0}
		for part: MeshInstance3D in driver.find_children("*", "MeshInstance3D", true, false):
			var distance := 65
			if part.get_parent().name == &"Seated legs" or part.name == &"TrouserSeat":
				distance = 18
			assert(part.visibility_range_end == distance and part.visibility_range_end_margin == 4.0)
			if distance < 65:
				distances[distance] += 1
		assert(distances[18] == 5)
		for side in ["Left boot", "Right boot"]:
			var boot: MeshInstance3D = car.model.get_node("TrafficOccupants/Driver/Seated legs/" + side)
			var bounds := seat.global_transform.affine_inverse() * boot.global_transform * boot.get_aabb()
			assert(absf(bounds.position.y + (.26 if id == 66 else .377)) < .001)
			assert(bounds.position.x > (-.2295 if id == 66 else -.1875) and bounds.end.x < (.9555 if id == 66 else .9975) and bounds.position.z > -.912)

		var panel: MeshInstance3D = car.model.find_child("Everyday enamel",true,false)
		coats[panel.material_override.albedo_color] = true
		var tri := 0
		var surfaces := 0
		for mesh: MeshInstance3D in car.model.find_children("*","MeshInstance3D",true,false):
			if mesh.is_visible_in_tree() and mesh.mesh:
				surfaces += mesh.mesh.get_surface_count()
				tri += mesh.mesh.get_faces().size()/3
		print("Near traffic ",id," surfaces ",surfaces," triangles ",tri)
		for z in [-45.65,2.35]:
			var saved: Transform3D = car.actor.transform
			for i in 200:
				var x := 50.0+i*.25
				car.actor.position = Vector3(x,game._surface_height(x,z),z)
				car.actor.rotation.y = -PI*.5
				game._align_model_to_bridge(car.actor,car.model,car.wheelbase,car.wheels)
				for wheel: Node3D in car.wheels:
					var hub := wheel.global_position
					var grade: float = (game._bridge_rise(hub.x+.01,z)-game._bridge_rise(hub.x-.01,z))/.02
					var contact := hub - Vector3(-grade,1,0).normalized()*float(wheel.get_meta("radius"))
					var gap: float = absf(contact.y-game._surface_height(contact.x,contact.z))
					worst = maxf(worst,gap)
					contacts += 1
			car.actor.transform = saved
			game._align_model_to_bridge(car.actor,car.model,car.wheelbase,car.wheels)
	for frame in 2400:
		var start := Time.get_ticks_usec()
		game._process(.05)
		elapsed.append(Time.get_ticks_usec()-start)
		for car in items:
			if not car.has("review_id"): continue
			var id: int = car.review_id
			metres[id] += car.actor.position.distance_to(car.previous)
			car.previous = car.actor.position
			if absf(car.front_axle[0].rotation.y)>.05: turns[id] = true
			if frame%5==0:
				for other in items:
					if other.actor==car.actor or other.actor.position.distance_squared_to(car.actor.position)>110: continue
					var depth: float = game._traffic_footprint_depth(car.actor.transform, Vector2(car.width,car.length),
						other.actor.transform,Vector2(other.width,other.length))
					if depth>moving_depth:
						moving_depth = depth
						first_overlap = str(id," / ",other.model.scene_file_path," frame ",frame," at ",car.actor.position)
				for index in game.parked_cars.size():
					var parked: Node3D = game.parked_cars[index]
					if not parked.visible or parked.position.distance_squared_to(car.actor.position)>110: continue
					parked_depth = maxf(parked_depth,game._traffic_footprint_depth(car.actor.transform,
						Vector2(car.width,car.length),parked.transform,game.parked_sizes[index]))
	assert(checked_cabs.size() == 16)
	elapsed.sort()
	print("Moving overlap ", moving_depth," ",first_overlap)
	print("Travel ",metres," steered ",turns," coats ",coats.size()," parked overlap ",parked_depth," bridge contacts ",contacts," worst ",worst," median us ",elapsed[1200])
	var ok: bool = coats.size()==10 and turns.size()==10 and metres.values().min()>200 and moving_depth<.005 and parked_depth<.005 and worst<.0001
	game._finish_quit(false,int(not ok))
