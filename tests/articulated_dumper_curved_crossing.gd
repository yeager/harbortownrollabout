extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.DUMPER)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var fire: Dictionary
	var car: Dictionary
	for item in game.traffic_data:
		if item.model.scene_file_path == "res://vehicles/brandbil.glb":
			fire = item
		elif item.model.scene_file_path == "res://vehicles/police_suv.glb":
			car = item
	if fire.is_empty() or car.is_empty():
		printerr("Missing traffic models")
		quit(1)
		return
	var start: Transform3D = game.ambulance.transform
	var failures := 0
	for near in [fire, car]:
		var far: Dictionary = car if near == fire else fire
		for side in [-1,1]:
			for mode in ["clear","hold","release"]:
				var reverse: bool = mode != "clear"
				game.traffic_data.clear()
				game.traffic_data.append(near)
				game.traffic_data.append(far)
				game.ambulance.transform = start
				game.dumper_vehicle.synchronize_from_actor()
				game.dumper_vehicle.follow_road(game)
				var footprint: Rect2 = game.dumper_vehicle.actor_footprint()
				for item in game.traffic_data:
					var direction: int = side if item == near else -side
					var z: float = footprint.end.y + near.width + .75
					if item == far: z += 4.5
					var route := Curve3D.new()
					for k in range(-60,61):
						var x := k * .5
						route.add_point(start * Vector3(direction*x,0,z + .015*x*x))
					item.route = route
					item.cruise = 8.0
					item.distance = route.get_baked_length()*.5 - 8.0
					item.speed = 8.0
					item.yield_offset = 0.0
					game._place_traffic(item)
				game.speed = -4.0 if reverse else 0.0
				game.mouse_brake = reverse
				var worst := -INF
				var blocked_x := 0.0
				for tick in (60 if mode == "hold" else 120):
					if tick == 6 and reverse:
						blocked_x = (start.affine_inverse() * game.ambulance.position).z
						game.mouse_brake = false
						game.mouse_gas = mode == "release"
						game.speed = 4.0 if game.mouse_gas else 0.0
					if tick == 13:
						game.mouse_gas = false
						game.mouse_brake = false
						game.speed = 0
					game._process(.05)
					worst = maxf(worst, game._traffic_footprint_depth(near.actor.transform, Vector2(near.width,near.length),far.actor.transform,Vector2(far.width,far.length)))
					for item in game.traffic_data:
						for box in game.dumper_vehicle.traffic_bounds:
							var frame: Transform3D = game.dumper_vehicle.traffic_frame(box)
							worst = maxf(worst,game._traffic_footprint_depth(item.actor.transform,Vector2(item.width,item.length),frame,Vector2(box.half.x,box.half.z)))
					var near_x: float = side * (start.affine_inverse() * near.actor.position).x
					var far_x: float = -side * (start.affine_inverse() * far.actor.position).x
					if minf(near_x, far_x) > 7.0: break
				var a: float = side * (start.affine_inverse() * near.actor.position).x
				var b: float = -side * (start.affine_inverse() * far.actor.position).x
				print(near.model.scene_file_path," ",side," ",mode," progress ",a," ",b," depth ",worst," reversed ",blocked_x)
				if (reverse and blocked_x < .8) or worst > .001:
					failures += 1
				if mode == "hold":
					if a >= 0.0 or b < 3.0: failures += 1
				elif minf(a,b) < 6.0:
					failures += 1
	if failures:
		printerr("Curved crossing failures ",failures)
		quit(1)
		return
	game._finish_quit(false)
