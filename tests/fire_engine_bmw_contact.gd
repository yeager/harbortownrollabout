extends SceneTree
## Regression for the reported fire-engine pass-through of parked BMW cars.

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(2)
	game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	game.allow_crashes = true
	game.free_drive = true
	var start := Vector3(-200, game._surface_height(-200, 0), 0)
	for index in [3, 6]:
		var car: Node3D = game.parked_cars[index]
		var original := car.transform
		car.rotation.y = -PI / 2.0
		car.position = start
		var bounds: AABB = game._parked_bounds(index)
		car.position.x += start.x + game.front_reach + 4.0 - bounds.position.x
		bounds = game._parked_bounds(index)
		game.ambulance.rotation.y = -PI / 2.0
		game.ambulance.position = start
		game.crash_tow_left = 0.0
		game.speed = 16.0
		game.mouse_gas = true
		var rebounded := false
		var closest := INF
		for frame in 45:
			game._drive(1.0 / 60.0)
			var gap: float = bounds.position.x - (game.ambulance.position.x + game.front_reach)
			closest = minf(closest, gap)
			assert(gap >= -.02, "Fire engine penetrated parked BMW %d by %.3f m" % [index, -gap])
			if gap < .08 and game.speed < -.1:
				rebounded = true
				break
		print("BMW %d closest gap %.3f m, final speed %.3f m/s, rebounded %s" % [index, closest, game.speed, str(rebounded)])
		assert(rebounded, "Fire engine did not rebound from parked BMW %d" % index)
		game.mouse_gas = false
		car.transform = original
	var lamp: Dictionary = {}
	for entry: Dictionary in game.street_signals.breakable_furniture:
		var at: Vector3 = entry.mast.position
		if entry.mast.name.begins_with("Breakable street lamp") \
				and Vector2(at.x, at.z).is_equal_approx(Vector2(18, -7)):
			lamp = entry
			break
	assert(not lamp.is_empty(), "Expected the existing breakable avenue lamp")
	var center: Vector3 = lamp.mast.position
	game.ambulance.rotation.y = 0.0
	game.ambulance.position = center + Vector3.BACK * (game.front_reach + .55)
	game.ambulance.position.y = game._surface_height(game.ambulance.position.x, game.ambulance.position.z)
	game.crash_tow_left = 0.0
	game.speed = 6.0
	game.mouse_gas = true
	for frame in 30:
		game._drive(1.0 / 60.0)
		if lamp.get("broken", false):
			break
	assert(lamp.get("broken", false), "Fire engine passed the street lamp without breaking it")
	assert(not game.roadside_solids.has(lamp.bounds), "Broken lamp retained a standing collision")
	game.mouse_gas = false
	print("Fire engine rebounded without entering both parked BMW bodies at 16 m/s")
	print("Fire engine toppled the existing street lamp at 6 m/s")
	game._finish_quit(false)
