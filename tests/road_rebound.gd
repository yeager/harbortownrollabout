extends SceneTree

const DT := 1.0 / 60.0

func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	_check_bounce_reference()
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(3)
	await game._start_game()
	var riders := []
	for item in game.traffic_data:
		if game._unprotected_rider(item):
			riders.append(item)
	game.traffic_data.clear()
	game.allow_crashes = true
	game.allow_red_lights = true
	var car: Node3D = game.ambulance
	var start := Vector3(-200, game._surface_height(-200, 0), 0)
	car.rotation.y = -PI * .5
	var person: Node3D = game.umbrella_owner
	var home := person.position
	assert(game._mission_pedestrians().has(game.boule_players[0]))
	assert(game._mission_pedestrians().has(game.courier))
	assert(not riders.is_empty())
	for direction: float in [1.0, -1.0]:
		var reach: float = game.front_reach if direction > 0 else game.rear_reach
		var axis := Vector3.RIGHT * direction
		game.mouse_gas = direction > 0
		game.mouse_brake = direction < 0
		game.brake_held = false
		car.position = start
		person.position = start + axis * (reach + 1.0)
		game.speed = direction * 14
		for i in 90:
			game._drive(DT)
			assert((person.position - car.position).dot(axis) >= reach + .6)
			assert(game.speed * direction >= 0.0)
		assert(not game.bumper_impact.playing and absf(game.speed) < .05)
		person.position = home
		for item in riders:
			car.position = start
			item.actor.show()
			item.actor.position = start + axis * (maxf(reach, game.player_half_size.y) + item.width + .85)
			item.actor.rotation.y = 0.0
			item.speed = 0.0
			game.traffic_data.append(item)
			game.speed = direction * 12
			for i in 45:
				game._drive(DT)
				assert((item.actor.position - car.position).dot(axis) >= game.player_half_size.y + item.width + .2)
			assert(item.speed == 0.0 and not item.has("contact_yield_time"))
			assert(not game.bumper_impact.playing)
			game.traffic_data.clear()
		car.position = start
		var wall := AABB(start + axis * (reach + .12) - Vector3(.1, 1, 3), Vector3(.2, 3, 6))
		game.roadside_solids.append(wall)
		game.speed = direction * 9.0
		game._drive(DT)
		assert(game.speed * direction < 0 and game.crash_tow_left == 0)
		var behind: float = game.rear_reach if direction > 0 else game.front_reach
		person.position = start - axis * (behind + .84)
		for i in 18:
			game._drive(DT)
			assert((car.position - person.position).dot(axis) >= behind + .6)
		assert((start - car.position).dot(axis) > .01)
		person.position = home
		game.roadside_solids.pop_back()
		game.bumper_impact.stop()
		car.position = start
		game.speed = direction * 5
		var prop: Node3D = game.villa_refuse_bins[0] if direction > 0 else game.get_node("Practice cone")
		var origin := start + axis * (reach + (.39 if direction > 0 else .25))
		prop.position = origin
		game._drive(DT)
		assert(game.loose_props.flights.has(prop) and game.speed * direction > 3.8)
		for frame in 60:
			game.loose_props.update(game, DT)
			if frame == 10:
				assert(prop.position.y > origin.y + .2)
		assert(prop.position.distance_to(origin) > 1 and game.loose_props.flights.is_empty())
		assert(is_equal_approx(prop.position.y, game._foot_height(prop.position.x, prop.position.z)))
		assert(not game.bumper_impact.playing)
	print("Forward and reverse safety, rebound, bins and cones passed with ", riders.size(), " riders")
	game._finish_quit(false)

func _check_bounce_reference() -> void:
	# Two sampled crests per throw from tools/bake_loose_prop_reference.py at 60 Hz.
	const Props := preload("res://scripts/loose_props.gd")
	for sample in [
		[.5, 10, .12574, 24, .03113],
		[1.7, 13, .21304, 31, .05234],
		[2.5, 14, .28409, 36, .07152],
		[3.2, 16, .35481, 40, .08826],
	]:
		var duration: float = .42 + .12 * sample[0]
		for index in [1, 3]:
			var height := Props.bounce_height(sample[index] * DT, duration)
			assert(absf(height - sample[index + 1]) < .005)
		assert(Props.bounce_height(0, duration) == 0)
		assert(Props.bounce_height(duration, duration) == 0)
