extends SceneTree
## Reverse an actual city car around a bend, then back onto straight pavement.

class SteeringJoint extends Node3D:
	var writes := 0

	func _notification(what: int) -> void:
		if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED:
			writes += 1


func check_repeated_steering(game: Node) -> void:
	var actor := Node3D.new()
	root.add_child(actor)
	var joint := SteeringJoint.new()
	actor.add_child(joint)
	joint.rotation = Vector3(.1, 0, -.2)
	joint.set_notify_local_transform(true)
	var car := {"actor": actor, "front_axle": [joint], "wheelbase": 2.5}
	for travel in [.07, -.07]:
		for heading in [0.0, .001, .05, -.05, -.001, 0.0]:
			actor.rotation.y = heading
			var yaw := angle_difference(0.0, actor.rotation.y)
			var angle := clampf(atan(2.5 * yaw / travel), -.48, .48)
			var target := Vector3(.1, angle, -.2)
			var writes := joint.writes + int(joint.rotation != target)
			game._steer_traffic_car(car, 0.0, travel)
			assert(joint.rotation == target)
			game._steer_traffic_car(car, 0.0, travel)
			assert(joint.writes == writes, "Unchanged front wheel pose was written again")
	actor.free()


func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	game.traffic_occupant_random.seed = 74
	root.add_child(game)
	check_repeated_steering(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var parked: Array[AABB] = game._visible_parked_bounds()
	var rails: Array[AABB] = []
	var turns := 0
	var straight := 0
	for car: Dictionary in game.traffic_data:
		if not car.has("front_axle"):
			continue
		assert(car.front_axle.size() == 2)
		var actor: Node3D = car.actor
		var route: Curve3D = car.route
		for sample in 240:
			car.distance = route.get_baked_length() * sample / 240.0
			game._place_traffic(car)
			var heading := actor.rotation.y
			var start := actor.position
			car.junction_reverse = .34
			game._back_traffic_out(car, .2, parked, rails)
			if start == actor.position:
				continue
			var yaw := angle_difference(heading, actor.rotation.y)
			var expected := clampf(atan(float(car.wheelbase) * yaw / -.34), -.48, .48)
			if absf(expected) > .12:
				turns += 1
			elif turns > 0 and absf(expected) < .001:
				straight += 1
			for joint: Node3D in car.front_axle:
				assert(absf(joint.rotation.y - expected) < .00001, "Incorrect reverse steering")
		if turns and straight:
			break
	assert(turns > 0 and straight > 0)
	print("REVERSE_STEERING_PASS turns=", turns, " straight=", straight)
	game._finish_quit(false)
