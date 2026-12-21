extends SceneTree

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var item: Dictionary
	for traffic in game.traffic_data:
		if traffic.has("scooter"):
			item = traffic
			break
	assert(not item.is_empty())
	var max_gap := 0.0
	var max_x := 0.0
	var max_z := 0.0
	var max_heading := 0.0
	var baseline_gap := 0.0
	var max_hand_gap := 0.0
	var min_hand_gap := INF
	var south_baseline_gap := 0.0
	var south_baseline_x := 0.0
	var count := 0
	for z in [2.35, -45.65]:
		for heading in [-PI / 2.0, PI / 2.0]:
			for i in 121:
				var x := lerpf(48.0, 102.0, float(i) / 120.0)
				var actor: Node3D = item.actor
				actor.rotation = Vector3(0, heading, 0)
				actor.position = Vector3(x, game._surface_height(x, z) + game.Scooter.DECK_HEIGHT * actor.scale.y, z)
				for wheel: Node3D in item.wheels:
					var hub_before := wheel.global_position
					var old_gap: float = absf(hub_before.y - float(wheel.get_meta("radius")) - game._surface_height(hub_before.x, hub_before.z))
					baseline_gap = maxf(baseline_gap, old_gap)
					if z == 2.35 and old_gap > south_baseline_gap:
						south_baseline_gap = old_gap
						south_baseline_x = x
				game._fit_scooter_to_bridge(actor, item.wheels, Vector3(x, 0, z))
				for wheel: Node3D in item.wheels:
					var hub := wheel.global_position
					var gap: float = hub.y - float(wheel.get_meta("radius")) - game._surface_height(hub.x, hub.z)
					if absf(gap) > max_gap:
						max_gap = absf(gap)
						max_x = x
						max_z = z
						max_heading = heading
					count += 1
				var gait = actor.get_meta("gait")
				for j in 2:
					var hand_gap: float = gait.palms[j].global_position.distance_to(item.model.grips[j].global_position)
					max_hand_gap = maxf(max_hand_gap, hand_gap)
					min_hand_gap = minf(min_hand_gap, hand_gap)
	print("SCOOTER_BRIDGE_FIT count=", count, " max_gap=", max_gap, " at=", Vector3(max_x, max_z, max_heading), " baseline=", baseline_gap, " south_baseline=", south_baseline_gap, " south_x=", south_baseline_x, " hand_range=", Vector2(min_hand_gap,max_hand_gap))
	var route_count := 0
	var route_gap := 0.0
	var flat_pitch := 0.0
	var route: Curve3D = item.route
	for i in 800:
		item.distance = route.get_baked_length() * float(i) / 800.0
		game._place_traffic(item)
		var at: Vector3 = item.actor.position
		if minf(absf(at.z + 48.0), absf(at.z)) > 5.8 or at.x < game.HIGH_BRIDGE_X[0] or at.x > game.HIGH_BRIDGE_X[3]:
			flat_pitch = maxf(flat_pitch, absf(item.actor.rotation.x))
			continue
		for wheel: Node3D in item.wheels:
			var hub := wheel.global_position
			var gap: float = hub.y - float(wheel.get_meta("radius")) - game._surface_height(hub.x, hub.z)
			route_gap = maxf(route_gap, absf(gap))
			route_count += 1
	print("SCOOTER_ROUTE_FIT count=", route_count, " max_gap=", route_gap, " flat_pitch=", flat_pitch)
	assert(count == 968)
	assert(max_gap < .003)
	assert(max_hand_gap < .001)
	assert(flat_pitch < .00001)
	game._finish_quit(false)
